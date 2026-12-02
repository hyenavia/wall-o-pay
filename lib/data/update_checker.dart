/// Layanan pemeriksa pembaruan versi aplikasi melalui GitHub Releases API
/// beserta dialog unduh APK rilis terbaru.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'lock.dart';

/// Data informasi rilis pembaruan aplikasi yang diperoleh dari GitHub Releases.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseName,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.releasePageUrl,
    required this.hasUpdate,
  });

  final String currentVersion;
  final String latestVersion;
  final String releaseName;
  final String releaseNotes;
  final String downloadUrl;
  final String releasePageUrl;
  final bool hasUpdate;
}

class AvailableUpdateNotifier extends Notifier<AppUpdateInfo?> {
  @override
  AppUpdateInfo? build() => null;

  void setUpdate(AppUpdateInfo? info) => state = info;
  void dismiss() => state = null;
}

/// Provider reaktif untuk notifikasi pembaruan aplikasi di seluruh halaman.
final availableUpdateProvider =
    NotifierProvider<AvailableUpdateNotifier, AppUpdateInfo?>(
      AvailableUpdateNotifier.new,
    );

class UpdateCheckerService {
  /// Versi fallback jika native method channel gagal membaca PackageManager.
  static const fallbackVersion = '3.10.4';
  static String _resolvedVersion = fallbackVersion;

  /// Versi aplikasi saat ini. Dinamis dibaca dari native PackageManager Android atau fallback.
  static String get currentVersion => _resolvedVersion;

  static const MethodChannel _channel = MethodChannel(
    'com.example.wall_o_pay/notifications',
  );

  /// Membaca versi terpasang langsung dari native Android PackageManager (versionName di pubspec.yaml).
  static Future<String> getInstalledVersion() async {
    try {
      final nativeVersion = await _channel.invokeMethod<String>('getAppVersion');
      if (nativeVersion != null && nativeVersion.isNotEmpty) {
        final clean = nativeVersion.split('+').first.trim();
        _resolvedVersion = clean;
        return clean;
      }
    } catch (e) {
      debugPrint('Failed to get native version: $e');
    }
    return _resolvedVersion;
  }

  /// Mengambil daftar ABI CPU yang didukung perangkat Android berdasarkan urutan prioritas.
  static Future<List<String>> getSupportedAbis() async {
    try {
      final abis = await _channel.invokeListMethod<String>('getSupportedAbis');
      if (abis != null) {
        return abis;
      }
    } catch (e) {
      debugPrint('Failed to get supported ABIs: $e');
    }
    return const [];
  }

  /// Memilih URL unduhan APK terbaik berdasarkan prioritas ABI perangkat.
  /// Mencocokkan aset `_*_<abi>.apk` terlebih dahulu, lalu fallback ke `Wall_o_Pay.apk`.
  static String selectBestApkDownloadUrl(
    List<dynamic>? assets,
    List<String> supportedAbis,
  ) {
    if (assets == null || assets.isEmpty) return _directDownloadUrl;

    for (final rawAbi in supportedAbis) {
      final abi = rawAbi.trim().toLowerCase();
      if (abi.isEmpty) continue;
      final suffix = '_$abi.apk';
      for (final a in assets) {
        if (a is! Map) continue;
        final assetName = (a['name'] as String? ?? '').toLowerCase();
        if (assetName.endsWith(suffix)) {
          final candidate = a['browser_download_url'] as String?;
          if (candidate != null && isTrustedReleaseUrl(candidate)) {
            return candidate;
          }
        }
      }
    }

    for (final a in assets) {
      if (a is! Map) continue;
      final assetName = a['name'] as String? ?? '';
      if (assetName == 'Wall_o_Pay.apk') {
        final candidate = a['browser_download_url'] as String?;
        if (candidate != null && isTrustedReleaseUrl(candidate)) {
          return candidate;
        }
        break;
      }
    }

    return _directDownloadUrl;
  }

  static const String _latestReleaseApi =
      'https://api.github.com/repos/hyenavia/wall-o-pay/releases/latest';
  static const String _directDownloadUrl =
      'https://github.com/hyenavia/wall-o-pay/releases/latest/download/Wall_o_Pay.apk';

  /// Batas maksimal body JSON dari GitHub Releases API (256 KB) agar aman dari respons berlebih.
  static const int maxApiResponseBytes = 256 * 1024;
  static const Duration _apiRequestTimeout = Duration(seconds: 12);

  /// Memeriksa apakah URL unduhan pembaruan berasal dari repositori GitHub resmi melalui HTTPS.
  static bool isTrustedReleaseUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    if (host == 'github.com') {
      return uri.path.startsWith('/hyenavia/wall-o-pay/releases/');
    }
    if (host == 'objects.githubusercontent.com') {
      return true;
    }
    return false;
  }

  /// Memeriksa apakah tautan eksternal UI (Source Code, Feedback, Landing Page resmi)
  /// berasal dari host/path resmi yang diizinkan melalui HTTPS.
  static bool isTrustedExternalUiUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    if (host == 'github.com') {
      return uri.path == '/hyenavia/wall-o-pay' ||
          uri.path.startsWith('/hyenavia/wall-o-pay/');
    }
    if (host == 'forms.gle') {
      return uri.path.length > 1 && !uri.path.substring(1).contains('/');
    }
    if (host == 'hyenavia.github.io') {
      return uri.path == '/wall-o-pay' || uri.path.startsWith('/wall-o-pay/');
    }
    return false;
  }

  /// Membaca stream HTTP secara terbatas hingga [maxBytes] dengan batas waktu [timeout].
  @visibleForTesting
  static Future<String> readBoundedUtf8Body(
    Stream<List<int>> stream, {
    int maxBytes = maxApiResponseBytes,
    Duration timeout = _apiRequestTimeout,
  }) async {
    final builder = BytesBuilder(copy: false);
    var total = 0;
    await for (final chunk in stream.timeout(timeout)) {
      total += chunk.length;
      if (total > maxBytes) {
        throw const FormatException('Update API response exceeded size limit.');
      }
      builder.add(chunk);
    }
    return utf8.decode(builder.takeBytes());
  }

  /// Membuka URL unduhan rilis APK di browser/installer eksternal via native intent.
  static Future<void> openUrl(String url) async {
    if (!isTrustedReleaseUrl(url)) {
      debugPrint('Blocked untrusted update URL: $url');
      return;
    }
    try {
      await _channel.invokeMethod('openUrl', {'url': url});
    } catch (e) {
      debugPrint('Failed to open URL via native: $e');
    }
  }

  /// Membuka tautan UI eksternal resmi (repositori GitHub, formulir umpan balik, situs resmi).
  static Future<void> openExternalLink(String url) async {
    if (!isTrustedExternalUiUrl(url)) {
      debugPrint('Blocked untrusted external UI URL: $url');
      return;
    }
    try {
      await _channel.invokeMethod('openUrl', {'url': url});
    } catch (e) {
      debugPrint('Failed to open external link via native: $e');
    }
  }

  static String? _promptedVersion;
  static bool _isShowingDialog = false;
  static VoidCallback? _pendingUnlockListener;

  /// Membatalkan listener pop-up pembaruan yang menunggu kunci dibuka
  /// agar tidak terjadi kebocoran listener atau menahan [BuildContext] yang sudah di-dispose.
  static void cancelPendingPrompt() {
    final existing = _pendingUnlockListener;
    if (existing != null) {
      Lock.instance.isLocked.removeListener(existing);
      _pendingUnlockListener = null;
    }
  }

  /// Memeriksa pembaruan dan otomatis memunculkan pop-up dialog ke pengguna jika ada rilis baru.
  static Future<AppUpdateInfo?> checkAndNotify(
    WidgetRef ref, {
    BuildContext? context,
  }) async {
    final info = await checkForUpdate();
    if (info != null && info.hasUpdate) {
      ref.read(availableUpdateProvider.notifier).setUpdate(info);

      if (context != null &&
          context.mounted &&
          _promptedVersion != info.latestVersion &&
          !_isShowingDialog) {
        // Jika aplikasi sedang terkunci dengan PIN, tunggu sampai pengguna selesai membuka kunci
        if (Lock.instance.isLocked.value) {
          cancelPendingPrompt();
          void listener() {
            if (!context.mounted) {
              cancelPendingPrompt();
              return;
            }
            if (!Lock.instance.isLocked.value) {
              cancelPendingPrompt();
              if (_promptedVersion != info.latestVersion && !_isShowingDialog) {
                _promptedVersion = info.latestVersion;
                showUpdateDialog(context, info);
              }
            }
          }

          _pendingUnlockListener = listener;
          Lock.instance.isLocked.addListener(listener);
        } else {
          _promptedVersion = info.latestVersion;
          showUpdateDialog(context, info);
        }
      }
    }
    return info;
  }

  /// Memeriksa apakah ada pembaruan rilis terbaru di GitHub.
  static Future<AppUpdateInfo?> checkForUpdate() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final installedVersion = await getInstalledVersion();
      final request = await client
          .getUrl(Uri.parse(_latestReleaseApi))
          .timeout(_apiRequestTimeout);
      request.headers.set('User-Agent', 'Wall-o-Pay-Android/$installedVersion');
      request.headers.set('Accept', 'application/vnd.github.v3+json');

      final response = await request.close().timeout(_apiRequestTimeout);
      if (response.statusCode != 200) {
        return null;
      }

      final body = await readBoundedUtf8Body(response);

      final data = jsonDecode(body) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] as String? ?? '').trim();
      final cleanTag = rawTag.startsWith('v') ? rawTag.substring(1) : rawTag;
      final releaseName = (data['name'] as String? ?? 'Wall o\' Pay $rawTag')
          .trim();
      final releaseNotes = (data['body'] as String? ?? '').trim();
      final releasePageUrl = (data['html_url'] as String? ?? '').trim();

      // Pilih URL download APK yang sesuai ABI perangkat (fallback ke Wall_o_Pay.apk)
      final assets = data['assets'] as List<dynamic>?;
      final supportedAbis = await getSupportedAbis();
      final downloadUrl = selectBestApkDownloadUrl(assets, supportedAbis);

      final hasUpdate = _isVersionGreater(cleanTag, installedVersion);

      return AppUpdateInfo(
        currentVersion: installedVersion,
        latestVersion: cleanTag,
        releaseName: releaseName,
        releaseNotes: releaseNotes,
        downloadUrl: downloadUrl,
        releasePageUrl: releasePageUrl,
        hasUpdate: hasUpdate,
      );
    } catch (e) {
      debugPrint('Error checking for updates: $e');
      return null;
    } finally {
      client.close();
    }
  }

  /// Membandingkan dua nomor versi SemVer (misal "1.2.3" > "1.2.2").
  static bool _isVersionGreater(String remote, String current) {
    if (remote.isEmpty) return false;
    final rParts = remote.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final cParts = current.split('.').map((p) => int.tryParse(p) ?? 0).toList();

    while (rParts.length < 3) {
      rParts.add(0);
    }
    while (cParts.length < 3) {
      cParts.add(0);
    }

    for (var i = 0; i < 3; i++) {
      if (rParts[i] > cParts[i]) return true;
      if (rParts[i] < cParts[i]) return false;
    }
    return false;
  }

  /// Memeriksa update dan langsung memunculkan dialog/snackbar.
  static Future<void> checkAndPromptUpdate(
    BuildContext context, {
    WidgetRef? ref,
    bool silentIfUpToDate = false,
  }) async {
    final info = await checkForUpdate();
    if (info != null && info.hasUpdate && ref != null) {
      ref.read(availableUpdateProvider.notifier).setUpdate(info);
    }
    if (!context.mounted) return;

    if (info != null && info.hasUpdate) {
      showUpdateDialog(context, info);
    } else if (!silentIfUpToDate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('You are using the latest version ({version}).', {
              'version': 'v$currentVersion',
            }),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Menampilkan dialog pembaruan aplikasi modern.
  static void showUpdateDialog(BuildContext context, AppUpdateInfo info) {
    if (_isShowingDialog) return;
    _isShowingDialog = true;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.48),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final colors = ctx.themeColors;
        final radius = BorderRadius.circular(28);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: CustomPaint(
                  foregroundPainter: GlassRimBorderPainter(
                    radius: 28,
                    isDark: colors.isDark,
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: colors.isDark
                            ? const [Color(0xC228134A), Color(0xD9100626)]
                            : const [Color(0xEBFAF8FE), Color(0xD9EFE8FA)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: colors.isDark ? 0.45 : 0.14,
                          ),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.primary.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Icon(
                                Icons.rocket_launch_rounded,
                                color: colors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ctx.tr('Update Available!'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'v${info.currentVersion} ➔ v${info.latestVersion}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          ctx.tr(
                            'A new version of Wall o\' Pay is ready with the latest improvements:',
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (info.releaseNotes.isNotEmpty)
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 180),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colors.isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : colors.surfaceContainer.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colors.glassBorder.withValues(alpha: 0.6),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: Text(
                                info.releaseNotes,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.88,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          ctx.tr('Tap below to download and install the new APK.'),
                          style: TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: colors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(ctx.tr('Later')),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              icon: const Icon(Icons.download_rounded, size: 18),
                              label: Text(ctx.tr('Update Now')),
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: colors.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                openUrl(info.downloadUrl);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) {
      _isShowingDialog = false;
    });
  }
}
