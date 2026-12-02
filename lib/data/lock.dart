/// Layanan keamanan kunci aplikasi menggunakan PIN 6 digit (SHA-256 + salt acak),
/// autentikasi biometrik perangkat (Fingerprint / Face Unlock), jeda kunci otomatis (auto-lock timeout),
/// sinkronisasi PIN antar perangkat, dan Privacy Shield (`FLAG_SECURE`).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Model state untuk status penguncian PIN aplikasi, biometrik, jeda waktu kunci otomatis, dan perisai privasi layar.
class AppLockState {
  const AppLockState({
    this.enabled = false,
    this.delayMin = 1,
    this.privacyShield = false,
    this.biometricEnabled = false,
    this.biometricAvailable = false,
    this.biometricTypes = const [],
  });

  final bool enabled;
  final int
  delayMin; // auto-lock timeout in minutes (0 = immediately / 3s grace)
  final bool
  privacyShield; // true = FLAG_SECURE active (hide app switcher preview)
  final bool biometricEnabled; // true = biometric unlock active alongside PIN
  final bool biometricAvailable; // true = device has enrolled biometrics
  final List<BiometricType> biometricTypes;

  bool get hasFace => biometricTypes.contains(BiometricType.face);
  bool get hasFingerprint => biometricTypes.contains(BiometricType.fingerprint);
  bool get isFaceOnly => hasFace && !hasFingerprint;
  bool get isFingerprintOnly => hasFingerprint && !hasFace;
}

/// Kunci aplikasi dengan PIN 6 digit dan biometrik (Fingerprint / Face Unlock).
/// PIN disimpan di perangkat per-akun (offline-first) dan otomatis tersinkronkan dengan akun di Cloud Firestore
/// sehingga pengguna tidak perlu mengatur ulang PIN di perangkat baru, dan saat ganti akun tidak saling tertimpa.
/// Status aktif biometrik disimpan secara lokal per perangkat & per akun.
class Lock {
  Lock._();
  static final instance = Lock._();

  final state = ValueNotifier<AppLockState>(const AppLockState());
  final isLocked = ValueNotifier<bool>(false);
  final bypassForQuickAction = ValueNotifier<bool>(false);
  final pendingPinResetConfirmationUid = ValueNotifier<String?>(null);
  final _localAuth = LocalAuthentication();
  final _secureStorage = const FlutterSecureStorage();
  final Map<String, String> _secretCache = {};
  final Stopwatch _monoClock = Stopwatch()..start();
  int _monoBootBaseMs = 0;
  static const _channel = MethodChannel('com.example.wall_o_pay/notifications');
  static const int pendingPinResetTtlMs = 30 * 60 * 1000;

  @visibleForTesting
  int Function()? nowWallMsOverride;

  @visibleForTesting
  int Function()? monotonicMsOverride;

  static String pendingPinResetKey(String uid) =>
      'pending_pin_reset_after_auth_$uid';

  static String pendingPinResetAtKey(String uid) =>
      'pending_pin_reset_after_auth_at_$uid';

  static Future<void> markPendingPinReset(
    SharedPreferences prefs,
    String uid, {
    int? nowMs,
  }) async {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await prefs.setBool(pendingPinResetKey(uid), true);
    await prefs.setInt(pendingPinResetAtKey(uid), ts);
  }

  static Future<void> clearPendingPinReset(
    SharedPreferences prefs,
    String uid,
  ) async {
    await prefs.remove(pendingPinResetKey(uid));
    await prefs.remove(pendingPinResetAtKey(uid));
    if (instance.pendingPinResetConfirmationUid.value == uid) {
      instance.pendingPinResetConfirmationUid.value = null;
    }
  }

  static bool hasValidPendingPinReset(
    SharedPreferences prefs,
    String uid, {
    int? nowMs,
  }) {
    if (prefs.getBool(pendingPinResetKey(uid)) != true) return false;
    final at = prefs.getInt(pendingPinResetAtKey(uid));
    if (at == null) return false;
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final ageMs = now - at;
    return ageMs >= -300000 && ageMs <= pendingPinResetTtlMs;
  }

  int _nowWallMs() =>
      nowWallMsOverride?.call() ?? DateTime.now().millisecondsSinceEpoch;

  int _nowMonoMs() =>
      monotonicMsOverride?.call() ??
      (_monoBootBaseMs + _monoClock.elapsedMilliseconds);

  Future<void> _syncMonotonicBase() async {
    if (kIsWeb || monotonicMsOverride != null) return;
    try {
      final elapsed = await _channel.invokeMethod<int>('getElapsedRealtimeMs');
      if (elapsed != null && elapsed > 0) {
        _monoBootBaseMs = elapsed - _monoClock.elapsedMilliseconds;
      }
    } catch (_) {
      // Fallback aman ke Stopwatch in-process saat di lingkungan test/non-Android
    }
  }
  SharedPreferences? _p;
  String? _activeUid;
  bool _hasLoaded = false;
  bool _pendingAutoLockOnEnable = false;
  StreamSubscription<User?>? _authSub;
  Future<void> _loadUserQueue = Future<void>.value();
  final Map<String, Future<void>> _inFlightCloudSync = {};
  final Map<String, Future<void>> _inFlightLocalLoad = {};
  bool _biometricAvailable = false;
  List<BiometricType> _biometricTypes = const [];
  bool _isAuthenticatingBiometric = false;
  DateTime? _lastBiometricAuthEndedAt;

  /// Menandakan `Lock.instance.load()` telah selesai berjalan minimal sekali.
  bool get isInitialized => _hasLoaded;

  /// Memeriksa apakah kunci untuk [uid] (`null` = tamu) sudah dimuat ke memori.
  bool isLoadedFor(String? uid) => _hasLoaded && _activeUid == uid;

  /// Mengambil dan mengosongkan penanda bahwa perubahan status PIN ke aktif
  /// berasal dari pemuatan akun/sinkronisasi (bukan setup PIN interaktif).
  bool consumeAutoLockOnEnable() {
    final v = _pendingAutoLockOnEnable;
    _pendingAutoLockOnEnable = false;
    return v;
  }

  /// Menandakan apakah dialog biometrik sistem sedang aktif (atau baru saja ditutup)
  /// agar transisi lifecycle pause/resume dari dialog OS tidak memicu penguncian ulang.
  bool get isAuthenticatingBiometric {
    if (_isAuthenticatingBiometric) return true;
    final ended = _lastBiometricAuthEndedAt;
    if (ended != null &&
        DateTime.now().difference(ended) < const Duration(milliseconds: 1200)) {
      return true;
    }
    return false;
  }

  /// Atur perlindungan layar (FLAG_SECURE) ke native Android.
  static Future<void> setSecureScreen(bool enabled) async {
    try {
      await _channel.invokeMethod('setSecureScreen', {'secure': enabled});
    } catch (e) {
      debugPrint('Failed to set secure screen: $e');
    }
  }

  String get _currentUid {
    if (_activeUid != null) return _activeUid!;
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    } catch (_) {
      return 'guest';
    }
  }

  String _k(String key, [String? uid]) {
    final u = uid ?? _currentUid;
    return 'lock.$key.$u';
  }

  String? _getSecret(String key) => _secretCache[key] ?? _p?.getString(key);

  Future<void> _writeSecret(String key, String value) async {
    _secretCache[key] = value;
    if (!kIsWeb) {
      try {
        await _secureStorage.write(key: key, value: value);
        await _p?.remove(key);
        return;
      } catch (_) {
        // Fallback ke SharedPreferences pada lingkungan unit test tanpa plugin native
      }
    }
    await _p?.setString(key, value);
  }

  Future<void> _deleteSecret(String key) async {
    _secretCache.remove(key);
    await _p?.remove(key);
    if (!kIsWeb) {
      try {
        await _secureStorage.delete(key: key);
      } catch (_) {}
    }
  }

  Future<void> _loadSecretsForUid(String? uid) async {
    final targetUid = uid ?? 'guest';
    for (final field in const [
      'hash',
      'salt',
      'fails',
      'lockoutUntil',
      'lockoutMonoUntil',
      'lockoutDurationSec',
      'lockoutTier',
    ]) {
      final key = _k(field, targetUid);
      String? val;
      var secureOk = false;
      if (!kIsWeb) {
        try {
          val = await _secureStorage.read(key: key);
          secureOk = true;
        } catch (_) {}
      }
      final legacyObj = _p?.get(key);
      final legacyVal = legacyObj?.toString();
      if (val != null) {
        _secretCache[key] = val;
        if (legacyObj != null) {
          await _p?.remove(key);
        }
      } else if (legacyVal != null) {
        _secretCache[key] = legacyVal;
        if (secureOk) {
          try {
            await _secureStorage.write(key: key, value: legacyVal);
            await _p?.remove(key);
          } catch (_) {}
        }
      } else {
        _secretCache.remove(key);
      }
    }
  }

  /// Memeriksa apakah pengguna [uid] (`'guest'` untuk tamu) memiliki PIN lokal tersimpan.
  Future<bool> hasLocalPinFor(String uid) async {
    _p ??= await SharedPreferences.getInstance();
    await _loadSecretsForUid(uid);
    return _getSecret(_k('hash', uid)) != null;
  }

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    await _syncMonotonicBase();
    bypassForQuickAction.value = false;
    try {
      _activeUid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      _activeUid = null;
    }
    await _loadSecretsForUid(_activeUid);
    await _migrateLegacyIfNeeded(_activeUid);
    _hasLoaded = true;
    await refreshBiometricSupport();
    final shield = _p?.getBool('security.privacy_shield') ?? false;
    if (shield) {
      await setSecureScreen(true);
    }
    try {
      final uid = _activeUid;
      if (uid != null) {
        final p = _p;
        if (p != null && hasValidPendingPinReset(p, uid)) {
          pendingPinResetConfirmationUid.value = uid;
        } else {
          unawaited(syncWithCloud(uid));
        }
      }
      await _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen(
        (u) {
          final nextUid = u?.uid;
          if (_hasLoaded && nextUid == _activeUid) return;
          unawaited(loadForUser(nextUid));
        },
        onError: (Object e) {
          debugPrint('Auth state listener error in Lock: $e');
        },
      );
    } catch (e) {
      debugPrint('Firebase not available for lock sync: $e');
    }
  }

  /// Periksa ketersediaan dan jenis sensor biometrik yang terdaftar di perangkat.
  Future<void> refreshBiometricSupport() async {
    if (kIsWeb) {
      _biometricAvailable = false;
      _biometricTypes = const [];
      _emit();
      return;
    }
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      if (canCheck && isSupported) {
        final enrolled = await _localAuth.getAvailableBiometrics();
        _biometricTypes = enrolled;
        _biometricAvailable = enrolled.isNotEmpty;
      } else {
        _biometricTypes = const [];
        _biometricAvailable = false;
      }
    } catch (e) {
      debugPrint('Failed to check biometric support: $e');
      _biometricTypes = const [];
      _biometricAvailable = false;
    }
    _emit();
  }

  int? _getSecretInt(String key) {
    final raw = _secretCache[key];
    if (raw != null) {
      final parsed = int.tryParse(raw);
      if (parsed != null) return parsed;
    }
    return _p?.getInt(key);
  }

  int _remainingLockoutMs() {
    final nowWall = _nowWallMs();
    final nowMono = _nowMonoMs();
    final durationSec = (_getSecretInt(_k('lockoutDurationSec')) ?? 300).clamp(1, 300);

    var wallDiffMs = 0;
    final wallUntilMs = _getSecretInt(_k('lockoutUntil'));
    if (wallUntilMs != null) {
      final rawDiff = wallUntilMs - nowWall;
      if (rawDiff > 305000) {
        wallDiffMs = 300000;
        unawaited(_writeSecret(_k('lockoutUntil'), (nowWall + 300000).toString()));
      } else if (rawDiff > 0) {
        wallDiffMs = rawDiff;
      }
    }

    var monoDiffMs = 0;
    final monoUntilMs = _getSecretInt(_k('lockoutMonoUntil'));
    if (monoUntilMs != null) {
      final rawMonoDiff = monoUntilMs - nowMono;
      if (rawMonoDiff > 305000) {
        // Perangkat mengalami reboot sehingga jam monotonik di-reset lebih kecil
        monoDiffMs = durationSec * 1000;
        unawaited(
          _writeSecret(_k('lockoutMonoUntil'), (nowMono + monoDiffMs).toString()),
        );
      } else if (rawMonoDiff > 0) {
        monoDiffMs = rawMonoDiff;
      }
    }

    final effectiveMs = max(wallDiffMs, monoDiffMs);
    return effectiveMs > 300000 ? 300000 : effectiveMs;
  }

  /// Waktu berakhirnya penalti lockout akibat salah mengetik PIN berulang kali (disimpan persisten).
  /// Menggabungkan jam monotonik dan penjaga manipulasi jam sistem mundur/maju.
  DateTime? get lockoutUntil {
    final remainingMs = _remainingLockoutMs();
    if (remainingMs <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(_nowWallMs() + remainingMs);
  }

  /// Apakah saat ini sedang dalam masa penalti lockout brute-force PIN.
  bool get isLockedOut => _remainingLockoutMs() > 0;

  /// Sisa detik penalti lockout saat ini (0 jika tidak terkunci).
  int get remainingLockoutSeconds {
    final remainingMs = _remainingLockoutMs();
    if (remainingMs <= 0) return 0;
    return (remainingMs / 1000).ceil().clamp(1, 300);
  }

  Future<void> _clearLockoutState([String? uid]) async {
    final targetUid = uid ?? _currentUid;
    await _deleteSecret(_k('fails', targetUid));
    await _deleteSecret(_k('lockoutUntil', targetUid));
    await _deleteSecret(_k('lockoutMonoUntil', targetUid));
    await _deleteSecret(_k('lockoutDurationSec', targetUid));
    await _deleteSecret(_k('lockoutTier', targetUid));
  }

  /// Jalankan autentikasi biometrik bawaan sistem (Fingerprint / Face Unlock).
  Future<bool> authenticateBiometric({required String localizedReason}) async {
    if (kIsWeb || _isAuthenticatingBiometric || isLockedOut) return false;
    _isAuthenticatingBiometric = true;
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      if (ok) {
        await _clearLockoutState();
      }
      return ok;
    } on LocalAuthException catch (e) {
      debugPrint('Biometric auth exception (${e.code.name}): ${e.description}');
      return false;
    } catch (e) {
      debugPrint('Biometric auth error: $e');
      return false;
    } finally {
      _isAuthenticatingBiometric = false;
      _lastBiometricAuthEndedAt = DateTime.now();
    }
  }

  /// Aktifkan atau nonaktifkan pembuka kunci biometrik untuk pengguna saat ini.
  /// Saat diaktifkan, pengguna wajib memverifikasi biometrik terlebih dahulu.
  Future<bool> setBiometric(
    bool enabled, {
    required String localizedReason,
  }) async {
    final p = _p;
    if (p == null) return false;
    if (enabled) {
      await refreshBiometricSupport();
      if (!_biometricAvailable) return false;
      final ok = await authenticateBiometric(localizedReason: localizedReason);
      if (!ok) return false;
    }
    await p.setBool(_k('biometric', _currentUid), enabled);
    _emit();
    return true;
  }

  /// Memuat hanya state PIN lokal untuk [uid] (cepat, tanpa menunggu jaringan Firestore)
  /// agar [LockGate] tidak me-mount UI utama sebelum status kunci lokal diketahui.
  Future<void> ensureLocalLoaded(String? uid) {
    final key = uid ?? 'guest';
    final existing = _inFlightLocalLoad[key];
    if (existing != null) return existing;

    final future = () async {
      _p = await SharedPreferences.getInstance();
      await _syncMonotonicBase();
      _activeUid = uid;
      bypassForQuickAction.value = false;
      await _loadSecretsForUid(uid);
      await _migrateLegacyIfNeeded(uid);
      _hasLoaded = true;
      _emit();
    }().whenComplete(() {
      _inFlightLocalLoad.remove(key);
    });

    _inFlightLocalLoad[key] = future;
    return future;
  }

  Future<void> loadForUser(String? uid) {
    _loadUserQueue = _loadUserQueue.catchError((_) {}).then((_) async {
      await ensureLocalLoaded(uid);
      if (uid != null) {
        final p = _p;
        if (p != null && hasValidPendingPinReset(p, uid)) {
          pendingPinResetConfirmationUid.value = uid;
          return;
        }
        await syncWithCloud(uid);
      }
    });
    return _loadUserQueue;
  }

  Future<void> _migrateLegacyIfNeeded(String? uid) async {
    final p = _p;
    if (p == null || uid == null) return;
    final scopedHash = _getSecret(_k('hash', uid));
    final legacyHash = p.getString('lock.hash');
    if (scopedHash == null && legacyHash != null) {
      await _writeSecret(_k('hash', uid), legacyHash);
      final legacySalt = p.getString('lock.salt');
      if (legacySalt != null) await _writeSecret(_k('salt', uid), legacySalt);
      final legacyDelay = p.getInt('lock.delay');
      if (legacyDelay != null) await p.setInt(_k('delay', uid), legacyDelay);
      final legacyAt = p.getInt('lock.updatedAt');
      if (legacyAt != null) await p.setInt(_k('updatedAt', uid), legacyAt);
      await p.remove('lock.hash');
      await p.remove('lock.salt');
      await p.remove('lock.delay');
      await p.remove('lock.updatedAt');
    }
  }

  void _emit({bool suppressAutoLock = false}) {
    final p = _p;
    if (p == null) return;
    final wasEnabled = state.value.enabled;
    final enabled = _getSecret(_k('hash')) != null;
    final biometricPref = p.getBool(_k('biometric')) ?? false;
    final privacyShield = p.getBool('security.privacy_shield') ?? false;
    _pendingAutoLockOnEnable = !suppressAutoLock && !wasEnabled && enabled;
    state.value = AppLockState(
      enabled: enabled,
      delayMin: p.getInt(_k('delay')) ?? 1,
      privacyShield: privacyShield,
      biometricEnabled: enabled && _biometricAvailable && biometricPref,
      biometricAvailable: _biometricAvailable,
      biometricTypes: _biometricTypes,
    );
    _pendingAutoLockOnEnable = false;
    if (!enabled) {
      isLocked.value = false;
    }
  }

  /// Atur status perisai privasi (FLAG_SECURE) untuk menyembunyikan pratinjau di Recent Apps.
  Future<void> setPrivacyShield(bool enabled) async {
    final p = _p;
    if (p == null) return;
    await p.setBool('security.privacy_shield', enabled);
    await setSecureScreen(enabled);
    _emit();
  }

  String _hashLegacy(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  /// Key-stretching PIN menggunakan 2.048 iterasi HMAC-SHA256 (`v2:<hex>`).
  /// Memperlambat serangan brute-force offline secara signifikan namun tetap < 1ms di UI thread.
  String _hash(String pin, String salt) {
    final hmac = Hmac(sha256, utf8.encode('wop_v2:$salt'));
    List<int> digest = hmac.convert(utf8.encode(pin)).bytes;
    for (var i = 1; i < 2048; i++) {
      digest = hmac.convert(digest).bytes;
    }
    final hex = Digest(digest).toString();
    return 'v2:$hex';
  }

  bool _verifyHash(String pin, String salt, String storedHash) {
    if (storedHash.startsWith('v2:')) {
      return _hash(pin, salt) == storedHash;
    }
    return _hashLegacy(pin, salt) == storedHash;
  }

  DocumentReference<Map<String, dynamic>>? _doc(String uid) {
    try {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('meta')
          .doc('security');
    } catch (_) {
      return null;
    }
  }

  /// Menentukan nilai timestamp `updatedAt` remote yang aman dari manipulasi timestamp masa depan.
  static int clampRemoteUpdatedAtMs(int remoteAtMs, {int? nowMs}) {
    final refNow = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final maxAllowed = refNow + 300000; // toleransi clock skew 5 menit
    if (remoteAtMs > maxAllowed) {
      return refNow;
    }
    return remoteAtMs;
  }

  /// Atur PIN baru (6 digit) di Android Keystore / iOS Keychain dan sinkronkan ke Cloud Firestore
  /// (`users/{uid}/meta/security`) agar otomatis berlaku di perangkat lain milik pengguna.
  Future<void> setPin(String pin) async {
    final salt = base64Url.encode(
      List<int>.generate(16, (_) => Random.secure().nextInt(256)),
    );
    final hash = _hash(pin, salt);
    final now = DateTime.now().millisecondsSinceEpoch;
    final uid = _currentUid;
    await _writeSecret(_k('salt', uid), salt);
    await _writeSecret(_k('hash', uid), hash);
    await _p!.setInt(_k('updatedAt', uid), now);
    await _clearLockoutState(uid);
    _emit(suppressAutoLock: true);

    try {
      final userUid = FirebaseAuth.instance.currentUser?.uid;
      if (userUid != null) {
        await _doc(userUid)?.set({
          'hash': hash,
          'salt': salt,
          'delay': _p!.getInt(_k('delay', userUid)) ?? 1,
          'updatedAt': now,
        });
      }
    } catch (e) {
      debugPrint('Failed to sync PIN to cloud: $e');
    }
  }

  /// Verifikasi PIN yang diketik dengan perlindungan brute-force persisten (exponential backoff).
  bool verify(String pin) {
    if (isLockedOut) return false;
    final salt = _getSecret(_k('salt'));
    final h = _getSecret(_k('hash'));
    final ok = salt != null && h != null && _verifyHash(pin, salt, h);
    if (ok) {
      unawaited(_clearLockoutState());
      // Upgrade transparan jika PIN masih menggunakan format hash v1 lama
      if (!h.startsWith('v2:')) {
        final upgraded = _hash(pin, salt);
        unawaited(_writeSecret(_k('hash'), upgraded));
      }
      return true;
    }
    final prevFails = _getSecretInt(_k('fails')) ?? 0;
    final fails = prevFails >= 5 ? 1 : prevFails + 1;
    if (fails >= 5) {
      final tier = (_getSecretInt(_k('lockoutTier')) ?? 0) + 1;
      final penaltySec = switch (tier) {
        1 => 30,
        2 => 120,
        _ => 300,
      };
      final penaltyMs = penaltySec * 1000;
      final untilWallMs = _nowWallMs() + penaltyMs;
      final untilMonoMs = _nowMonoMs() + penaltyMs;
      unawaited(_writeSecret(_k('fails'), '5'));
      unawaited(_writeSecret(_k('lockoutTier'), tier.toString()));
      unawaited(_writeSecret(_k('lockoutDurationSec'), penaltySec.toString()));
      unawaited(_writeSecret(_k('lockoutUntil'), untilWallMs.toString()));
      unawaited(_writeSecret(_k('lockoutMonoUntil'), untilMonoMs.toString()));
    } else {
      unawaited(_writeSecret(_k('fails'), fails.toString()));
      if (prevFails >= 5) {
        unawaited(_deleteSecret(_k('lockoutUntil')));
        unawaited(_deleteSecret(_k('lockoutMonoUntil')));
        unawaited(_deleteSecret(_k('lockoutDurationSec')));
      }
    }
    return false;
  }

  /// Nonaktifkan penguncian PIN (setelah pengguna memverifikasi PIN di SecurityPage)
  /// dan sinkronkan status nonaktif ke Cloud Firestore.
  Future<void> disable() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final uid = _currentUid;
    await _deleteSecret(_k('salt', uid));
    await _deleteSecret(_k('hash', uid));
    await _p?.remove(_k('biometric', uid));
    await _clearLockoutState(uid);
    await _p?.setInt(_k('updatedAt', uid), now);
    bypassForQuickAction.value = false;
    _emit();

    try {
      final userUid = FirebaseAuth.instance.currentUser?.uid;
      if (userUid != null) {
        await _doc(userUid)?.set({
          'hash': null,
          'salt': null,
          'delay': _p!.getInt(_k('delay', userUid)) ?? 1,
          'updatedAt': now,
        });
      }
    } catch (e) {
      debugPrint('Failed to sync PIN disable to cloud: $e');
    }
  }

  /// Ubah jeda waktu penguncian otomatis (menit) dan sinkronkan ke Cloud Firestore.
  Future<void> setDelay(int minutes) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final uid = _currentUid;
    await _p?.setInt(_k('delay', uid), minutes);
    await _p?.setInt(_k('updatedAt', uid), now);
    _emit();

    try {
      final userUid = FirebaseAuth.instance.currentUser?.uid;
      if (userUid != null) {
        await _doc(userUid)?.set({
          'hash': _getSecret(_k('hash', userUid)),
          'salt': _getSecret(_k('salt', userUid)),
          'delay': minutes,
          'updatedAt': now,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Failed to sync PIN delay to cloud: $e');
    }
  }

  /// Sinkronkan status PIN dengan Cloud Firestore (dipanggil saat login atau buka app)
  /// sehingga pengguna tidak perlu membuat PIN ulang saat login di perangkat berbeda.
  Future<void> syncWithCloud(String uid) {
    final existing = _inFlightCloudSync[uid];
    if (existing != null) return existing;

    final future = _syncWithCloudImpl(uid).whenComplete(() {
      _inFlightCloudSync.remove(uid);
    });
    _inFlightCloudSync[uid] = future;
    return future;
  }

  Future<void> _syncWithCloudImpl(String uid) async {
    try {
      final doc = _doc(uid);
      if (doc == null) return;

      final snap = await doc.get().timeout(const Duration(seconds: 15));
      final data = snap.data();
      if (data == null) {
        final localHash = _getSecret(_k('hash', uid));
        final localSalt = _getSecret(_k('salt', uid));
        if (localHash != null && localSalt != null) {
          final storedAt = _p?.getInt(_k('updatedAt', uid));
          final now = (storedAt == null || storedAt <= 1)
              ? DateTime.now().millisecondsSinceEpoch
              : storedAt;
          await _p?.setInt(_k('updatedAt', uid), now);
          await doc.set({
            'hash': localHash,
            'salt': localSalt,
            'delay': _p?.getInt(_k('delay', uid)) ?? 1,
            'updatedAt': now,
          });
        }
        return;
      }

      final rawRemoteAt = (data['updatedAt'] as num?)?.toInt() ?? 0;
      final remoteAt = clampRemoteUpdatedAtMs(rawRemoteAt);
      final localAt = _p?.getInt(_k('updatedAt', uid)) ?? 0;

      if (remoteAt >= localAt) {
        final remoteHash = data['hash'] as String?;
        final remoteSalt = data['salt'] as String?;
        final remoteDelay = ((data['delay'] as num?)?.toInt() ?? 1).clamp(0, 60);

        if (remoteHash != null &&
            remoteSalt != null &&
            remoteHash.isNotEmpty &&
            remoteSalt.isNotEmpty) {
          await _writeSecret(_k('hash', uid), remoteHash);
          await _writeSecret(_k('salt', uid), remoteSalt);
          await _p?.setInt(_k('delay', uid), remoteDelay);
        } else {
          await _deleteSecret(_k('hash', uid));
          await _deleteSecret(_k('salt', uid));
          await _p?.setInt(_k('delay', uid), remoteDelay);
        }
        await _p?.setInt(_k('updatedAt', uid), remoteAt);
        if (_activeUid == uid) {
          _emit();
        }
      } else {
        final localHash = _getSecret(_k('hash', uid));
        final localSalt = _getSecret(_k('salt', uid));
        await doc.set({
          'hash': localHash,
          'salt': localSalt,
          'delay': _p?.getInt(_k('delay', uid)) ?? 1,
          'updatedAt': localAt,
        });
      }
    } catch (e) {
      debugPrint('PIN sync error: $e');
    }
  }

  /// Migrasikan PIN lokal mode tamu ke akun pengguna saat menautkan akun.
  Future<void> migrateGuestToUser(String uid) async {
    final p = _p;
    if (p == null) return;
    await _loadSecretsForUid('guest');
    await _loadSecretsForUid(uid);
    final guestHash = _getSecret(_k('hash', 'guest'));
    final guestSalt = _getSecret(_k('salt', 'guest'));
    if (guestHash != null &&
        guestSalt != null &&
        _getSecret(_k('hash', uid)) == null) {
      await _writeSecret(_k('hash', uid), guestHash);
      await _writeSecret(_k('salt', uid), guestSalt);
      final guestDelay = p.getInt(_k('delay', 'guest'));
      if (guestDelay != null) await p.setInt(_k('delay', uid), guestDelay);
      final guestBio = p.getBool(_k('biometric', 'guest'));
      if (guestBio != null) await p.setBool(_k('biometric', uid), guestBio);
      // Pakai updatedAt=1 agar PIN mode tamu hanya diunggah jika akun target belum
      // memiliki dokumen meta/security di cloud, dan tidak pernah menimpa PIN cloud yang sudah ada.
      await p.setInt(_k('updatedAt', uid), 1);
    }
    await clearLocal('guest');
    _activeUid = uid;
    _hasLoaded = true;
    _emit(suppressAutoLock: true);
  }

  /// Bersihkan data PIN lokal pengguna tertentu saat wipe data.
  Future<void> clearLocal([String? uid]) async {
    final targetUid = uid ?? _currentUid;
    bypassForQuickAction.value = false;
    await _deleteSecret(_k('salt', targetUid));
    await _deleteSecret(_k('hash', targetUid));
    await _p?.remove(_k('delay', targetUid));
    await _p?.remove(_k('biometric', targetUid));
    await _clearLockoutState(targetUid);
    await _p?.remove(_k('updatedAt', targetUid));
    if ((_activeUid ?? 'guest') == targetUid) {
      _emit();
    }
  }
}
