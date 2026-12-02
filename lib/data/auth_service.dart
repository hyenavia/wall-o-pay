/// Layanan autentikasi pengguna dengan Firebase Auth (login & reset sandi berbasis email),
/// termasuk pendaftaran akun baru dengan display name, rollback atomik saat gagal,
/// serta hapus akun permanen secara fail-closed.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'cloud_sync.dart';

/// Exception khusus untuk kesalahan autentikasi yang dikenali oleh aplikasi.
class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final String code;
}

/// Autentikasi email-only dengan Firebase Auth. Username/display name disimpan pada
/// Firebase Auth `displayName` dan dokumen profil `/users/{uid}` tanpa koleksi publik `/usernames`.
class AuthService {
  static final _usernameRe = RegExp(r'^[A-Za-z0-9_.]{3,20}$');
  static final _emailRe = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Bernilai true selama proses pendaftaran akun + inisialisasi dokumen root berlangsung,
  /// sehingga AuthGate & HomeShell menahan auto-sync sampai pendaftaran selesai atau dibatalkan.
  static final ValueNotifier<bool> signUpInProgress = ValueNotifier<bool>(false);

  static bool isValidUsername(String s) => _usernameRe.hasMatch(s);

  static bool isValidEmail(String s) =>
      s.length >= 3 && s.length <= 254 && _emailRe.hasMatch(s);

  /// Memvalidasi dan menormalisasi alamat email untuk login/daftar/reset sandi.
  static String normalizeAndValidateEmail(String input) {
    final email = input.trim();
    if (!isValidEmail(email)) {
      throw const AuthFailure('invalid-email');
    }
    return email;
  }

  /// Menjalankan langkah inisialisasi pasca-pembuatan akun secara atomik:
  /// jika penulisan dokumen root atau updateDisplayName gagal, dokumen root
  /// dihapus terlebih dahulu selagi user masih terotentikasi sebelum `user.delete()`,
  /// lalu error asli dilempar kembali.
  @visibleForTesting
  static Future<void> runAtomicSignUpSteps({
    required Future<void> Function() writeUserRoot,
    required Future<void> Function() updateDisplayName,
    required Future<void> Function() deleteUserRoot,
    required Future<void> Function() deleteAuthUser,
  }) async {
    var wroteUserRoot = false;
    try {
      await writeUserRoot();
      wroteUserRoot = true;
      await updateDisplayName();
    } catch (_) {
      if (wroteUserRoot) {
        try {
          await deleteUserRoot();
        } catch (cleanupError) {
          debugPrint('[AuthService] Rollback user root delete failed: $cleanupError');
        }
      }
      try {
        await deleteAuthUser();
      } catch (deleteError) {
        debugPrint('[AuthService] Rollback user.delete failed: $deleteError');
      }
      rethrow;
    }
  }

  /// Menjalankan alur hapus akun secara fail-closed:
  /// wajib re-autentikasi untuk akun password, wajib menyelesaikan penghapusan data cloud
  /// tanpa error, baru memanggil [deleteAuthUser].
  @visibleForTesting
  static Future<void> runFailClosedAccountDeletion({
    required bool hasPasswordProvider,
    required String? password,
    required String? email,
    required Future<void> Function(String email, String password) reauthenticate,
    required Future<void> Function() wipeCloudData,
    required Future<void> Function() deleteAuthUser,
  }) async {
    if (hasPasswordProvider) {
      if (password == null || password.isEmpty || email == null || email.isEmpty) {
        throw const AuthFailure('requires-recent-login');
      }
      await reauthenticate(email, password);
    } else if (password != null &&
        password.isNotEmpty &&
        email != null &&
        email.isNotEmpty) {
      await reauthenticate(email, password);
    }

    await wipeCloudData();
    await deleteAuthUser();
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _fs => FirebaseFirestore.instance;

  Future<void> signIn(String email, String password) async {
    final normalizedEmail = normalizeAndValidateEmail(email);
    await _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
  }

  Future<void> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    final name = username.trim();
    if (!isValidUsername(name)) throw const AuthFailure('invalid-username');
    final normalizedEmail = normalizeAndValidateEmail(email);

    signUpInProgress.value = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = cred.user!;
      await runAtomicSignUpSteps(
        writeUserRoot: () => _fs.collection('users').doc(user.uid).set({
          'username': name,
          'email': user.email ?? normalizedEmail,
        }, SetOptions(merge: true)).timeout(const Duration(seconds: 15)),
        updateDisplayName: () => user.updateDisplayName(name),
        deleteUserRoot: () => _fs
            .collection('users')
            .doc(user.uid)
            .delete()
            .timeout(const Duration(seconds: 10)),
        deleteAuthUser: () => user.delete(),
      );
    } finally {
      signUpInProgress.value = false;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    final normalizedEmail = normalizeAndValidateEmail(email);
    await _auth.sendPasswordResetEmail(email: normalizedEmail);
  }

  /// Hapus seluruh data Firestore (koleksi keuangan, meta, dokumen username legacy milik UID,
  /// dan dokumen root) secara fail-closed saat user masih terotentikasi.
  Future<void> wipeCloudDataAndUsernames(
    String uid, {
    String? knownUsername,
  }) async {
    try {
      await AutoSyncService.wipeCloudUserData(uid);
    } catch (e) {
      debugPrint('[AuthService] Cloud wipe failed for $uid: $e');
      throw const AuthFailure('cloud-wipe-failed');
    }
  }

  /// Menghapus akun pengguna secara permanen dari Firebase Authentication,
  /// setelah memastikan seluruh data cloud & pemetaan username legacy bersih (fail-closed).
  Future<void> deleteAccount({String? password, String? username}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final uid = user.uid;
    final hasPasswordProvider = user.providerData.any(
      (info) => info.providerId == 'password',
    );

    await runFailClosedAccountDeletion(
      hasPasswordProvider: hasPasswordProvider,
      password: password,
      email: user.email,
      reauthenticate: (email, pass) async {
        try {
          final cred = EmailAuthProvider.credential(
            email: email,
            password: pass,
          );
          await user.reauthenticateWithCredential(cred);
        } catch (e) {
          debugPrint('[AuthService] Re-authentication failed before delete: $e');
          rethrow;
        }
      },
      wipeCloudData: () =>
          wipeCloudDataAndUsernames(uid, knownUsername: username),
      deleteAuthUser: () => user.delete(),
    );
    debugPrint('[AuthService] Successfully deleted user account: $uid');
  }
}
