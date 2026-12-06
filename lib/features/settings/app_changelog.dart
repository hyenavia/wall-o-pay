/// Data riwayat pembaruan versi aplikasi ([AppChangelog]) dalam dua bahasa (EN/ID)
/// beserta komponen bottom sheet penampil catatan rilis di dalam aplikasi.
library;

import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/update_checker.dart';

/// Tipe perubahan dalam catatan rilis.
enum ChangeType { added, changed, fixed }

/// Item catatan perubahan dengan dukungan bilingual (EN/ID).
class ChangeItem {
  final ChangeType type;
  final String textEn;
  final String textId;

  const ChangeItem({
    required this.type,
    required this.textEn,
    required this.textId,
  });
}

/// Entri rilis per versi.
class ReleaseEntry {
  final String version;
  final String dateEn;
  final String dateId;
  final bool isCurrent;
  final List<ChangeItem> changes;

  const ReleaseEntry({
    required this.version,
    required this.dateEn,
    required this.dateId,
    this.isCurrent = false,
    required this.changes,
  });
}

/// Sumber data changelog aplikasi Wall o' Pay.
class AppChangelog {
  static const List<ReleaseEntry> releases = [
    ReleaseEntry(
      version: '4.0.0',
      dateEn: 'December 7, 2026',
      dateId: '7 Desember 2026',
      isCurrent: true,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn:
              'Misty Pine — Hybrid Mix Era Launch — Complete visual overhaul to the calm Alpine Pine & River Mist design system, paired with the Vault Lock splash screen, transparent Android launcher icon, and Mint Tap notification chime.',
          textId:
              'Peluncuran Era Misty Pine — Hybrid Mix — Perombakan visual menyeluruh ke sistem desain Alpine Pine & River Mist yang tenang, dipadukan dengan splash screen Vault Lock, ikon peluncur Android transparan, dan nada notifikasi Mint Tap.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Unified Brand Identity & Legacy Cleanup — Standardized the official tagline ("Clearer cashflow, calmer days.") across the app and web portal while retiring all legacy Vice City and Botanical theme aliases.',
          textId:
              'Identitas Merek Terpadu & Pembersihan Legacy — Menyatukan tagline resmi ("Arus kas lebih jernih, hari lebih tenang.") di seluruh aplikasi dan portal web serta membersihkan seluruh alias tema lama.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.11.4',
      dateEn: 'December 7, 2026',
      dateId: '7 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Completed the Misty Pine — Hybrid Mix brand rewrite across Flutter UI, docs, web landing page, and PWA metadata, unifying the official tagline to "Clearer cashflow, calmer days." and improving Settings profile card readability.',
          textId:
              'Menyelesaikan penulisan ulang branding Misty Pine — Hybrid Mix di seluruh antarmuka Flutter, dokumentasi, landing page web, dan metadata PWA dengan menyatukan tagline resmi menjadi "Arus kas lebih jernih, hari lebih tenang." serta meningkatkan kontras kartu profil Pengaturan.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Refined the landing page hero mascot proportions so Wendy sits cleanly within the viewport and removed the redundant key-art banner section, plus added a v3.11.0 Misty Pine milestone to the web changelog.',
          textId:
              'Menyesuaikan ukuran maskot Wendy di hero landing page agar proporsional dan tidak menyentuh navbar/tepi bawah, menghapus bagian banner key-art yang berlebih, serta menambahkan milestone v3.11.0 Misty Pine di halaman changelog web.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Migrated all source and test modules to canonical Misty Pine color tokens (AppColors.misty*, AppThemeColors.mistyPineHybrid) and removed retired legacy theme aliases, dead localization keys, and the obsolete .ideas/ folder.',
          textId:
              'Memigrasikan seluruh kode sumber dan pengujian ke token warna kanonikal Misty Pine (AppColors.misty*, AppThemeColors.mistyPineHybrid) serta membersihkan seluruh alias tema lama, kunci lokalisasi usang, dan folder konsep .ideas/.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.11.3',
      dateEn: 'December 7, 2026',
      dateId: '7 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Refined the Flutter Splash Screen footer to float seamlessly over the Dark Alpine Pine canopy (removing the contrasting light bottom box and unifying the bottom navigation bar to #12232B) while preserving the 3-layer Vault Lock emblem and 9-glyph kinetic wordmark.',
          textId:
              'Merapikan footer Splash Screen Flutter agar menyatu transparan di atas kanopi Dark Alpine Pine (menghapus kotak terang di bawah dan menyamakan bilah navigasi sistem ke #12232B) dengan tetap mempertahankan emblem Vault Lock 3-layer dan wordmark kinetik 9-glyph.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Switched Android Home Screen launcher icons to a clean transparent floating emblem generated from logo.png (with #12232B iOS fallback) and updated BrandMark to BoxFit.contain.',
          textId:
              'Mengubah ikon Home Screen Android menjadi emblem transparan tanpa kotak latar belakang langsung dari logo.png (dengan latar iOS #12232B) serta memperbarui BrandMark ke BoxFit.contain.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.11.2',
      dateEn: 'December 7, 2026',
      dateId: '7 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn:
              'Upgraded the Flutter Splash Screen to Vault Lock — Misty Pine Hybrid Mix with 3-layer converging emblem, 9-glyph kinetic wordmark with eucalyptus apostrophe snap, Shaded River-Mist footer deck, and Android 12+ native splash handoff.',
          textId:
              'Memperbarui Splash Screen Flutter ke Vault Lock — Misty Pine Hybrid Mix dengan emblem 3-layer konvergen, wordmark kinetik 9-glyph beraksen apostrof eucalyptus, dek bawah Shaded River-Mist, dan handoff native splash Android 12+.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn:
              'Added the custom Mint Tap notification chime (G5 → D6 glass-marimba) across all Android reminder and alert channels with automatic legacy channel cleanup and R8 shrink protection.',
          textId:
              'Menambahkan ringtone notifikasi khusus Mint Tap (glass-marimba G5 → D6) pada seluruh channel pengingat & peringatan Android lengkap dengan pembersihan channel lama dan proteksi R8.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.11.1',
      dateEn: 'December 6, 2026',
      dateId: '6 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Streamlined all mascot illustrations across the app and web showcase to the 10 Misty Pine expression assets and unified all logos & launcher icons around the single logo.png emblem paired with crisp Outfit typography.',
          textId:
              'Menyederhanakan seluruh ilustrasi maskot di aplikasi & web menjadi 10 aset ekspresi Misty Pine serta menyatukan seluruh logo & ikon launcher menggunakan satu emblem logo.png bersama tipografi Outfit.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn:
              'Removed all remaining legacy purple gradients, orbs, and obsolete daylight rules from the web landing page and changelog stylesheets.',
          textId:
              'Menghapus seluruh sisa gradien, orb, dan aturan warna ungu tema lama pada landing page dan halaman changelog web.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.11.0',
      dateEn: 'December 6, 2026',
      dateId: '6 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn:
              'Introduced the unified Misty Pine — Hybrid Mix design system (DESIGN.md): deep alpine pine header canopy, smoked-glass Hero Card, and floating pine dock paired with low-glare shaded river-mist reading surfaces (100% WCAG AA verified), without altering existing screen layouts.',
          textId:
              'Hadir dengan sistem desain tunggal Misty Pine — Hybrid Mix (DESIGN.md): kanopi header pinus gelap-lembut, Hero Card kaca gelap, dan dock pinus melayang berpadu dengan area baca river-mist teduh tanpa silau (terverifikasi WCAG AA 100%), tanpa mengubah tata letak layar yang sudah ada.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn:
              'Rebuilt the Flutter Splash Screen in a calm staged style with a breathing eucalyptus halo, luminous wordmark sheen sweep, seamless #12232B Android cold-start backdrop, and refreshed Misty Pine brand, launcher icons, and mascot poses/expressions.',
          textId:
              'Membangun ulang Splash Screen Flutter bergaya tenang bertahap dengan breathing halo eucalyptus, efek kilau wordmark, latar cold-start Android #12232B yang menyatu mulus, serta pembaruan aset logo, ikon launcher, dan pose/ekspresi maskot Misty Pine.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Unified theme rendering into a single Misty Pine Hybrid Mix mode (removing the Sunset/Daylight switcher from Settings and NavigationRail) and redesigned the Web Landing Page & Changelog (docs/) to match.',
          textId:
              'Menyatukan tampilan ke satu tema tunggal Misty Pine Hybrid Mix (menghapus tombol ganti tema Sunset/Daylight di Pengaturan dan NavigationRail) serta menyelaraskan desain Web Landing Page & Changelog (docs/).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.10.4',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn:
              'Hardened CI/CD release pipeline (main-only trigger, separated least-privilege build & publish jobs, SHA-pinned GitHub Actions, always-run keystore cleanup, and SHA256SUMS verification), fixed GitHub & Feedback links via a dedicated HTTPS allowlist, and capped Update Checker API response size/timeout.',
          textId:
              'Memperketat pipeline rilis CI/CD (pemicu khusus main, pemisahan job build & publish least-privilege, pin commit SHA GitHub Actions, pembersihan keystore otomatis, serta verifikasi SHA256SUMS), memperbaiki tautan GitHub & Masukan melalui allowlist HTTPS terpisah, dan membatasi ukuran/timeout respons Update Checker.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn:
              'Hardened Android Share Intent IPC (off-UI-thread copy with timeout, self-URI rejection, image magic-byte check, bounded pre-unlock staging, HTTPS-only URL launch), eliminated TransactionParser ReDoS, and added atomic pre-validated JSON backup import with non-destructive budget config merge and safe date/time clamping.',
          textId:
              'Memperketat keamanan Android Share Intent IPC (salin gambar di luar UI thread dengan timeout, blokir self-URI & validasi magic-byte gambar, antrean & staging terbatas sebelum unlock, URL khusus HTTPS), menghilangkan ReDoS pada TransactionParser, serta menambahkan validasi atomik impor backup JSON, merge konfigurasi anggaran non-destruktif, dan penjagaan batas tanggal/waktu.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Hardened authentication & Firestore security: switched login and password reset to email-only (closing public /usernames lookup and binding /users/{uid}.email to Firebase Auth token), added atomic sign-up rollback with sync gating, and made account deletion fail-closed when cloud wipe fails.',
          textId: 'Memperketat keamanan autentikasi & Firestore: beralih ke login & reset sandi khusus email (menutup akses publik /usernames dan mengikat email /users/{uid} ke token Firebase Auth), menambahkan rollback pendaftaran atomik dengan penjagaan sync, serta membuat hapus akun fail-closed bila pembersihan cloud gagal.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Hardened App Lock and multi-account privacy: fail-closed Forgot-PIN with explicit post-login confirmation, monotonic auto-lock & lockout timers, complete logout/account-switch cleanup, persistent Guest merge choice, Android 12+ device-transfer exclusion, and redacted budget alert notifications.',
          textId: 'Memperketat keamanan App Lock & privasi multi-akun: pemulihan Lupa PIN fail-closed dengan konfirmasi eksplisit pasca-login, timer auto-lock & lockout monotonik tahan manipulasi jam OS, pembersihan total saat logout/ganti akun, persistensi pilihan data Tamu, perlindungan transfer perangkat Android 12+, serta redaksi notifikasi anggaran.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Rolled back the post-splash Sunset Bloom overlay so LockGate never remounts and biometric fingerprint unlock prompts cleanly once.',
          textId: 'Melakukan rollback overlay Sunset Bloom pasca-Splash agar LockGate tidak ter-remount dan verifikasi sidik jari kembali cukup 1 kali.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Switched scrolling glass cards and dock to a pre-blurred coastal bokeh canvas + acrylic glass surfaces (zero real-time scroll blur), removed SliverList.builder scroll stagger on Transactions, and tightened StaggeredFadeSlide to 220ms for smoother 60/120fps interactions.',
          textId: 'Mengganti blur real-time pada kartu scroll & dock ke kanvas bokeh pre-blurred + kaca akrilik (nol beban blur saat scroll), menghapus stagger pada daftar scroll Transaksi, serta mempercepat StaggeredFadeSlide ke 220ms agar interaksi jauh lebih mulus 60/120fps.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.10.3',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added a lightweight, theme-aware Sunset Bloom sweep transition right after Splash Screen that seamlessly bridges into PIN Lock, Onboarding, Auth, or Home without blocking touch input.',
          textId: 'Menambahkan transisi sapuan cahaya Sunset Bloom yang ringan dan adaptif tema tepat setelah Splash Screen, menyambung mulus ke layar PIN, Onboarding, Login, maupun Beranda tanpa menghalangi sentuhan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.10.2',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Major 60/120fps Android rendering optimization: froze AmbientGlassCanvas orbs in a static RepaintBoundary, unified AppCard/HeroCard/rail blur to a single sigma:12 GPU pass, and added cacheWidth wallpaper hints while preserving 100% True Glassy V24 aesthetics.',
          textId: 'Optimasi performa rendering 60/120fps di Android: membekukan orb AmbientGlassCanvas di dalam RepaintBoundary statis, menyeragamkan blur AppCard/HeroCard/rail ke 1 GPU pass sigma:12, serta menambah cacheWidth wallpaper tanpa mengurangi estetika True Glassy V24.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Eliminated scroll-start jitter and tab-switch stutter by scoping TactilePressSurface to tappable cards only, releasing Opacity/Transform layers after animation settles, removing full-screen tab replay saveLayers, and switching Add Transaction to a pure GPU slide transition.',
          textId: 'Menghilangkan jeda saat mulai scroll dan patah-patah saat pindah tab/buka Tambah Transaksi dengan membatasi TactilePressSurface hanya pada kartu yang bisa diklik, melepas layer Opacity/Transform saat diam, menghapus saveLayer replay tab, dan memakai transisi slide murni.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.10.1',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added a GPU-friendly Glassy Rise & Emerge transition (16% slide + 0.95->1.0 scale + fade, 300ms) for the Add/Edit Transaction page, releasing transition layers at rest for 60fps scrolling.',
          textId: 'Menambahkan transisi Glassy Rise & Emerge ramah GPU (slide 16% + scale 0.95->1.0 + fade, 300ms) untuk halaman Tambah/Ubah Transaksi yang melepas layer transisi saat diam agar scroll tetap 60fps.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added staggered frosted card entrances and smooth AnimatedSize expand/collapse motion for More details on the Add/Edit Transaction page.',
          textId: 'Menambahkan animasi masuk berurutan pada kartu form transaksi dan buka-tutup halus (AnimatedSize) untuk panel Detail lainnya.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.10.0',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Redesigned Add/Edit Transaction into a fast full-screen True Glassy V24 page with a clear Back button, pinned Save bar, glassy type switcher, top-6 horizontal category row with All Categories picker, and decluttered 3-card layout.',
          textId: 'Merombak halaman Tambah/Ubah Transaksi menjadi halaman penuh True Glassy V24 yang responsif dengan tombol Kembali yang jelas, tombol Simpan tersemat di bawah, pemilih tipe pil kaca, 1 baris kategori teratas + pemilih Semua Kategori, serta tata letak 3 kartu yang lega.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.9.1',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Lowered and grounded the center Add Transaction button inside the Floating Glass Capsule Dock with a 64x64 circle, plus icon, and crisp ADD / CATAT label.',
          textId: 'Menurunkan posisi tombol tengah Tambah Transaksi agar duduk menyatu di dalam Floating Glass Capsule Dock dengan ukuran 64x64, ikon plus, dan label ringkas CATAT / ADD.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.9.0',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added a Glassy V7 Semi-Circle Gauge for Financial Health Score (Vitality) and a Bar/Curve mode toggle introducing a smooth gradient Area Line Chart for 6-period cashflow trends.',
          textId: 'Menambahkan meteran setengah lingkaran (Semi-Circle Gauge) bergaya Glassy V7 untuk Skor Kesehatan Finansial serta toggle Batang/Kurva dengan grafik Kurva Area gradien halus pada tren arus kas 6 periode.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Upgraded Expense Donut Chart with centered Total/Category readouts and slice pop-out, plus capsule gradient bars and interactive frosted tooltips across Insights charts.',
          textId: 'Memperbarui diagram donat pengeluaran dengan ringkasan Total/Kategori di tengah serta efek pop-out irisan, ditambah batang kapsul gradien dan tooltip kaca interaktif pada seluruh grafik Insights.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.13',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Launched a dedicated True Glassy V24 Changelog page at /changelog/ showcasing every Wall o\' Pay release from v1.0.0 to latest with instant search, era filters, milestone jumps, and EN/ID support.',
          textId: 'Meluncurkan halaman Changelog khusus bergaya True Glassy V24 di /changelog/ yang memuat seluruh rilis Wall o\' Pay dari v1.0.0 hingga terbaru lengkap dengan pencarian instan, filter era, lompatan milestone, dan dukungan EN/ID.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.12',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Updated the landing page theme switcher cards to use the authentic Vice City Sunset and Daylight coastal banners from the Flutter Settings profile card.',
          textId: 'Memperbarui kartu pemilih tema pada landing page menggunakan gambar pantai Vice City Sunset dan Daylight asli dari kartu profil Pengaturan aplikasi Flutter.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.11',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Upgraded Total Budget, Category Budget, Amount Calculator, and every remaining non-sensitive input bottom sheet and confirmation dialog across Transactions, Categories, Accounts, Goals, Debts, Installments, Recurring, Insights, Reports, Settings, and Profile to optical frosted GlassDialog and GlassSheetContainer surfaces.',
          textId: 'Memperbarui dialog Total Anggaran, Anggaran Kategori, Kalkulator Nominal, serta seluruh bottom sheet input dan dialog non-sensitif di Transaksi, Kategori, Akun, Target, Utang, Cicilan, Jadwal Rutin, Insights, Laporan, Pengaturan, dan Profil ke permukaan kaca optik buram GlassDialog dan GlassSheetContainer.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.10',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Upgraded About Wall o\' Pay, Version Changelog, Update Available dialog, Pulse & Goal sheets, and all app-wide bottom sheets, dialogs, menus, and snackbars to True Glassy V24 frosted acrylic surfaces.',
          textId: 'Memperbarui halaman Tentang Wall o\' Pay, Riwayat Pembaruan, dialog Pembaruan Tersedia, sheet Pulse & Target, serta seluruh bottom sheet, dialog, menu, dan snackbar ke permukaan kaca akrilik True Glassy V24.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Restored the clean WhatsApp-style Profile photo experience (circular avatar, camera badge, Camera/Gallery/View/Remove sheet, cropper, and full-screen viewer) without avatar frame borders or chibi avatar tabs.',
          textId: 'Mengembalikan tampilan foto Profil bersih bergaya WhatsApp (avatar bulat tanpa bingkai, badge kamera, sheet Kamera/Galeri/Lihat/Hapus, pemotong foto, dan tampilan layar penuh) tanpa bingkai border maupun tab avatar chibi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.9',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed the landing page floating capsule header overflow on desktop and unified all header buttons into concentric full-pill shapes.',
          textId: 'Memperbaiki tombol header kapsul mengambang di landing page yang keluar batas dan menyelaraskan seluruh tombol header menjadi bentuk pil konsentris.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Synced landing page Sunset and Daylight wallpapers directly with the Flutter Vice City coastal and vertical wallpaper series across desktop, mobile, and phone mockups.',
          textId: 'Menyamakan wallpaper Sunset dan Daylight landing page dengan seri wallpaper pantai dan vertikal Vice City milik aplikasi Flutter pada desktop, mobile, dan mockup ponsel.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.8',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'True Glassy V24 parity across Categories, Debts & Splits, Installments, Recurring & Subscriptions, Profile, and Onboarding, complete with frosted secondary app bars and a frosted Exit App dialog.',
          textId: 'Paritas True Glassy V24 penuh pada halaman Kategori, Utang & Patungan, Cicilan, Jadwal Rutin, Profil, dan Onboarding, lengkap dengan app bar sekunder buram dan dialog Keluar Aplikasi berkaca akrilik.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed split-bill icon contrast in the Debts & Splits app bar on Vice City Daylight mode.',
          textId: 'Memperbaiki kontras ikon patungan di app bar halaman Utang & Patungan pada mode Vice City Daylight.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Aligned the web landing page to True Glassy V24 with a clearer live theme wallpaper, frosted acrylic cards, a floating glass capsule header on desktop scroll, and updated interactive phone mockups.',
          textId: 'Menyelaraskan landing page web ke True Glassy V24 dengan wallpaper tema lebih jernih, kartu kaca akrilik buram, header kapsul kaca mengambang saat scroll desktop, dan mockup ponsel interaktif terbaru.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.7',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'True Glassy V24 Acrylic Cards & Glassy V5/V10 Navigation — Upgraded cards & HeroCard with real grouped optical blur (BackdropGroup + BackdropFilter.grouped) and diagonal rim lighting while keeping Vice City Sunset & Daylight themes vivid, plus a Floating Glass Capsule Dock, collapsible Glassy Sidebar for landscape/tablet, and silky tab transitions.',
          textId: 'Kartu Kaca Optik True Glassy V24 & Navigasi Glassy V5/V10 — Meningkatkan kartu & HeroCard dengan blur optik nyata (BackdropGroup + BackdropFilter.grouped) serta rim cahaya diagonal sambil menjaga karakter Vice City Sunset & Daylight tetap menonjol, ditambah Floating Glass Capsule Dock, Glassy Sidebar lipat-buka untuk landscape/tablet, dan transisi pindah tab yang lebih halus.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.6',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Landing Page Audit & Polish — Fixed header scroll-spy staying on Capabilities at the Hero, enabled repeatable scroll animations up and down, synced phone mockups to Vice City Daylight, unified Android Widgets backdrop with panorama.png, and cleaned copy & mobile accessibility.',
          textId: 'Perbaikan & Audit Landing Page — Memperbaiki tombol aktif header yang tertahan di Capabilities saat di Hero, mengaktifkan animasi scroll berulang naik-turun, menyelaraskan mockup HP ke tema Vice City Daylight, memakai panorama.png pada blok Widget Android di kedua tema, serta merapikan copywriting & aksesibilitas mobile.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.5',
      dateEn: 'December 2, 2026',
      dateId: '2 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Glassy Dashboard V24 Landing Page Parity — Brought blurred Sunset/Daylight theme wallpapers, frosted glass cards, softened Lavender-Sapphire Daylight tokens, staggered scroll reveals, 0ms tactile press, animated progress/dial sweeps, and interactive phone dock controls to the web landing page.',
          textId: 'Penyelarasan Glassy Dashboard V24 di Landing Page — Menghadirkan wallpaper tema Sunset/Daylight ter-blur, kartu frosted glass, palet Daylight Lavender-Safir terbaru, animasi scroll berjeda, respons tekan 0ms, sapuan progress/dial, serta dock mockup HP interaktif ke halaman web.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.4',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Refreshed Brand Assets, Launcher Icons & Web Favicons — Regenerated multi-platform launcher icons (Android, iOS, Web, Windows), upgraded landing page favicons from the new logo.png, updated landing page PNG links & wordmark dimensions, rounded BrandMark corners, and compressed brand PNGs for lighter app & web loading.',
          textId: 'Pembaruan Aset Brand, Ikon Launcher & Favicon Web — Meregenerasi ikon launcher multi-platform (Android, iOS, Web, Windows), memperbarui favicon landing page dari logo.png terbaru, memperbaiki tautan PNG & dimensi wordmark landing page, membulatkan sudut BrandMark, serta mengompresi PNG brand agar aplikasi & web lebih ringan.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unused Asset Cleanup — Removed unused legacy themes, obsolete raster icon packs, and unreferenced media assets from the app bundle and landing page to keep builds lean.',
          textId: 'Pembersihan Aset Tidak Terpakai — Menghapus aset tema lama, paket ikon raster usang, dan media yang tidak lagi direferensikan dari bundle aplikasi serta landing page agar ukuran build tetap ramping.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.3',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Responsive Hybrid Vice City Splash Screen — Upgraded the splash screen with theme-aware Vice City portrait & coastal landscape artwork, contrast-calibrated glass scrim, adaptive compact/landscape/tablet layouts, and a smooth sliding loading indicator.',
          textId: 'Layar Pembuka Vice City Responsif — Memperbarui splash screen dengan artwork pesisir Vice City (portrait & landscape) sesuai tema Sunset/Daylight, lapisan glass scrim berkalibrasi kontras, tata letak adaptif untuk layar kecil/landscape/tablet, serta indikator loading geser yang halus.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.2',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Consistent Glassy Responsiveness Across All Tabs — Extended staggered entrances, 0ms tactile press feedback on chips & tab switchers, and animated progress bars across Transactions, Budget, Insights, Goals, Accounts, and Settings.',
          textId: 'Responsivitas Glassy Merata di Seluruh Tab — Memperluas animasi masuk berjeda, respons tekan taktil 0ms pada chip & bilah tab, serta animasi sapuan progress bar ke seluruh blok di Transaksi, Anggaran, Analisis, Impian, Akun, dan Pengaturan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.1',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Glassy Dashboard Tactile Responsiveness & Theme Wallpaper — Added softly blurred Vice City Sunset & Daylight background artwork behind frosted glass cards, upgraded all cards and HeroCard to 0ms tactile press feedback, and added tab-switch entrance replay without resetting scroll position.',
          textId: 'Responsivitas Taktil & Latar Wallpaper Tema Glassy Dashboard — Menghadirkan kembali latar ilustrasi Vice City Sunset & Daylight ter-blur halus di balik kartu kaca, meningkatkan seluruh kartu & HeroCard dengan respons tekan instan 0ms, serta menambahkan pemutaran ulang animasi masuk saat berpindah tab tanpa mereset posisi gulir.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.8.0',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Glassy Dashboard V24 (Full App Milestone) — Completed Fase 4 with a frosted glass bottom navigation dock, glass-framed dialogs & bottom sheets, and unified AmbientGlassCanvas + motion polish across Budget, Goals, Accounts, More, Settings, and Transaction Form.',
          textId: 'Glassy Dashboard V24 (Pembaruan Menyeluruh) — Menyelesaikan Fase 4 dengan bilah navigasi bawah kaca buram (frosted dock), garis tepi kaca pada dialog & bottom sheet, serta keselarasan AmbientGlassCanvas dan animasi pada Anggaran, Impian, Akun, Fitur Lainnya, Pengaturan, dan Form Transaksi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.8',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Glassy Dashboard V24 Motion Calibration — Upgraded staggered entrances to springy scale + slide + fade across individual Bento tiles, synced radial ring percentages & Vitality Score count-ups with the arc sweep, animated all Bento KPI amounts, and refined Insights tab switch transitions.',
          textId: 'Kalibrasi Animasi Glassy Dashboard V24 — Meningkatkan animasi masuk berjeda dengan scale membal + slide + fade pada tiap kartu Bento, menyinkronkan hitungan persentase cincin radial & Skor Kesehatan Finansial dengan sapuan garis, menganimasikan angka KPI Bento, serta menghaluskan transisi pindah tab di Analisis.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.7',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Fase 3 Glassy Dashboard V24 (Transactions, Insights & Motion System) — Added staggered card entrances, tactile press feedback on glass cards, smooth period/tab transitions, ambient orb entrance + scroll parallax, Bento flow summary in Transactions, and a frosted glass tab switcher in Insights.',
          textId: 'Fase 3 Glassy Dashboard V24 (Transaksi, Analisis & Sistem Animasi) — Menambahkan animasi kemunculan berurutan, umpan balik tekan taktil pada kartu kaca, transisi halus periode/tab, animasi masuk & parallax orb di kanvas, ringkasan Bento di Transaksi, serta bilah tab kaca di Analisis.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.6',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Glassy Dashboard V24 Foundation & Home Overhaul — Replaced the legacy Home canopy & curved sheet split with AmbientGlassCanvas, upgraded cards to translucent frosted glass with top-edge specular highlights, refreshed the Balance HeroCard with vivid Sunset/Sapphire gradients, and redesigned Daily Financial Pulse into a 2-column Bento grid.',
          textId: 'Fondasi Glassy Dashboard V24 & Perombakan Beranda — Mengganti header kanopi & lengkungan sheet lama dengan kanvas ambient kaca terpadu, meningkatkan kartu menjadi kaca transparan dengan kilau tepi atas, memperbarui HeroCard saldo dengan gradien aksen tegas, serta menata ulang Daily Financial Pulse menjadi grid Bento 2-kolom.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.5',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Stage 1 UI Redesign (Home, Transactions, Insights & Soft Daylight) — Added animated radial progress rings to Daily Financial Pulse and Financial Health Score, consolidated the Transactions period flow summary, softened the optional Vice City Daylight palette so it is comfortable on the eyes, and cleaned up legacy card borders and glow shadows.',
          textId: 'Pembaruan UI Tahap 1 (Beranda, Transaksi, Analisis & Daylight Lembut) — Menambahkan ring progres radial animatif pada Daily Financial Pulse dan Skor Kesehatan Finansial, menyatukan kartu ringkasan arus periode di Transaksi, melembutkan palet opsional Vice City Daylight agar nyaman di mata, serta merapikan garis tepi dan bayangan kartu.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.4',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Radial Card & Soft Daylight — Added a synced radial progress ring to the phone & widget previews, applied single-card featured hierarchy in Vice City Sunset, added smooth calibrator number tweening, and softened the optional Daylight palette.',
          textId: 'Kartu Radial & Mode Daylight Lembut di Landing Page — Menambahkan ring progres radial tersinkronisasi pada pratinjau ponsel & widget, menyorot satu kartu utama di Vice City Sunset, menambahkan tween angka halus pada kalibrator, dan melembutkan palet opsional Daylight agar tidak silau.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.3',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Dark Vice City Sunset Landing Page + Daylight Toggle — Restored the nocturnal Vice City Sunset canvas in docs/ with divider-separated capabilities and an optional Vice City Daylight theme toggle.',
          textId: 'Halaman Landing Dark Vice City Sunset + Toggle Daylight — Mengembalikan kanvas gelap Vice City Sunset di docs/ dengan strip keunggulan berpemisah garis halus serta toggle tema opsional Vice City Daylight.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.2',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Editorial Light Landing Page — Adopted the Editorial Light layout (Playfair Display & DM Sans) in docs/ with a live Vice City Sunset and Vice City Daylight theme switcher alongside Wendy mascot and full EN/ID + IDR/USD interactive previews.',
          textId: 'Halaman Landing Editorial Light — Menerapkan tata letak Editorial Light (Playfair Display & DM Sans) di docs/ dengan pengalih tema Vice City Sunset dan Vice City Daylight bersama maskot Wendy serta pratinjau interaktif EN/ID + IDR/USD.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.1',
      dateEn: 'December 1, 2026',
      dateId: '1 Desember 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Refinement — Cleaned up docs/index.html, docs/style.css, and docs/script.js for stronger contrast, hairline surface hierarchy, tabular numbers, and concise EN/ID copy.',
          textId: 'Penyempurnaan Halaman Landing — Merapikan docs/index.html, docs/style.css, dan docs/script.js agar kontras lebih kuat, hierarki surface lebih bersih, angka tabular konsisten, dan teks EN/ID lebih ringkas.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.7.0',
      dateEn: 'November 30, 2026',
      dateId: '30 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Cashflow vs. Savings / Emergency Separation — Set a default Account Role (Default Cashflow or Savings / Emergency) and switch Fund Mark per transaction so savings expenses do not trigger daily cashflow alerts.',
          textId: 'Pemisahan Dana Cashflow vs. Tabungan / Dana Darurat — Atur Peran Akun default (Cashflow atau Tabungan / Dana Darurat) dan ubah Pos Dana per transaksi agar pengeluaran dari tabungan tidak memicu kartu finansial harian.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.6.1',
      dateEn: 'November 30, 2026',
      dateId: '30 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Android R8 Release Build Fix — Added ProGuard rules for unused optional ML Kit scripts so release APK builds complete cleanly.',
          textId: 'Perbaikan Build Release Android R8 — Menambahkan aturan ProGuard untuk skrip opsional ML Kit yang tidak digunakan agar kompilasi APK release berjalan lancar.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.6.0',
      dateEn: 'November 30, 2026',
      dateId: '30 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Installments Module — Track mortgage, vehicle, electronics, and paylater installments with tenor progress, 1-tap wallet payment, due-date reminders, and cloud sync.',
          textId: 'Modul Cicilan — Catat cicilan rumah/KPR, kendaraan, elektronik, dan paylater lengkap dengan progres tenor, bayar 1-ketuk ke transaksi dompet, pengingat jatuh tempo, dan sinkronisasi cloud.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.5.0',
      dateEn: 'November 30, 2026',
      dateId: '30 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Offline Receipt OCR — Receipt images shared from other apps or picked via Camera/Gallery in the transaction form now automatically scan and fill the transaction amount, category, and note on-device.',
          textId: 'OCR Struk Offline — Gambar struk yang di-share dari aplikasi lain atau dipilih lewat Kamera/Galeri di form transaksi kini otomatis dipindai di perangkat untuk mengisi nominal, kategori, dan catatan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.4.2',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Cross-Device Profile Sync — Allowed profile frameId in Firestore rules, enabled automatic profile uploads in background debounced sync, and prevented stale/empty local states from overwriting cloud profile data.',
          textId: 'Sinkronisasi Profil Antar Perangkat — Mengizinkan frameId profil di aturan Firestore, mengaktifkan unggah profil otomatis saat sinkronisasi latar belakang, serta mencegah data lokal kosong menimpa profil cloud.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.4.1',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Simplified Appearance Selector — Kept only Sunset and Daylight options in Settings > Appearance, removing the System option.',
          textId: 'Penyederhanaan Pilihan Tema — Menyisakan opsi Sunset dan Daylight saja pada Pengaturan > Tampilan Tema dengan menghilangkan tombol System.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.4.0',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified Phosphor Duotone Iconography — Migrated all functional, category, wallet, filter, chart, security, and action custom PNG icons across the entire app to theme-adaptive Phosphor Duotone icons for unified styling and crisp contrast in both Vice City Sunset and Vice City Daylight, while preserving custom mascot illustrations, avatars, profile frames, and backgrounds.',
          textId: 'Ikonografi Phosphor Duotone Terpadu — Memigrasikan seluruh ikon fungsional, kategori, dompet, filter, grafik, keamanan, dan aksi dari PNG kustom ke Phosphor Duotone yang adaptif terhadap tema Vice City Sunset dan Vice City Daylight, sembari mempertahankan ilustrasi maskot Wendy, avatar, bingkai profil, dan latar belakang kustom.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.3.3',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phosphor Duotone Navigation — Switched bottom navigation, wide-screen navigation rail, quick-add FAB icon, and exit prompt icon to Phosphor Duotone icons for unified styling and crisp contrast in both Vice City Sunset and Vice City Daylight.',
          textId: 'Navigasi Phosphor Duotone — Mengganti ikon bilah navigasi bawah, navigation rail layar lebar, ikon tambah FAB, dan dialog keluar ke Phosphor Duotone agar lebih serasi dan kontras di tema Vice City Sunset maupun Vice City Daylight.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.3.2',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Vice City Daylight (Phase 2 — Core Tabs & Forms) — Migrated Home, Transactions, Transaction Form, Calculator Sheet, Budget, Insights, and Analytics Charts to adaptive semantic theme roles with Ocean Sapphire hero anchors and WCAG AA Daylight readability.',
          textId: 'Vice City Daylight (Fase 2 — Tab Inti & Formulir) — Memigrasikan layar Beranda, Transaksi, Formulir Transaksi, Kalkulator Mini, Anggaran, Wawasan, dan Grafik Analitik ke peran warna tema adaptif dengan hero card Ocean Sapphire dan keterbacaan WCAG AA di mode Daylight.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.3.0',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Vice City Daylight Light Theme (Phase 1) — Added WCAG AA-calibrated light theme tokens, three Daylight coastal background assets, theme switcher (Sunset / Daylight / System) in Settings, and light-adaptive core widgets while preserving Vice City Sunset as the default.',
          textId: 'Tema Terang Vice City Daylight (Fase 1) — Menambahkan token tema terang terkalibrasi WCAG AA, tiga aset latar pesisir Daylight, pemilih tema (Sunset / Daylight / Sistem) di Pengaturan, serta adaptasi komponen inti dengan tetap mempertahankan Vice City Sunset sebagai bawaan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.2.1',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Transparent Launcher Icon — Removed solid black corner edges on the launcher icon asset and regenerated platform icons with clean alpha transparency.',
          textId: 'Ikon Launcher Transparan — Menghapus tepi hitam solid di sudut aset ikon launcher dan menghasilkan ulang ikon platform dengan transparansi alpha yang rapi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.2.0',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Global Multi-Currency Support — Added selectable currency display (IDR default, USD, EUR, GBP, SGD, MYR, JPY) across Settings, Onboarding, quick chips, charts, and reports without altering existing local records, plus bilingual EN/ID & currency preview on the landing page.',
          textId: 'Dukungan Multi-Mata Uang Global — Menambahkan pilihan mata uang (default IDR, USD, EUR, GBP, SGD, MYR, JPY) di Pengaturan, Onboarding, chip cepat, grafik, dan laporan tanpa mengubah data lama, serta landing page dwibahasa EN/ID dengan simulasi mata uang.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.1.4',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Multi-Device & Motion Polish — Refined docs/ responsive breakpoints for phones (320px+), tablets (768px–1024px), and desktops, upgraded accessibility (skip link, 44×44px touch targets, aria-live), and streamlined purposeful UI motion.',
          textId: 'Penyempurnaan Multi-Perangkat & Motion Landing Page — Menyesuaikan breakpoint responsif docs/ untuk HP (320px+), tablet (768px–1024px), dan desktop, meningkatkan aksesibilitas (skip link, target sentuh 44×44px, aria-live), serta merapikan animasi UI.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.1.3',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'ABI-Aware Updates & Release Guidance — In-app update checker now detects device CPU ABI (arm64-v8a, armeabi-v7a, x86_64) automatically, and the landing page displays an ABI compatibility note with a direct link to alternative builds.',
          textId: 'Pembaruan Otomatis Sesuai ABI & Panduan Rilis — Pemeriksa pembaruan dalam aplikasi kini mendeteksi ABI CPU perangkat (arm64-v8a, armeabi-v7a, x86_64) secara otomatis, serta landing page menampilkan catatan kompatibilitas ABI beserta tautan ke varian lain.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.1.2',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Tablet & Landscape Responsive Layout — Added adaptive NavigationRail (compact at 600dp+, extended at 900dp+), centered content/auth/bottom-sheet max widths, and adaptive profile customizer grids.',
          textId: 'Layout Responsif Tablet & Landscape — Menambahkan NavigationRail adaptif (ringkas mulai 600dp, diperluas mulai 900dp), batas lebar konten/auth/bottom sheet yang terpusat, serta grid kustomisasi profil adaptif.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.1.1',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'APK Size Optimization — Enabled --split-per-abi release builds and compressed image assets from 42.97 MB down to 7.38 MB (82.8% reduction) for much faster downloads and smaller storage footprint.',
          textId: 'Optimasi Ukuran APK — Mengaktifkan build --split-per-abi pada rilis dan mengompresi aset gambar dari 42,97 MB menjadi 7,38 MB (hemat 82,8%) agar unduhan lebih cepat dan hemat ruang penyimpanan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.1.0',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Vice City Sunset Asset Suite — Integrated Wendy financial companion with 10 interactive expression states, 12 chibi profile avatar stickers, 3D financial props, and custom milestone poses.',
          textId: 'Suite Aset Vice City Sunset — Integrasi maskot pendamping finansial Wendy dengan 10 ekspresi interaktif, 12 stiker avatar chibi profil, properti 3D, dan pose milestone alur kerja.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'New Multiplatform Launcher Suite — High-fidelity 3D Wendy launcher icons across Android, iOS, Web, and Windows with glowing sunset neon wordmark.',
          textId: 'Ikon Peluncur Multiplatform Baru — Ikon aplikasi 3D Wendy berkualitas tinggi untuk Android, iOS, Web, dan Windows dengan wordmark neon sunset menyala.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified Typography System — Upgraded app and landing page typography to Outfit (figures), Inter (body), and JetBrains Mono (telemetry).',
          textId: 'Sistem Tipografi Terpadu — Memperbarui tipografi aplikasi dan landing page ke Outfit (angka), Inter (teks), dan JetBrains Mono (telemetri).',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Accessibility & Contrast Polishing — Calibrated WCAG AA contrast, 48x48dp touch targets, screen reader Semantics, and reduced motion adaptations.',
          textId: 'Polesan Aksesibilitas & Kontras — Penyesuaian kontras WCAG AA, target sentuh 48x48dp, Semantics pembaca layar, dan adaptasi reduced motion.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.20',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Favicon Update — Replaced the web landing page favicons (docs/favicon.ico, docs/favicon.png, docs/apple-touch-icon.png, docs/images/icon.png) with assets/new_asset/props/prop_11.png.',
          textId: 'Pembaruan Favicon Landing Page — Mengganti favicon dan ikon bookmark situs web (docs/favicon.ico, docs/favicon.png, docs/apple-touch-icon.png, docs/images/icon.png) menggunakan assets/new_asset/props/prop_11.png.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.19',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Key Art Tonal Blending — Added an inset edge vignette, calibrated banner saturation and brightness, and softened the frame with a sunset halo to match the dark OLED landing page.',
          textId: 'Penyelarasan Nada Warna Key Art — Menambahkan vignette tepi halus, kalibrasi saturasi dan kecerahan banner, serta halo senja lembut agar menyatu dengan latar OLED gelap.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.18',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Key Art Showcase Refinement — Balanced headline wrapping, equalized vertical section padding, removed the bottom caption bar, and made the non-interactive banner frame static.',
          textId: 'Penyempurnaan Seksi Key Art — Menyeimbangkan baris judul, menyamakan padding vertikal seksi, menghapus bar caption di bawah banner, dan menonaktifkan efek hover pada frame statis.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.17',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'UI/UX & Accessibility Polish — Fixed WCAG AA contrast on primary buttons, segmented controls, and inactive nav items, expanded header touch targets to 48dp, disambiguated transaction filter icons, and added Semantics/Reduce Motion support.',
          textId: 'Perbaikan UI/UX & Aksesibilitas — Memperbaiki kontras WCAG AA pada tombol utama, kontrol segmen, dan tab non-aktif, memperbesar area sentuh header ke 48dp, membedakan ikon filter tanggal transaksi, serta menambahkan dukungan Semantics & Reduce Motion.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'App Icon & Logo Refresh — Updated the multiplatform app launcher icon and in-app Vice City Sunset wallet logo.',
          textId: 'Pembaruan Ikon & Logo Aplikasi — Memperbarui ikon launcher multiplatform dan logo dompet Vice City Sunset di dalam aplikasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.16',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified Typography Upgrade — Switched both the Flutter app and landing page to Outfit (headings & currency figures), Inter (UI body), and JetBrains Mono (technical telemetry).',
          textId: 'Pembaruan Tipografi Terpadu — Mengganti font aplikasi Flutter dan landing page ke Outfit (judul & nominal uang), Inter (teks UI), dan JetBrains Mono (telemetri teknis).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.15',
      dateEn: 'November 25, 2026',
      dateId: '25 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Vice City Sunset Horizon Atmosphere — Enriched the landing page background with warm Sunset Magenta, Sunset Orange, and Golden Amber horizon glows, dual-tone architectural gridlines, and sunset-rimmed section bands.',
          textId: 'Atmosfer Horizon Vice City Sunset — Memperkaya latar belakang landing page dengan pendar horizon Sunset Magenta, Sunset Orange, dan Golden Amber, grid arsitektural dua warna, serta pita seksi bernuansa senja.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.14',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Atmospheric Background & Section Bands — Added a subtle architectural grid, Sunset/Cyan horizon lighting, and full-bleed alternating section bands to eliminate flat dark canvas monotony.',
          textId: 'Latar Belakang Atmosferik & Pita Seksi Landing Page — Menambahkan grid arsitektural halus, pencahayaan horizon Sunset/Cyan, dan pita seksi bergantian full-bleed untuk kedalaman visual yang lebih tajam.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.13',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Interactive Phone Mockup Redesign — Rebuilt the landing page dual phone mockups with an upright zero-tilt layout, SVG-only status and dock icons, denser real-app cards, and GPU-accelerated mode-switch transitions.',
          textId: 'Perombakan Desain Mockup HP Landing Page — Membangun ulang mockup dual HP dengan tata letak tegak tanpa miring, ikon SVG penuh pada status bar dan dock, kartu aktivitas yang lebih padat, serta transisi pergantian mode berbasis GPU.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.12',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Favicon Suite Upgrade — Upgraded the web landing page favicon and bookmark icons across docs/favicon.ico, docs/favicon.png, docs/apple-touch-icon.png, and docs/images/icon.png with the specialized financial receipt prop.',
          textId: 'Pembaruan Favicon Landing Page — Memperbarui favicon dan ikon bookmark situs web di docs/favicon.ico, docs/favicon.png, docs/apple-touch-icon.png, dan docs/images/icon.png menggunakan prop struk finansial khusus.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.11',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'New 3D Wendy Companion App Icon & Multiplatform Launcher Suite — Replaced launcher and brand icons across Android, iOS, Web, Windows, and documentation with the high-fidelity 3D Wendy companion artwork featuring the tropical sunset skyline, financial growth chart indicator, gold coins, and 3D glowing neon wordmark.',
          textId: 'Ikon Aplikasi Wendy 3D & Suite Launcher Multiplatform Baru — Memperbarui ikon launcher dan merek di Android, iOS, Web, Windows, dan dokumentasi dengan ilustrasi 3D pendamping finansial Wendy berlatar sunset tropis, grafik pertumbuhan finansial, koin emas, dan wordmark neon 3D berpendar.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Web Landing Page Brand Simplification — Streamlined navigation bar and footer on GitHub Pages by removing the redundant emblem icon to cleanly feature the 3D script wordmark.',
          textId: 'Penyederhanaan Brand Landing Page Web — Merapikan bilah navigasi dan footer situs web dengan menghapus emblem di samping wordmark agar logo skrip 3D tampil lebih bersih dan fokus.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Companion Avatar & Guidance Polish — Enlarged Wendy companion avatars to half-body portraits in Daily Financial Pulse and Cloud Sync cards for expressive facial cues, streamlined onboarding mascot guidance, and updated Splash screen typography.',
          textId: 'Penyempurnaan Avatar & Panduan Pendamping — Memperbesar avatar Wendy menjadi potret setengah badan pada kartu Daily Financial Pulse dan Sinkronisasi Cloud agar ekspresi wajah lebih jelas, menyederhanakan alur maskot onboarding, dan memperbarui tipografi Splash screen.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.10',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Comprehensive Asset Suite Integration — Systematically integrated all 59 assets from the Vice City Sunset design suite across expressions, poses, props, stickers, and UI states.',
          textId: 'Integrasi Menyeluruh Seluruh Suite Aset — Mengintegrasikan seluruh 59 aset desain Vice City Sunset ke seluruh fitur aplikasi, mencakup ekspresi, pose, prop finansial, stiker chibi, dan visual UI.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Wendy Chibi Avatar Customizer — Added an interactive 12-sticker avatar selection grid in Profile, allowing users to personalize their profile photo with official Wendy Chibi stickers.',
          textId: 'Kustomisasi Avatar Wendy Chibi — Menambahkan grid pemilihan avatar 12 stiker di halaman Profil untuk mempersonalisasi foto profil dengan stiker resmi Wendy Chibi.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Interactive 10-Expression Financial Wellness Carousel — Upgraded Daily Financial Pulse companion advice sheet with 10 interactive velocity states and localized financial guidance.',
          textId: 'Kausel Saran Finansial Interaktif 10 Ekspresi — Memperbarui sheet saran pendamping Daily Financial Pulse dengan 10 status kecepatan belanja dan panduan finansial dwibahasa.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Enhanced Mascot and Props Throughout App Workflows — Integrated specialized mascot poses and 3D props into onboarding milestones, PDF report dialogs, calculator helper, debt settlement celebrations, keystore security, and empty search states.',
          textId: 'Peningkatan Maskot dan Prop di Seluruh Alur Aplikasi — Menghadirkan pose maskot dan prop 3D khusus pada alur onboarding, dialog ekspor PDF, asisten kalkulator, perayaan pelunasan utang, keamanan keystore, dan tampilan pencarian kosong.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.9',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Official Companion Mascot Renamed to Wendy — Formally updated the financial companion mascot identity to Wendy across the mobile application and landing page.',
          textId: 'Perubahan Nama Maskot Sahabat Resmi Menjadi Wendy — Memperbarui identitas nama maskot sahabat finansial resmi menjadi Wendy di aplikasi mobile dan landing page.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.8',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Horizontal Glossy Script Wordmark — Upgraded website brand logotype to the horizontal glossy neon 3D script wordmark for enhanced legibility and prominent brand presence.',
          textId: 'Wordmark Skrip Glossy Horizontal — Memperbarui logotype brand web ke wordmark skrip 3D glossy neon horizontal agar lebih terbaca jelas, tegas, dan proporsional.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.7',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Tropical Wordmark & Clean Hero — Integrated custom neon wordmark into website navigation & footer, and streamlined hero mascot presentation.',
          textId: 'Wordmark Tropical & Hero Bersih di Landing Page — Mengintegrasikan wordmark neon kustom ke navigasi & footer web, serta merampingkan tampilan hero maskot.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.6',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Dynamic Mascot Companion Reactions — Integrated Olivia mascot expressions into DailyFinancialPulseCard with financial wellness advice sheets and celebration modals on GoalsPage.',
          textId: 'Reaksi Maskot Companion Dinamis — Mengintegrasikan ekspresi maskot Olivia ke dalam DailyFinancialPulseCard dengan lembar saran kesehatan keuangan interaktif dan modal selebrasi di GoalsPage.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Tropical Neon Wordmark & Web Companion — Integrated tropical neon signature into About Sheet and reactive Chibi companion avatars into the landing page interactive mockup.',
          textId: 'Wordmark Tropical Neon & Web Companion — Mengintegrasikan wordmark tropical neon ke lembar Tentang Aplikasi serta avatar chibi interaktif di mockup landing page.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.5',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Custom Neon Wordmark & Typography Suite — Standardized and integrated custom neon logotypes in assets/new_asset/custom_text/ (Glossy Neon and Tropical Neon) and upgraded core assets/images/logo_wordmark.png to the Vice City Sunset tropical brand typography.',
          textId: 'Suite Wordmark & Tipografi Neon Kustom — Menstandarkan dan mengintegrasikan tipografi logo neon kustom pada assets/new_asset/custom_text/ (Glossy Neon dan Tropical Neon) serta memperbarui aset utama assets/images/logo_wordmark.png dengan tipografi brand tropical Vice City Sunset.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.4',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Vice City Sunset Key Art Showcase & Social Previews — Integrated signature key art banner into README.md, Open Graph social share cards, and a responsive frosted-glass showcase section on the landing page grounded in taste-skill, ui-ux-pro-max, and design-motion-principles.',
          textId: 'Showcase Key Art Vice City Sunset & Social Preview — Menambahkan banner key art signature ke README.md, kartu preview media sosial Open Graph, dan seksi showcase kaca frosted responsif pada landing page berlandaskan standar taste-skill, ui-ux-pro-max, dan design-motion-principles.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Olivia Mascot & UI State Illustrations Suite — Standardized and integrated high-fidelity asset suite across empty states (empty wallet, empty budget, no data, summary), onboarding welcome illustration, celebratory savings goal achievement badge, and companion daily financial pulse indicator.',
          textId: 'Suite Ilustrasi Maskot Olivia & State UI — Menstandarkan dan mengintegrasikan rangkaian aset beresolusi terkalibrasi ke dalam empty states (dompet kosong, budget kosong, pencarian kosong, ringkasan), ilustrasi pembuka onboarding, lencana pencapaian target tabungan, dan indikator pendamping kesehatan finansial harian.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Asset Pipeline Optimization & Standardization — Renamed 63 raw asset files to idiomatic snake_case, compressed images saving ~57% storage, and safely isolated master sprite sheets outside the APK bundle.',
          textId: 'Optimasi & Standardisasi Pipeline Aset — Mengubah 63 file aset mentah ke penamaan standar snake_case, mengompresi gambar menghemat ~57% ukuran penyimpanan, dan mengisolasi master sprite sheet di luar bundle APK.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.3',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Hero Olivia Companion Mascot — Integrated high-resolution cutout illustration of financial companion mascot Olivia into the landing page Hero section (docs/) with ambient sunset halo glow and responsive floating physics.',
          textId: 'Maskot Sahabat Finansial Olivia di Hero Section — Menambahkan ilustrasi cutout resolusi tinggi maskot Olivia pada halaman utama landing page (docs/) dengan efek pendaran cahaya halo sunset dan fisika animasi mengambang responsif.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.2',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Landing Page Data Export Badge Collision — Resolved class collision where data export chips mistakenly used .app-version-tag and were overwritten by GitHub Releases API polling, replacing it with .feature-badge-pill and SemVer regression guards.',
          textId: 'Perbaikan Label Format Ekspor Landing Page — Mengatasi bentrok nama class pada badge format ekspor yang sempat tertimpa oleh query API rilis GitHub, menggantinya dengan .feature-badge-pill dan proteksi pembanding SemVer.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.1',
      dateEn: 'November 24, 2026',
      dateId: '24 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Redesign & Modernization — Comprehensive overhaul of docs/ landing page applying UI/UX Pro Max, Taste-Skill (anti-slop, 1-screen viewport rhythm), and Design Motion Principles (fluid Jakub Krehel transitions, tactile button feedback, and full accessibility).',
          textId: 'Redesign & Modernisasi Landing Page — Perombakan komprehensif landing page docs/ menerapkan standar UI/UX Pro Max, Taste-Skill (anti-slop, ritme 1-screen viewport), dan Design Motion Principles (transisi fluid Jakub Krehel, feedback tombol taktil, serta aksesibilitas penuh).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '3.0.0',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Vice City Sunset Major Release — Complete visual transformation centered on Slate Navy, Sunset Rose, Sunset Amber, and Neon Cyan palette, retro-modern Space Grotesk & Inter typography, 160+ custom 3D icons, coastal sunset skyline canopies, and the Neon Sunset Wallet emblem.',
          textId: 'Rilis Mayor Vice City Sunset — Perombakan visual menyeluruh dengan palet Slate Navy, Sunset Rose, Sunset Amber, dan Neon Cyan, tipografi retro-modern Space Grotesk & Inter, 160+ ikon 3D kustom, kanopi sunset pesisir, serta lambang Neon Sunset Wallet.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Security & Keystore Hardening — Hardware Keystore brute-force lockout, full local wipe on Forgot PIN reset with cross-device sync preservation, private lock-screen notifications, CSV formula injection defense, and strict Cloud Firestore Security Rules.',
          textId: 'Penguatan Keamanan & Keystore — Proteksi lockout brute-force di Hardware Keystore, pembersihan data lokal aman saat reset Lupa PIN, sensor notifikasi layar kunci, proteksi injeksi formula CSV, dan aturan Cloud Firestore ketat.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.14',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Vice City Sunset Branding Transition — Replaced remaining Botanical / Glasshouse branding across About Wall o\' Pay, financial recap notification labels, README.md, ARCHITECTURE.md, and project metadata with the Vice City Sunset identity.',
          textId: 'Transisi Branding Vice City Sunset — Mengganti seluruh sisa branding Botanical / Glasshouse pada Tentang Wall o\' Pay, label notifikasi rekap keuangan, README.md, ARCHITECTURE.md, dan metadata proyek menjadi identitas Vice City Sunset.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.13',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Security & Privacy Hardening — Enforced full local data wipe on Forgot PIN reset while preserving cross-device PIN sync until password re-authentication, moved brute-force lockout counters into Android Keystore / iOS Keychain, added CSV formula injection neutralization, redacted lock-screen debt notifications when PIN/Hide Balance is active, and hardened JSON backup, Share Intent, and Firestore Security Rules.',
          textId: 'Penguatan Keamanan & Privasi — Memastikan penghapusan penuh data lokal saat reset Lupa PIN sembari menjaga sinkronisasi PIN otomatis antar-perangkat hingga pemilik login ulang dengan kata sandi, memindahkan penghitung lockout brute-force ke Android Keystore / iOS Keychain, menangkal injeksi rumus CSV, menyensor rincian notifikasi utang di layar kunci saat PIN/Sembunyikan Saldo aktif, serta memperkuat validasi backup JSON, Share Intent, dan Firestore Security Rules.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.12',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Vice City Sunset Theme — Aligned the web landing page colors, typography, hero sunset background, and copywriting with the app\'s Vice City Sunset design system.',
          textId: 'Tema Vice City Sunset Landing Page — Menyelaraskan warna, tipografi, latar belakang hero sunset, dan teks landing page dengan sistem desain Vice City Sunset aplikasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.11',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Daily Financial Pulse Color Semantics — Switched Phase 1 (Safe) and Safe Daily Quota accents from Coral Rose to Warm Emerald green, separating Safe (Green), Caution (Orange), and Limit (Coral Rose).',
          textId: 'Semantik Warna Daily Financial Pulse — Mengubah warna Phase 1 (Aman) dan angka kuota harian aman ke Hijau Zamrud hangat agar jelas berbeda antara Aman (Hijau), Waspada (Oranye), dan Batas Tercapai (Merah Coral).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.10',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Profile Avatar Frame Upgrade — Updated the circular profile photo border across Home, Settings, and Profile with the new Vice City Sunset palm & skyline neon rim frame.',
          textId: 'Pembaruan Bingkai Foto Profil — Memperbarui bingkai lingkaran foto profil di Beranda, Pengaturan, dan Profil dengan desain palem & skyline senja Vice City Sunset.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.9',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Functional Empty State Illustrations — Mapped each of the 6 Vice City Sunset illustrations to its exact context: empty transactions (wallet), empty search (magnifying glass), empty recurring/notifications (muted bell), empty savings/goals (coin jar), and empty insights/recap (analytics chart).',
          textId: 'Pemetaan Ilustrasi Empty State Sesuai Fungsi — Memetakan ke-6 ilustrasi Vice City Sunset ke konteks masing-masing: transaksi kosong (dompet), pencarian kosong (kaca pembesar), jadwal/notifikasi kosong (lonceng), tabungan/target kosong (stoples koin), dan insight/rekap kosong (grafik analitik).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.8',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Transparent App Launcher Icon — Replaced the boxed app icon with the clean transparent Vice City Sunset "W" wallet & palm emblem across Android, iOS, Web, and Windows.',
          textId: 'Ikon Aplikasi Transparan — Mengganti ikon aplikasi berkotak dengan emblem transparan "W" dompet & palem Vice City Sunset yang bersih di Android, iOS, Web, dan Windows.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.7',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Complete Default Icon Leak Elimination — Replaced remaining Material icons across More Features, Settings switches & Guest Mode card, About Wall o\' Pay lore cards, Insights summary/recap/empty states, Category icon picker, and Recurring schedule tiles.',
          textId: 'Pembersihan Total Kebocoran Ikon Default — Mengganti seluruh sisa ikon Material pada halaman Fitur Lainnya, sakelar Pengaturan & kartu Guest Mode, kartu filosofi Tentang Wall o\' Pay, ringkasan/rekap/empty state Insight, pemilih ikon Kategori, dan daftar Jadwal Berulang.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.6',
      dateEn: 'November 21, 2026',
      dateId: '21 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Full 160-Icon Integration & Audit — Mapped dedicated 3D icons to every transaction category and replaced remaining default Material icons across Home (eye balance toggle, recurring alarm), Transactions (PDF/CSV/calendar/receipt), Security (fingerprint & PIN), Debts (split bill group), Budget calculator, and Goals.',
          textId: 'Integrasi & Audit Penuh 160 Ikon — Memetakan ikon 3D khusus ke setiap kategori transaksi serta mengganti sisa ikon default pada Beranda (tombol intip saldo, pengingat berulang), Transaksi (PDF/CSV/kalender/struk), Keamanan (sidik jari & PIN), Utang (grup patungan), Kalkulator Anggaran, dan Target Tabungan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.5',
      dateEn: 'November 20, 2026',
      dateId: '20 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Expanded Custom Icon Integration — Replaced default Material icons across Settings menu tiles and module switches, Home BalanceCard flow badges, Daily Pulse indicators, and Transactions filter bar with 3D Vice City assets.',
          textId: 'Ekspansi Integrasi Ikon Kustom — Mengganti ikon default Material pada tile menu Pengaturan dan sakelar modul, lencana arus kas BalanceCard Beranda, indikator Daily Pulse, dan bilah filter Transaksi dengan aset 3D Vice City.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.4',
      dateEn: 'November 20, 2026',
      dateId: '20 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Sunset Elegance (Arah A) Theme Refinement — Elevated canvas to modern Slate Navy, softened accents to Sunset Coral Rose and Sunset Amber, and switched income semantics to warm emerald for natural, eye-friendly financial readability.',
          textId: 'Penyempurnaan Tema Sunset Elegance (Arah A) — Menaikkan kanvas ke Slate Navy modern, melembutkan aksen ke Sunset Coral Rose dan Sunset Amber, serta memperbarui semantik pemasukan ke hijau zamrud ramah mata.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.3',
      dateEn: 'November 20, 2026',
      dateId: '20 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Comprehensive Custom Icon Integration — Replaced default Material icons across header actions, search bar, filter chips, cashflow cards, and budget pillars with the 25 compressed Vice City sunset icons.',
          textId: 'Integrasi Ikon Kustom Menyeluruh — Mengganti ikon default Material pada aksi header, kolom pencarian, chip filter, kartu arus kas, dan pilar anggaran dengan 25 ikon kompres Vice City sunset.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.2',
      dateEn: 'November 20, 2026',
      dateId: '20 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Complete Residual Leaf Pruning — Fully eliminated legacy botanical leaf vines, Ivy branches, and greenhouse arches across all header canopies and background sheets in favor of sleek neon glows.',
          textId: 'Pembersihan Total Sisa Dedaunan — Menghapus seluruh siluet ranting, juntaian daun botani, dan lengkungan kubah kaca lama pada kanopi header dan lembar latar, digantikan pendaran neon halus.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Prominent Vertical Sunset Background Integration — Activated the vibrant coastal sunset vertical background with balanced dark navy atmospheric scrim across Home, Transactions, Budget, and Insights.',
          textId: 'Implementasi Latar Sunset Vertikal Terpadu — Mengaktifkan latar pemandangan kota pesisir senja vertikal dengan lapisan scrim dark navy seimbang di Beranda, Transaksi, Anggaran, dan Wawasan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.1',
      dateEn: 'November 20, 2026',
      dateId: '20 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Native & Flutter Splash Screen — Replaced legacy botanical background with Midnight Navy (#070D2B) across Android native launch and Flutter startup, eliminating startup color flashes.',
          textId: 'Splash Screen Native & Flutter — Mengganti warna latar botani lama dengan Midnight Navy (#070D2B) pada peluncuran native Android dan Flutter, menghilangkan kilatan warna saat startup.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: '4 Main Pages Header Canopy (Concept A) — Integrated vertical Vice City portrait backdrop into Home, Transactions, Budget, and Insights header canopy while keeping existing layout sheets intact.',
          textId: 'Kanopi Header 4 Halaman Utama (Konsep A) — Mengintegrasikan latar sunset vertikal Vice City pada kanopi header Beranda, Transaksi, Anggaran, dan Wawasan tanpa mengubah struktur tata letak lembar konten.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Settings Profile Card & Transparent Frame — Upgraded user profile card with Vice City coastal sunset skyline and neon edge highlight, accompanied by transparent circular Vice City profile frame.',
          textId: 'Kartu Profil Pengaturan & Bingkai Transparan — Memperbarui kartu profil pengguna dengan panorama pesisir sunset Vice City dan garis tepi neon, dilengkapi bingkai profil melingkar transparan otentik.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Typography & Icon Set Refresh — Adopted Space Grotesk for headings and tabular financial amounts, Inter for body text, and refreshed internal icon system with 25 transparent icons.',
          textId: 'Penyegaran Tipografi & Set Ikon — Menerapkan Space Grotesk untuk judul dan angka keuangan tabular, Inter untuk teks isi, serta memperbarui sistem ikon internal dengan 25 ikon transparan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.17.0',
      dateEn: 'November 20, 2026',
      dateId: '20 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Vice City Sunset Visual Rebranding — Adopted a balanced retro-modern design system featuring Midnight Navy, Deep Navy, Sunset Magenta, Coral Pink, Sunset Orange, Golden Yellow, and Neon Cyan with high-contrast financial readability.',
          textId: 'Pembaruan Visual Vice City Sunset — Mengadopsi sistem desain retro-modern berimbang dengan Midnight Navy, Deep Navy, Sunset Magenta, Coral Pink, Sunset Orange, Golden Yellow, dan Neon Cyan dengan keterbacaan finansial tinggi.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'New Neon Sunset Logo & App Icons — Rebranded application icon, brand marks, and splash combination logo using the iconic Neon Sunset Wallet W Emblem with glowing dual-ring halo.',
          textId: 'Logo & Ikon Aplikasi Neon Sunset Baru — Memperbarui ikon aplikasi, penanda merek, dan logo kombinasi splash dengan Neon Sunset Wallet W Emblem berbingkai pendar ganda.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Miami Sunset Finance Icon Set — Sliced and mapped 30 bespoke tropical neon icons across bottom navigation, category badges, transaction forms, filters, and settings.',
          textId: 'Set Ikon Keuangan Miami Sunset — Memotong dan memetakan 30 ikon neon pesisir di navigasi bawah, lencana kategori, formulir transaksi, filter, dan pengaturan.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Tropical Neon Finance Empty States — Integrated 6 contextual illustrations for empty transactions, budgets, savings/goals, analytics, search, and notifications.',
          textId: 'Ilustrasi Keadaan Kosong Tropical Neon — Mengintegrasikan 6 ilustrasi kontekstual untuk transaksi, anggaran, tabungan/tujuan, analitik, pencarian, dan notifikasi kosong.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Atmospheric Backdrops & Shared Components — Upgraded background sheets, hero cards, canopy painters, auth screens, lock screens, and onboarding flows with coastal skyline and neon arc wave visuals.',
          textId: 'Latar Belakang & Komponen Bersama — Meningkatkan lembar latar belakang, hero card, painter kanopi, layar autentikasi, layar kunci, dan alur onboarding dengan latar skyline pesisir dan gelombang busur neon.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.16.2',
      dateEn: 'November 15, 2026',
      dateId: '15 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Startup, PIN Lock & Lifecycle Stability — Prevented HomeShell from mounting behind LockScreen, synchronized multi-account lock loading, and enforced lock checks on quick actions.',
          textId: 'Stabilitas Startup, Kunci PIN & Siklus Hidup — Mencegah HomeShell ter-mount di balik LockScreen, menyinkronkan pemuatan kunci multi-akun, serta menjaga keamanan kunci pada aksi cepat.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Recurring & Cloud Sync Integrity — Added single-flight & idempotency guards for recurring due checks and epoch-guarded two-way cloud synchronization without race conditions.',
          textId: 'Integritas Transaksi Berulang & Sinkronisasi Cloud — Menambahkan pengaman single-flight dan idempotensi transaksi berulang serta sinkronisasi cloud dua arah bebas race condition.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Profile, Init & Shortcut Reliability — Added safe Base64 profile decoding fallback, removed duplicate splash rendering, fixed update listener cleanup, added OnboardingGate timeout, and hardened App Shortcut cold/warm start queues.',
          textId: 'Keandalan Profil, Inisialisasi & Pintasan Cepat — Menambahkan fallback aman decoding foto profil Base64, menghapus splash ganda, membersihkan listener pembaruan, menambahkan batas waktu OnboardingGate, serta menyempurnakan antrean App Shortcut.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.16.1',
      dateEn: 'November 14, 2026',
      dateId: '14 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Removed Android Home Screen Widgets — Removed all Home Screen AppWidget providers, native snapshot sync, and widget configuration UI to keep app startup lightweight and avoid concurrent background/database contention.',
          textId: 'Penghapusan Widget Layar Utama Android — Menghapus seluruh widget Layar Utama Android, sinkronisasi snapshot native, dan menu pengaturan widget agar proses buka aplikasi lebih ringan dan stabil.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.16.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Widget Glass Opacity & Live Hub Previews — Switch between Deep, Frosted, and Clear glass styles for all 6 Home Screen widgets, preview cards with your live numbers in Settings, and re-enable required modules in one tap.',
          textId: 'Gaya Kaca Widget & Pratinjau Langsung — Pilih tingkat transparansi Deep, Frosted, atau Clear untuk keenam widget layar utama, lihat pratinjau langsung dengan data asli di Pengaturan, dan aktifkan modul terkait dalam sekali ketuk.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Widget Polish & Quick Privacy Toggle — Added Material ripple feedback and larger touch targets across Home Screen widgets, 15s auto-dismiss for One-Tap Favorites Undo banners, Android 8–11 static previews, and direct privacy toggle on Quick Action Bar balance pill.',
          textId: 'Penyempurnaan Widget & Sensor Cepat — Menambahkan efek riak Material dan area sentuh lebih lega, banner Urungkan otomatis tertutup setelah 15 detik di Favorit Sekali Ketuk, pratinjau statis Android 8–11, serta ketuk pil saldo di Bilah Aksi Cepat untuk menyembunyikan nominal.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.15.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Goals & Upcoming Bills Home Screen Widget — Track active savings goal progress with an inline goal switcher and watch upcoming or overdue scheduled bills right from your Android Home Screen (2×2 & 4×2).',
          textId: 'Widget Target & Tagihan Mendatang — Pantau progres target tabungan aktif dengan tombol ganti target langsung serta jadwal tagihan mendatang dan terlambat dari layar beranda Android (2×2 & 4×2).',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'In-App Android Home Widgets Hub — Explore all 6 Enchanted Glasshouse widgets in Settings, see active Home Screen counts, sync snapshots immediately, and pin widgets directly on Android 8.0+.',
          textId: 'Hub Widget Layar Utama di Pengaturan — Jelajahi seluruh 6 widget Enchanted Glasshouse, lihat jumlah yang terpasang, sinkronkan data seketika, dan sematkan widget langsung pada Android 8.0+.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.14.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'One-Tap Favorites Home Screen Widget — Record your saved transaction templates right from your Android Home Screen (4×1 & 4×2) in a single tap with instant Undo support.',
          textId: 'Widget Favorit Sekali Ketuk — Catat template transaksi tersimpan langsung dari layar beranda Android (4×1 & 4×2) dalam sekali ketuk lengkap dengan tombol Urungkan instan.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Budget Guardrail Home Screen Widget — Monitor remaining period budget, warning thresholds (Safe / 85%+ Near / 100%+ Over), and top 3 spending categories (2×2 & 4×2) with rollover and privacy masking.',
          textId: 'Widget Penjaga Anggaran — Pantau sisa anggaran periode aktif, peringatan batas aman (Aman / Hampir 85%+ / Lewat 100%+), dan 3 kategori pengeluaran teratas (2×2 & 4×2) lengkap dengan rollover serta sensor privasi.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Lock-Aware Widget Deep Link Routing — Tapping Home Screen widgets jumps straight to the relevant tab or transaction form while still honoring PIN and biometric LockGate.',
          textId: 'Navigasi Deep Link Widget Aman PIN — Mengetuk widget beranda mengarahkan langsung ke tab terkait atau form transaksi setelah melewati verifikasi PIN & biometrik LockGate.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.13.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Daily Pulse & Balance Home Screen Widget — Monitor your safe daily spending quota, today\'s expense progress, financial health tier (Safe / Caution / Limit), total balance, and toggle balance privacy right from your Android Home Screen (2×2 & 4×2).',
          textId: 'Widget Beranda Daily Pulse & Saldo — Pantau kuota belanja aman harian, progres pengeluaran hari ini, status kesehatan finansial (Aman / Waspada / Batas), total saldo, serta tombol sensor privasi langsung dari Home Screen Android (2×2 & 4×2).',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Quick Action Bar Home Screen Widget — A sleek 2×1 / 4×1 Enchanted Glasshouse action strip with live balance pill and one-tap Income, Expense, and Transfer shortcuts.',
          textId: 'Widget Bilah Aksi Cepat — Bilah ringkas 2×1 / 4×1 bergaya Enchanted Glasshouse lengkap dengan pil saldo dan pintasan satu ketuk untuk Pemasukan, Pengeluaran, dan Transfer.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Shared Snapshot Sync & Midnight Rollover — Seamless Flutter-to-native snapshot sync with WorkManager midnight refresh so daily spending quotas stay accurate even before opening the app.',
          textId: 'Sinkronisasi Snapshot & Pembaruan Tengah Malam — Sinkronisasi snapshot terpadu antara Flutter dan widget native dengan pembaruan otomatis tengah malam via WorkManager.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.12.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Faster Daily Recording & Duplication — Wallet chips now show compact live balances (privacy-aware), incoming shares auto-suggest type/category/merchant note, "Save as template" is directly accessible, and any transaction can be recorded again via long-press or the edit header.',
          textId: 'Pencatatan & Duplikasi Lebih Cepat — Chip dompet kini menampilkan saldo ringkas (mengikuti mode privasi), teks bagikan otomatis mendeteksi tipe/kategori/catatan merchant, tombol "Simpan sebagai template" langsung terlihat, dan transaksi lama bisa dicatat ulang lewat tekan lama atau ikon salin.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'One-Tap Budget Continuity & Smarter Alerts — Copy your previous period total pool and category limits with one tap when starting an empty period, with budget alerts now factoring in category rollover carryover and total budget pools.',
          textId: 'Kontinuitas Anggaran Satu Ketuk & Notifikasi Lebih Cerdas — Salin total anggaran dan batas kategori periode lalu dengan satu ketuk saat memulai periode kosong, plus peringatan anggaran kini memperhitungkan sisa rollover dan total anggaran periode.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Interactive Insight Drill-Down & Export Shortcuts — Tap Smart Insight cards to inspect matching transactions, tap scheduled bill reserves in Daily Financial Pulse to open Recurring Bills, and export PDF/CSV directly from Transactions.',
          textId: 'Drill-Down Insight Interaktif & Pintasan Ekspor — Ketuk kartu Insight Pintar untuk memeriksa daftar transaksi terkait, ketuk cadangan tagihan di Daily Financial Pulse untuk membuka Jadwal Berulang, serta ekspor PDF/CSV langsung dari halaman Transaksi.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Consistent Budget Input Formatting — Total budget and category limit inputs now use live thousands separators.',
          textId: 'Format Input Anggaran Konsisten — Kolom total anggaran dan batas kategori kini memakai pemisah ribuan otomatis saat diketik.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Default Transfer Wallets & PDF Transfer Sign — Default source/destination transfer chips now save immediately without re-tapping, and PDF tables display transfers cleanly with `<->` instead of `-`.',
          textId: 'Dompet Bawaan Transfer & Tanda Transfer PDF — Chip dompet asal/tujuan bawaan pada mode transfer langsung tersimpan tanpa diketuk ulang, dan laporan PDF menampilkan transfer dengan `<->` alih-alih `-`.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.11.1',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Final Release UI & Bilingual Verification — Verified Net Worth & Vitality Score, Goal Savings Pace quick-fill, and Harvest Recap settings rendering cleanly across English and Indonesian.',
          textId: 'Verifikasi UI & Dwibahasa Final — Memastikan tampilan Kekayaan Bersih & Skor Vitalitas, isi cepat Ritme Target, serta pengaturan Rekap Panen berjalan mulus di Bahasa Inggris dan Indonesia.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Documentation & Landing Page Polish — Synchronized technical specs, architecture notes, and release readiness across README, ARCHITECTURE guide, and landing page.',
          textId: 'Penyelarasan Dokumentasi & Halaman Web — Menyelaraskan spesifikasi teknis, panduan arsitektur, dan kesiapan rilis di README, ARCHITECTURE, dan halaman landing.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.11.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Net Worth & Glasshouse Vitality Score — Track unified net worth (liquid wallets + receivables - liabilities) and a 0-100 four-pillar financial health score inside Insights.',
          textId: 'Kekayaan Bersih & Skor Vitalitas Glasshouse — Pantau kekayaan bersih menyeluruh (saldo dompet + piutang - utang) beserta skor kesehatan keuangan 0-100 empat pilar di halaman Insight.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Goal Savings Pace & Quick-Fill — View weekly/monthly target pace, on-track/behind status badges, and a one-tap recommended pace fill button when funding Savings Goals.',
          textId: 'Ritme Tabungan Target & Isi Cepat — Lihat target setoran mingguan/bulanan, lencana status progres, dan tombol isi cepat nominal rekomendasi saat menabung ke Target.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Contextual Harvest Recap Notifications — Enable optional digest alerts in Settings to get notified once when a new weekly or monthly recap is ready to review.',
          textId: 'Notifikasi Rekap Panen Kontekstual — Aktifkan pengingat opsional di Pengaturan untuk menerima pemberitahuan sekali saat rekap mingguan atau bulanan terbaru siap ditinjau.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'CI Release Quality Gate — Added automated static analysis and test verification checks ahead of release APK builds.',
          textId: 'Gerbang Kualitas Rilis CI — Menambahkan verifikasi analisis statis dan uji otomatis sebelum kompilasi APK rilis.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.10.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Weekly & Monthly Financial Recap — Review completed weekly or monthly cashflow, savings rate, top categories, Needs/Wants balance, and goals progress via Glasshouse Harvest Review inside Insights.',
          textId: 'Rekap Keuangan Mingguan & Bulanan — Tinjau arus kas, rasio tabungan, kategori terbesar, rasio Kebutuhan/Keinginan, dan progres target tabungan melalui Tinjauan Panen Glasshouse di halaman Insight.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Interactive Category Drill-Down — Tap any top category row or Expense Composition slice/legend to inspect matching period transactions directly.',
          textId: 'Drill-Down Kategori Interaktif — Ketuk baris kategori teratas maupun irisan/legenda diagram lingkaran untuk langsung melihat rincian transaksi terkait.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Custom Split Bills & Filtered Exports — Split group bills with non-equal custom shares per friend, filter PDF & CSV exports by account and date range, and get local backup reminders in Guest Mode.',
          textId: 'Patungan Nominal Kustom & Ekspor Terfilter — Bagi tagihan dengan nominal berbeda per teman, filter ekspor PDF & CSV berdasarkan rekening dan rentang tanggal, serta pengingat cadangan JSON untuk Mode Tamu.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Active Modules & Incremental Cloud Sync — Customize active modules cleanly in Settings (including a Minimalist preset) alongside faster incremental Firestore sync cursors.',
          textId: 'Modul Aktif & Sinkronisasi Cloud Inkremental — Atur modul yang ingin ditampilkan lewat Pengaturan (termasuk preset Minimalis) beserta sinkronisasi Firestore inkremental yang lebih ringan kuota.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.9.1',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Streamlined Home Dashboard — Removed the 4-button Quick Actions strip on the Home screen to keep your main overview simple, calm, and focused while keeping Transfers, Recurring, Debts, and Goals accessible in their dedicated hubs.',
          textId: 'Beranda Lebih Ringkas — Menghapus bilah 4 Aksi Cepat dari Beranda agar tampilan utama tetap sederhana, tenang, dan fokus sementara Transfer, Jadwal Rutin, Utang, dan Target tetap mudah diakses lewat menunya masing-masing.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.9.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Multi-Filter Transaction Search & Net Flow Strip — Search across wallets, categories, localized category names, and Needs/Wants tags with up to 250 SQL results, one-tap clear search, and net flow summary.',
          textId: 'Pencarian Transaksi Multi-Filter & Ringkasan Arus Bersih — Cari berdasarkan dompet, kategori, nama kategori terjemahan, serta filter Kebutuhan/Keinginan hingga 250 hasil SQL lengkap dengan tombol hapus cepat dan ringkasan arus kas.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Recurring Confirmation Queue & Transfer Schedules — Due recurring rules queue safely for Confirm, Edit, or Skip (with Undo) right from Home or Recurring, plus schedule editing, Transfer support, Record now, and Skip next due.',
          textId: 'Antrean Konfirmasi Tagihan Rutin & Jadwal Transfer — Jadwal rutin yang jatuh tempo masuk antrean untuk Konfirmasi, Edit, atau Lewati (dengan Urungkan) dari Beranda maupun halaman Berulang, dilengkapi edit jadwal, dukungan Transfer, Catat sekarang, dan Lewati jatuh tempo.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Home Quick Actions & Itemized Debt Payment History — Added a 4-shortcut Quick Actions bar on Home (with live pending badge), unified empty state CTAs in Debts and Goals, and itemized Payment History with atomic delete/Undo on Debt details.',
          textId: 'Aksi Cepat Beranda & Riwayat Cicilan Utang — Menambahkan bilah 4 Aksi Cepat di Beranda (dengan lencana antrean), tombol ajakan seragam di Utang dan Target, serta Riwayat Pembayaran terperinci lengkap dengan hapus & Urungkan pada detail Utang.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.8.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Smart Daily Quota Breakdown — Recalibrated Daily Financial Pulse to deduct upcoming recurring bills, avoid false "Limit" warnings when spending from existing account balances, and show an interactive formula breakdown inside the guide sheet.',
          textId: 'Rincian Kuota Harian Cerdas — Menyempurnakan Daily Financial Pulse agar menyisihkan tagihan berulang mendatang, mencegah status "Batas" keliru saat memakai saldo rekening yang tersedia, serta menampilkan rincian rumus perhitungan di lembar panduan.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Debt Editing, Template Removal & Dedicated Categories — Added editing for debt records, a dedicated full-settlement confirmation prompt, one-tap deletion for saved transaction templates, and dedicated system categories for Admin Fees and Savings Deposits/Withdrawals.',
          textId: 'Edit Utang, Hapus Template & Kategori Khusus — Menambahkan edit catatan utang, konfirmasi pelunasan penuh tersendiri, hapus cepat template transaksi tersimpan, serta kategori bawaan khusus untuk Biaya Admin dan Setoran/Penarikan Tabungan.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Core Financial Accuracy & Custom Payday Fixes — Fixed Need/Want tag persistence on transaction save/edit, repaired monthly Insights chart bucketing across custom payday cycles (firstDayOfMonth), unified Account transfers onto TransactionForm, and cleaned up Enchanted Glasshouse color tokens.',
          textId: 'Perbaikan Akurasi Keuangan & Siklus Gajian Kustom — Memperbaiki penyimpanan label Need/Want pada transaksi, memperbaiki pengelompokan grafik Analisis untuk tanggal gajian kustom, menyatukan alur transfer antar akun, dan merapikan token warna Enchanted Glasshouse.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.7.3',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Build Pipeline & AGP Compatibility — Upgraded the Android Gradle Plugin to 9.1.1 so release builds remain compatible with the latest Flutter stable SDK.',
          textId: 'Kompatibilitas Pipeline Build & AGP — Memperbarui versi Android Gradle Plugin ke 9.1.1 agar build rilis tetap kompatibel dengan Flutter stable SDK terbaru.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.7.2',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Quick Finance Widget Enchanted Glasshouse Redesign — Redesigned the Home Screen Widget and floating Quick Transaction dialog to seamlessly match Wall o\' Pay\'s Enchanted Glasshouse visual identity, pairing HeroCard emerald-to-moss glassmorphism, Dew Mint specular rims, subtle conservatory botanical accents, unified Emerald Leaf segmented tabs with vector icons, tabular monetary typography, AppChip-styled preset and selector pills, and dynamic TransactionForm Save CTA gradients across all widget sizes.',
          textId: 'Desain Ulang Enchanted Glasshouse Widget Quick Finance — Memperbarui tampilan Widget Layar Beranda dan dialog Quick Transaction agar konsisten sepenuhnya dengan identitas visual Enchanted Glasshouse Wall o\' Pay: latar kaca Deep Forest menuju Moss Shadow bergaya HeroCard, bingkai refraksi Dew Mint, aksen botani konservatori yang subtil, bilah tab segmented Emerald Leaf terpadu dengan ikon vektor, angka tabular, chip nominal & pemilih bergaya AppChip, serta gradien tombol simpan dinamis mengikuti gaya TransactionForm di berbagai ukuran widget.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.7.1',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Quick Finance Widget Direct Launch & Compatibility Fix — Replaced broadcast activity trampolines with direct PendingIntent.getActivity bindings so tapping Detail or the nominal area opens the floating Quick Transaction dialog reliably across Android 12–16 and MIUI/HyperOS without redirecting to the main app, plus automatic widget rebinding on app update, boot, and locale change.',
          textId: 'Perbaikan Peluncuran Langsung & Kompatibilitas Widget Quick Finance — Mengganti alur broadcast dengan PendingIntent.getActivity langsung agar mengetuk Detail atau area nominal selalu membuka dialog melayang Quick Transaction secara andal di Android 12–16 serta MIUI/HyperOS tanpa dialihkan ke aplikasi utama, sekaligus pembaruan widget otomatis setelah pembaruan aplikasi, boot, dan perubahan bahasa.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.7.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Direct Home Screen Quick Finance Recording & Floating Dialog — Record Income, Expense, and Transfer transactions directly on the Home Screen widget using preset amounts (+10k/+20k/+50k/+100k) and category/wallet chips, or open the translucent floating Quick Transaction dialog for custom nominal & descriptions without launching the main app, with automatic two-way Drift SQLite & cloud synchronization.',
          textId: 'Pencatatan Langsung dari Widget Home Screen & Dialog Melayang — Catat transaksi Pemasukan, Pengeluaran, dan Transfer langsung dari widget layar utama menggunakan chip nominal cepat (+10k/+20k/+50k/+100k) serta pemilih kategori/akun, atau buka dialog melayang transparan untuk nominal kustom & keterangan tanpa membuka aplikasi utama, lengkap dengan sinkronisasi otomatis ke Drift SQLite dan cloud.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.6.0',
      dateEn: 'November 12, 2026',
      dateId: '12 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Quick Finance Android Home Screen Widget (Enchanted Glasshouse) — Integrated an interactive Android Home Screen App Widget allowing instant recording of Income, Expense, or Transfer transactions directly from your home screen. Crafted in signature Enchanted Glasshouse styling with real-time balance sync and privacy sensor masking.',
          textId: 'Widget Home Screen Android Keuangan Cepat (Enchanted Glasshouse) — Menghadirkan App Widget interaktif pada layar utama Android untuk mencatat transaksi Pemasukan, Pengeluaran, atau Transfer secara instan langsung dari beranda ponsel. Dirancang dengan identitas visual Enchanted Glasshouse lengkap dengan sinkronisasi saldo waktu nyata dan sensor privasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.6',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Freeform Transparent Android Home Screen Launcher Icon (Nesty Style) — Removed mipmap-anydpi-v26 adaptive icon wrapper to match the exact transparent icon configuration of the Nesty project. Android launchers (including Xiaomi/POCO Launcher) now render the transparent PNG launcher icon directly on the home screen wallpaper with zero background plates, masks, or container boxes.',
          textId: 'Ikon Launcher Home Screen Android Transparan Bebas (Gaya Nesty) — Menghapus pembungkus adaptive icon mipmap-anydpi-v26 agar sama persis dengan konfigurasi ikon transparan pada proyek Nesty. Launcher Android (termasuk Xiaomi/POCO Launcher) kini menampilkan ikon launcher PNG transparan secara langsung di atas wallpaper layar utama tanpa piringan latar belakang, mask, maupun kotak pembungkus.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Enchanted Glasshouse Typography & Asset Hygiene — Standardized FilledButton to use DM Sans, removed unused Plus Jakarta Sans web font, and purged obsolete legacy hybrid assets.',
          textId: 'Penyelarasan Tipografi & Pembersihan Aset Enchanted Glasshouse — Menyelaraskan FilledButton menggunakan DM Sans, menghapus impor font web Plus Jakarta Sans yang tidak terpakai, dan membersihkan aset usang tema hybrid.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.5',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Transparent Android Launcher Icons & Adaptive Layer Optimization — Replaced the dark green background container box with transparent background (#00000000) for Android adaptive icons. Configured authentic transparent PNG assets (assets/images/logo_foreground.png for adaptive foreground and assets/images/logo.png for legacy mipmaps) with calibrated 10% safe area inset to eliminate clipping on circular, squircle, and rounded rectangular OEM launcher masks while preserving the original Enchanted Glasshouse brand identity.',
          textId: 'Ikon Launcher Android Transparan & Optimasi Layer Adaptif — Mengganti kotak background hijau gelap dengan konfigurasi background transparan (#00000000) untuk adaptive icon Android. Menggunakan aset PNG transparan asli (assets/images/logo_foreground.png untuk adaptive foreground dan assets/images/logo.png untuk mipmap legacy) dengan inset safe area 10% terkalibrasi guna mencegah pemotongan pada berbagai mask launcher OEM (lingkaran, squircle, dan rounded rectangle) serta mempertahankan identitas visual Enchanted Glasshouse asli.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.4',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Enchanted Glasshouse Profile Card for Settings Page — Designed and implemented a bespoke botanical glassmorphism profile card in the Settings screen. Features a horizontal rounded card (22px) with Moss Shadow & Glasshouse Green gradient, circular avatar with botanical glass frame, Outfit SemiBold user name, DM Sans email/handle, a frosted emerald "Personal Account" pill badge, an edit profile button at the top-right, and specular greenhouse architectural sheen lines.',
          textId: 'Kartu Profil Pengguna Enchanted Glasshouse untuk Halaman Pengaturan — Merancang dan mengimplementasikan kartu profil pengguna botanical glassmorphism kustom pada layar Pengaturan. Menghadirkan kartu horizontal bersudut tumpul (22px) dengan gradien Moss Shadow & Glasshouse Green, avatar melingkar berbingkai kaca botani, nama pengguna Outfit SemiBold, email/username DM Sans, badge pill "Personal Account" beraksen mint, tombol edit profil di sudut kanan atas, serta garis arsitektur dan kilau kaca conservatory.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.3',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Enchanted Glasshouse App Launcher Icons & Web Favicons — Regenerated all launcher icons across Android (mipmap & adaptive background #10251F), iOS (AppIcon.appiconset), Windows, and Web. Generated crisp multi-resolution favicons (favicon.ico, favicon.png), apple-touch-icon, and icon.png for the documentation and landing page.',
          textId: 'Ikon Launcher Aplikasi & Favicon Web Enchanted Glasshouse — Memperbarui seluruh ikon launcher aplikasi di Android (mipmap & adaptive icon dengan latar #10251F), iOS (AppIcon.appiconset), Windows, dan Web. Menghasilkan favicon multi-resolusi yang tajam (favicon.ico, favicon.png), apple-touch-icon, dan icon.png untuk dokumentasi dan landing page web.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.2',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Minimalist Clean 3D Botanical Navigation Bar — Streamlined the bottom navigation bar by removing the enclosed glass pill container around active tabs. The bespoke 3D botanical icons now breathe freely on the dark canvas, illuminating with smooth AnimatedOpacity to full brilliance (1.0) and bold dewMint typography when active, while resting gracefully at 0.38 opacity when passive.',
          textId: 'Penyederhanaan Bersih Bilah Navigasi 3D Botani — Merapikan bilah navigasi bawah dengan meniadakan wadah pil kaca di sekitar tab aktif. Ikon 3D botani kustom kini tampil lebih lega dan leluasa tanpa bingkai kotak, menyala penuh (1.0) secara halus dengan AnimatedOpacity dan tipografi tegas dewMint saat aktif, serta bersandar tenang pada transparansi 0.38 saat pasif.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.1',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified 100% 3D Botanical Glasshouse Navigation Bar — Replaced the mixed Material line icons on unselected tabs with consistent 3D botanical glass icons across all states (Home, Transactions, Budget, Insights). Passive tabs now render with an elegant, soft opacity (0.38) and freshSage labels, while the active tab glows with full opacity, an animated translucent dewMint glass pill container, and vibrant mint typography.',
          textId: 'Penyelarasan 100% Ikon 3D Botani pada Bilah Navigasi Bawah — Menghilangkan percampuran antara ikon garis bawaan dan ikon kustom dengan menerapkan ikon 3D botani kustom secara seragam di seluruh tab (Beranda, Transaksi, Anggaran, Analisis) baik dalam status aktif maupun pasif. Tab pasif tampil redup lembut (transparansi 0.38) dengan label freshSage, sementara tab aktif menyala penuh dengan wadah pil kaca dewMint berpendar animasi dan tipografi mint tegas.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.5.0',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Enchanted Glasshouse Visual Identity Splash Screen — Added dedicated mobile splash screen featuring a modern minimalist botanical glassmorphic theme. Displays a custom combination logo with a vaulted conservatory architectural arch enclosing a flourishing financial sprout with radiant dew droplet, high-contrast Outfit SemiBold and DM Sans typography, signature tagline "Grow Your Financial Habits.", and glowing minimalist loading capsule. Powered by EnchantedGlasshouseBackgroundPainter with subtle conservatory ceiling trusses, animated natural sunbeam caustics, edge foliage silhouettes, and ethereal floating dew motes. Added native dark launch splash for Android and iOS to prevent white-screen cold-boot flicker.',
          textId: 'Layar Pembuka (Splash Screen) Identitas Visual Enchanted Glasshouse — Menambahkan layar pembuka aplikasi mobile bertema botanical glassmorphism modern minimalis. Menampilkan simbol kombinasi (combination logo) lengkungan arsitektur rumah kaca modern dengan tunas botani finansial bertumbuh di dalamnya, tipografi kontras tinggi Outfit SemiBold & DM Sans Regular, slogan "Grow Your Financial Habits." (Tumbuhkan Kebiasaan Finansialmu), dan kapsul indikator pemuatan minimalis berpendar. Didukung oleh EnchantedGlasshouseBackgroundPainter dengan struktur atap kaca konservatori, bias sinar matahari alami animasi, siluet dedaunan tepi, dan butiran embun berpendar. Ditambah konfigurasi native splash gelap untuk Android dan iOS demi mencegah kedipan layar putih saat cold boot.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Silky smooth transition from splash sequence to authentication and dashboard gates upon initialization, preserving instant bypass for pending shortcuts.',
          textId: 'Transisi lembut dari layar pembuka menuju gerbang autentikasi dan dashboard utama setelah proses inisialisasi selesai, dengan jalan pintas instan untuk aksi cepat.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.13',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 7 UI Redesign: Profile, Settings, Security, & Onboarding — Modernized Profile Page with dark moss surfaces, specular dewMint accents, and polished WhatsApp-style photo bottom sheet with circular action containers; refined About Wall o\' Pay sheet with botanical glasshouse identity and high-contrast typography; upgraded Settings & More hubs with high-contrast avatars, specular icon badges, and glowing chevrons; enhanced Security & Lock screens with specular biometric containers and high-contrast circular PIN keypad; polished Auth and Onboarding flows with botanical green CTA buttons and high-contrast step indicators.',
          textId: 'Perombakan UI Fase 7: Profil, Pengaturan, Keamanan, & Onboarding — Pembaruan Halaman Profil dengan permukaan moss gelap, aksen dewMint reflektif, dan bottom sheet foto profil gaya WhatsApp dengan kontainer aksi melingkar; penyempurnaan lembar Tentang Wall o\' Pay dengan identitas botanical glasshouse dan tipografi kontras tinggi; peningkatan Pusat Pengaturan & Menu Lainnya dengan avatar kontras tinggi, badge ikon berbingkai reflektif, dan chevron berpendar; penyempurnaan Halaman Keamanan & Layar Kunci dengan wadah biometrik reflektif dan keypad PIN melingkar berkontras tinggi; polesan alur Masuk dan Onboarding dengan tombol aksi utama hijau botani dan indikator langkah berkontras tinggi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.12',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Consistent Account & Wallet Icons — Resolved icon mismatch in "Accounts & Wallets" where Digital Bank displayed default outline icons while others rendered bespoke 3D glass icons. All account kinds (Commercial Bank, Digital Bank, E-Wallet, Cash) and transfer records now render bespoke 3D Enchanted Glasshouse icons seamlessly.',
          textId: 'Penyelarasan Ikon Akun & Rekening — Memperbaiki inkonsistensi ikon di "Akun & Rekening" di mana Bank Digital sempat menampilkan ikon outline bawaan sementara akun lain memakai ikon 3D botani kustom. Seluruh kategori akun (Bank Konvensional, Bank Digital, E-Wallet, Tunai) serta mutasi transfer kini seragam menampilkan ikon 3D Enchanted Glasshouse.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.11',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 6 UI Redesign: Financial Utilities & Supporting Modules — Modernized Accounts Page with glowing mint icons, distinct category count pills, tabular figures, and teal transfer cards; refined Categories Page with specular borders and elevated buttons; upgraded Debts Page with SegmentedButton toggles and high-contrast settled/left badges; polished Goals Page with tabular progress metrics and deposit action buttons; enhanced Recurring Bills Page with glowing schedule badges and tabular income/expense indicators.',
          textId: 'Perombakan UI Fase 6: Modul Finansial Pendukung (Akun, Kategori, Hutang, Target, & Berulang) — Pembaruan Halaman Akun dengan ikon mint berpendar, pill jumlah kategori, angka tabular, dan kartu transfer teal; penyempurnaan Halaman Kategori dengan garis reflektif dan tombol terangkat; modernisasi Halaman Hutang dengan toggle SegmentedButton dan badge status lunas berkontras tinggi; polesan Halaman Target Impian dengan metrik progres tabular dan tombol tambah dana; penyempurnaan Halaman Transaksi Berulang dengan badge jadwal pendar dan indikator pemasukan/pengeluaran tabular.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.10',
      dateEn: 'November 11, 2026',
      dateId: '11 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 5 UI Redesign: Insights Page & Custom Chart Styling — Redesigned Net Balance card with glowing surplus/deficit badges and tabular metrics, modernized period comparison with reduced spending badges, upgraded expense and trend charts with dark glass tooltips and high-contrast colorways, refined Needs vs Wants card with jewel tones, and enhanced top category rows with rank pills.',
          textId: 'Perombakan UI Fase 5: Halaman Analisis & Penyesuaian Grafik — Pembaruan kartu Saldo Bersih dengan badge surplus/defisit berpendar dan angka tabular, kartu perbandingan periode dengan badge penghematan pengeluaran, grafik batang pengeluaran dan tren dengan tooltip dark glass dan kontras tinggi, kartu Kebutuhan vs Keinginan bertema jewel tone, serta baris kategori teratas dengan pill peringkat.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.9',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 4 UI Redesign: Budget Page & 50/30/20 Pillars — Redesigned Total Budget card with tabular currency figures, elevated 50/30/20 preview bar with jewel tones, refreshed Rollover banner with glowing mint accents, upgraded BudgetPillarCard with high-contrast text and specular borders, and restyled CategoryBudgetSheet and TotalBudgetDialog with dark glass aesthetics.',
          textId: 'Perombakan UI Fase 4: Halaman Anggaran & Pilar 50/30/20 — Pembaruan kartu Total Anggaran dengan angka tabular, bilah pratinjau 50/30/20 warna jewel tone, banner Sisa Anggaran Bergulir (Rollover) beraksen mint bercahaya, kartu pilar anggaran berbingkai kaca reflektif, serta lembar bottom sheet dan dialog pengaturan anggaran bernuansa dark glass.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.8',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 3 UI Redesign: Transactions Page & Interactive Cashflow Telemetry — Enhanced search bar with frosted glass surface, upgraded filter chips with tactile icons, elevated account & category dropdown pills with Dew Mint borders, added daily net cashflow badges on date headers, and polished interactive Cashflow Calendar with dual glowing indicators.',
          textId: 'Perombakan UI Fase 3: Halaman Riwayat Transaksi & Telemetri Arus Kas — Pembaruan bilah pencarian berkaca frosted, chip filter dengan ikon taktil, tombol dropdown akun & kategori bergaris tepi Dew Mint, penambahan badge arus kas bersih harian pada header tanggal, serta penyempurnaan Kalender Arus Kas interaktif.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.7',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Scoped Atmospheric Canopy Exclusively to Main Tabs: Reserved the atmospheric header canopy and BotanicalBackgroundSheet for primary tabs (Home, Transactions, Budget, and Insights), introducing clean secondaryAppBar styling and removing decorative sheet overlays for all secondary screens.',
          textId: 'Pemusatan Kanopi & Lembar Botani Khusus Tab Utama: Membatasi kanopi atmosferik dan BotanicalBackgroundSheet hanya untuk 4 tab utama (Beranda, Transaksi, Anggaran, Analisis), serta menerapkan secondaryAppBar yang bersih dan minimalis tanpa distraksi visual pada seluruh halaman sekunder.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.6',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Atmospheric Header Canopy Depth & Separation: Darkened the header backdrop gradient across HomePage and pageAppBar to provide distinct atmospheric depth and clear visual separation from the content sheet.',
          textId: 'Peningkatan Kedalaman & Pemisahan Kanopi Header: Menggelapkan latar belakang header pada Beranda dan pageAppBar untuk memberikan kedalaman atmosferik serta pembeda yang tegas dengan lembaran konten di bawahnya.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.5',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Harmonized Enchanted Glasshouse Header & Atmospheric Background Across All Pages: Brought the sunlit conservatory canopy header and atmospheric multi-stop gradient background with precision botanical foliage to all application pages.',
          textId: 'Penyelarasan Header & Latar Belakang Rumah Kaca di Seluruh Halaman: Menerapkan kanopi berkilau matahari pada header serta latar belakang gradien atmosferik dan dedaunan botani presisi ke seluruh halaman aplikasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.4',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 2 UI Redesign: Add / Edit Transaction Modal & Glass Keypad. Translucent glass calculator sheet with high-contrast figures, specular borders, 3D botanical glasshouse icon integration in AppChip, and elevated transaction bottom sheet.',
          textId: 'Perombakan UI Fase 2: Modal Tambah/Edit Transaksi & Keypad Kaca. Kalkulator kaca transparan dengan kontras tinggi, border specular, integrasi ikon 3D glasshouse pada AppChip, dan bottom sheet transaksi yang disempurnakan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.3',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'High-Precision Botanical Foliage & Conservatory Backdrop: Redesigned botanical painter with 30+ meticulously detailed ovate leaves, midribs, lateral veins, cascading ivy garlands, and authentic photorealistic conservatory foliage backdrop.',
          textId: 'Dedaunan Botani Presisi Tinggi & Latar Konservatori: Menggambar ulang painter botani dengan 30+ helai daun oval berurat presisi, juntaian tanaman merambat, dan latar belakang daun konservatori fotorealistik.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.2',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Atmospheric Glasshouse Background: Replaced solid dark background canvas with an atmospheric multi-stop vertical gradient, soft sunbeam glow, conservatory vaulted glass arches, and calibrated botanical leaf silhouettes.',
          textId: 'Latar Belakang Rumah Kaca Atmosferik: Mengganti warna kanvas solid polos dengan gradasi vertikal multi-stop, pendar cahaya matahari lembut, lengkungan kubah kaca konservatori, dan siluet daun botani berembun.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.1',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Phase 1 UI Redesign Benchmark (Dashboard / Home): Upgraded header with frosted glass action buttons, elevated DailyFinancialPulseCard with translucent emerald glass depth and specular highlights, polished flow tiles and quick accounts bar.',
          textId: 'Fase 1 Redesign UI Benchmark (Dashboard / Home): Menyempurnakan header dengan tombol kaca buram, mengangkat DailyFinancialPulseCard dengan kedalaman kaca zamrud dan highlight spekular, serta memoles tile arus kas dan bar dompet cepat.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.4.0',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Enchanted Glasshouse Visual Identity: Remade the botanical aesthetic into a modern enchanted conservatory with translucent glass surfaces, specular glass highlights, 24 bespoke 3D botanical glass icons, and vaulted glasshouse architectural accents.',
          textId: 'Identitas Visual Enchanted Glasshouse: Me-remake estetika botani menjadi suasana rumah kaca magis modern dengan permukaan kaca transparan, highlight spekular kaca, 24 ikon 3D botanical glass, dan aksen arsitektur kubah konservatori.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Atmospheric Conservatory Lock Screen & Glass Avatar Frame: Implemented serene glasshouse background with ambient lighting on LockScreen and an intricate botanical glass wreath frame for profile photos.',
          textId: 'Layar Kunci Konservatori & Bingkai Kaca Profil: Menghadirkan latar rumah kaca dengan pencahayaan lembut pada Layar Kunci serta bingkai karangan bunga kaca botani untuk foto profil.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Refined Glasshouse Typography & Palette: Integrated Google Fonts Outfit for headings and DM Sans with tabular figures for financial metrics, alongside the new Enchanted Glasshouse palette (Glasshouse Green, Emerald Leaf, Fresh Sage, Dew Mint, Soft Ivory, and Moss Shadow).',
          textId: 'Tipografi & Palet Warna Glasshouse: Mengintegrasikan Google Fonts Outfit untuk judul dan DM Sans bertabular figures untuk angka finansial, didukung palet warna Enchanted Glasshouse (Glasshouse Green, Emerald Leaf, Fresh Sage, Dew Mint, Soft Ivory, dan Moss Shadow).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.3.0',
      dateEn: 'November 10, 2026',
      dateId: '10 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Focused Botanical Forest Identity: Retired Cyberpunk mode and dual theme switching to unify Wall o\' Pay 100% around the calm, signature Botanical Forest design system, typography, and iconography.',
          textId: 'Fokus Penuh Identitas Botanical Forest: Menghentikan mode Cyberpunk dan pengalih tema ganda agar Wall o\' Pay sepenuhnya menyatu pada estetika, tipografi, dan ikonografi khas Botanical Forest.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Lighter App Footprint & Backward Compatibility: Removed unused Cyberpunk visual assets, painters, and dictionaries while keeping legacy JSON backups and cloud preference sync compatible.',
          textId: 'Aplikasi Lebih Ringan & Tetap Kompatibel: Menghapus aset visual, painter, dan kamus teks Cyberpunk yang tidak lagi digunakan dengan tetap menjaga kompatibilitas impor cadangan JSON dan sinkronisasi cloud lama.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.2.0',
      dateEn: 'November 7, 2026',
      dateId: '7 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Android Home Screen Quick Shortcuts & Direct Note Field: Long-press the app icon to immediately record an Expense, Income, or Transfer without unlocking PIN/biometrics, with the Note field now directly accessible on the main form.',
          textId: 'Pintasan Cepat Ikon Beranda & Kolom Catatan Langsung: Tekan-tahan ikon aplikasi untuk langsung mencatat Pengeluaran, Pemasukan, atau Transfer tanpa perlu membuka kunci PIN/biometrik, dilengkapi kolom Catatan langsung di form utama.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Interactive Cashflow Calendar: Toggle the new on-demand calendar heatmap in the Transactions tab to see daily activity dots and filter transactions by date.',
          textId: 'Kalender Arus Kas Interaktif: Buka kalender arus kas di tab Transaksi untuk melihat indikator aktivitas harian dan memfilter transaksi per tanggal.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Split Bill Wallet Integration & Frequent Small Purchases Insight: Choose which wallet pays when splitting bills, and spot recurring micro-expenses ("Latte Factor") in Insights.',
          textId: 'Integrasi Dompet Patungan & Deteksi Pengeluaran Kecil Berulang: Pilih rekening pembayaran saat patungan tagihan, serta pantau akumulasi pengeluaran kecil berulang di tab Insight.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.1.2',
      dateEn: 'November 7, 2026',
      dateId: '7 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Faster Cold Start & Lazy Navigation Tabs: Parallelized startup initialization with 10-year timezone tables and deferred building unvisited navigation tabs until opened.',
          textId: 'Buka Aplikasi Lebih Cepat & Lazy Tab: Memparalelkan inisialisasi awal dengan tabel zona waktu 10-tahunan serta menunda pembuatan tab navigasi yang belum dibuka.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'SQL-Aggregated Wallet Balances & GPU Batching: Computed wallet net flows directly in SQLite without loading all historical transactions into RAM, and batched Cyberpunk grid/scanline paths for smoother GPU frame rendering.',
          textId: 'Agregasi Saldo SQL & Optimasi GPU: Menghitung arus kas dompet langsung di SQLite tanpa memuat seluruh riwayat transaksi ke RAM, serta menggabungkan garis grid Cyberpunk ke satu Path agar render GPU lebih ringan.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Smaller APK & Asset Footprint: Losslessly compressed bundled PNG brand assets and removed unused high-resolution image assets from the runtime bundle.',
          textId: 'Ukuran APK & Aset Lebih Ringan: Mengompresi aset gambar PNG secara lossless serta menghapus aset gambar beresolusi besar yang tidak terpakai dari bundel aplikasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.1.1',
      dateEn: 'November 7, 2026',
      dateId: '7 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Restored Authentic v1.11 Botanical Brand Icon: Replaced all launcher and brand assets with the exact signature Botanical Forest artwork from v1.11, removing the 16% foreground inset in Android adaptive icon XML that caused home screen icons to shrink.',
          textId: 'Kembalikan Ikon Botani Otentik v1.11: Mengembalikan seluruh aset ikon dan brand persis seperti versi 1.11, serta menghapus inset foreground 16% pada XML adaptive icon Android yang sebelumnya menyebabkan ikon mengecil di layar beranda.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.1.0',
      dateEn: 'November 7, 2026',
      dateId: '7 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'WhatsApp-Style Profile Photo Studio: Interactive circular photo cropper with zoom/pan/rotate, full-screen interactive viewer, and direct camera/gallery bottom modal sheet.',
          textId: 'Studio Foto Profil ala WhatsApp: Pemotong foto lingkaran interaktif dengan zoom/geser/putar, penampil layar penuh interaktif, dan modal sheet kamera/galeri langsung.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Cyberpunk HUD Telemetry & Monospace Typography: Integrated Share Tech Mono font across all financial metrics, authentic chamfered beveled geometry, CRT scanlines, and animated money counter.',
          textId: 'Telemetri HUD & Tipografi Monospasi Cyberpunk: Mengintegrasikan font Share Tech Mono pada angka finansial, geometri chamfered bersudut, scanlines CRT, dan animasi counter saldo.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Discreet Theme Switcher in "About Wall o\' Pay": Shifted theme switcher into About sheet with contextual warning dialog, keeping Settings uncluttered.',
          textId: 'Pengalih Tema Minimalis di "Tentang Wall o\' Pay": Memindahkan saklar tema ke lembar Tentang disertai dialog konfirmasi bertema, merapikan halaman Pengaturan.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Full-Bleed Adaptive Launcher Icon: Scaled Android adaptive icon foreground layer to ~93% viewport with solid pine background, eliminating margins and letterboxing on modern launchers.',
          textId: 'Ikon Peluncur Full-Bleed Adaptif: Menyesuaikan layer foreground ikon adaptif ke ~93% viewport dengan latar hijau hutan, menghilangkan margin kosong pada launcher modern.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Exhaustive Bilingual Localization & Zero Color Leaks: Standardized Indonesian and English terminology across all navigation, filters, and dialogs with zero color leaks in Cyberpunk.',
          textId: 'Standarisasi Lokalisasi Dwibahasa & Bebas Kebocoran Warna: Menyelaraskan istilah Bahasa Indonesia dan Inggris di seluruh navigasi, filter, dan dialog tanpa kebocoran warna di Cyberpunk.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '2.0.0',
      dateEn: 'November 6, 2026',
      dateId: '6 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'A New Era of Wall o\' Pay: Introduced Cyberpunk Neo-Tokyo theme alongside Botanical Garden with OLED midnight canvas, neon telemetry glowing accents, and hybrid brand identity.',
          textId: 'Era Baru Wall o\' Pay: Menghadirkan tema Cyberpunk Neo-Tokyo mendampingi Botanical Garden dengan kanvas OLED gelap pekat, aksen telemetri neon menyala, dan identitas brand hibrida.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added universal Biometric Unlock (Fingerprint & Face Unlock) alongside the 6-digit PIN and migrated PIN secrets to hardware-backed Android Keystore / iOS Keychain.',
          textId: 'Menambahkan Buka Kunci Biometrik universal (Sidik Jari & Pengenalan Wajah) mendampingi PIN 6 digit serta memindahkan enkripsi PIN ke Android Keystore / iOS Keychain.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Hardened app security with 2,048-iteration HMAC-SHA256 PIN hashing, persistent exponential brute-force lockout, automatic cleanup of export & receipt files on logout, and strict Firestore rules.',
          textId: 'Memperkuat keamanan dengan hashing PIN 2.048 iterasi HMAC-SHA256, penalti brute-force persisten, pembersihan otomatis file ekspor & struk saat logout, serta aturan Firestore ketat.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Major 60/120 FPS UI performance upgrade: GPU RepaintBoundary caching on all custom painters, removed full-screen ShaderMask saveLayer on Home, and lazy SliverList rendering on Transactions.',
          textId: 'Peningkatan performa UI 60/120 FPS (anti nge-frame): caching GPU RepaintBoundary pada seluruh dekorasi latar, penghapusan ShaderMask berat di Beranda, serta rendering SliverList hemat memori di Riwayat Transaksi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.38',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added comprehensive ARCHITECTURE.md developer guide and Bahasa Indonesia docstrings across the entire codebase.',
          textId: 'Menambahkan panduan arsitektur lengkap (ARCHITECTURE.md) dan penjelasan dokumentasi kode di seluruh modul aplikasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.37',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Polished Settings page with colorful rounded icon badges and aligned dividers across all sections.',
          textId: 'Mempercantik halaman Pengaturan dengan lencana ikon berwarna dan garis pemisah rapi di seluruh bagian.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.36',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Restructured More Features page into 3 functional category cards with colorful icon badges.',
          textId: 'Menata ulang halaman Fitur Lainnya menjadi 3 kartu kategori fungsional dengan lencana ikon berwarna.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified botanical ambient background across More, Accounts, Settings, Debts, and Goals pages.',
          textId: 'Menyeragamkan background botani ke halaman Fitur Lainnya, Akun, Pengaturan, Utang, dan Impian.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.35',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Increased bottom scroll padding to 96px across all pages so FAB never obstructs content.',
          textId: 'Menaikkan padding bawah daftar menjadi 96px agar tombol + tidak menutupi kartu atau konten.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Applied botanical background glow and subtle leaf contours to Transactions, Budget, and Insights.',
          textId: 'Menerapkan pendaran background botani dan siluet daun halus ke halaman Transaksi, Anggaran, dan Wawasan.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Enhanced over-budget indicator with explicit excess amount and high-contrast color.',
          textId: 'Memperjelas indikator anggaran terlampaui dengan nominal kelebihan yang eksplisit dan warna kontras.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Polished exit application confirmation dialog theme contrast.',
          textId:
              'Menyempurnakan kontras tema dialog konfirmasi keluar aplikasi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.34',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added subtle botanical foliage canopy to headers across all pages and home.',
          textId: 'Menambahkan siluet kanopi daun botani di header seluruh halaman dan beranda.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Refined Total Balance card with subtle emerald aurora glow and topographic contour rings.',
          textId: 'Menyempurnakan kartu Total Saldo dengan pendaran aurora emerald dan garis kontur topografi halus.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Enhanced main background with ambient emerald glow and delicate leaf contours.',
          textId: 'Mempercantik background utama dengan pendaran emerald lembut dan siluet daun tipis.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.33',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Balance Card Accounts Shortcut & Quick Preview Bar: Tappable Total Balance header with chevron indicator and an interactive compact bar showing active account avatars and summary beneath the cashflow card.',
          textId: 'Shortcut & Bar Ringkas Akun di Kartu Saldo: Judul Total Saldo interaktif dengan ikon panah serta bar ringkas berisi avatar akun aktif dan ringkasan yang langsung membuka halaman Akun & Rekening.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.32',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Landing Page Modernization & Feature Parity: Overhauled docs landing page with an 8-card feature matrix, dynamic showcase previews for all tabs, 3-block Rupiah mobile mockup, and rate-limit guard.',
          textId: 'Modernisasi Landing Page & Sinkronisasi Fitur: Memperbarui landing page docs dengan matriks 8 kartu fitur riil, preview showcase dinamis per tab, mockup HP Rupiah 3-blok, dan proteksi versi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.31',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Undo Delete via Floating SnackBar: Promptly undo accidental deletion of transactions, transfer entries, debt records, or savings goals right from an interactive SnackBar without losing data.',
          textId: 'Urungkan Hapus via SnackBar: Kembalikan transaksi, transfer, catatan utang, atau target tabungan yang terhapus secara instan lewat tombol "Urungkan" tanpa kehilangan data.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Settings & Payday in JSON Backup: JSON export files now back up app preferences (payday cycle, rollover, reminders) and 50/30/20 budget pools, keeping Guest mode migrations completely intact.',
          textId: 'Pengaturan & Gajian di Backup JSON: Ekspor file JSON kini menyertakan preferensi (tanggal gajian, rollover, pengingat) dan aturan anggaran 50/30/20, aman untuk migrasi pengguna Mode Tamu.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.30',
      dateEn: 'November 5, 2026',
      dateId: '5 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Side-by-Side Debug & Release Builds: Debug builds now use a separate package ID (.debug) and "Wall o\' Pay (Debug)" label so both Debug and Release apps can coexist on the same phone.',
          textId: 'Instalasi Berdampingan Debug & Release: Build debug kini memakai ID paket terpisah (.debug) dan label "Wall o\' Pay (Debug)" sehingga aplikasi Debug dan Release bisa terpasang bersamaan di satu HP.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.29',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Offline Guest Mode: Continue without an account to track finances 100% offline on your device, complete with local profile & PIN lock support.',
          textId: 'Mode Tamu Offline: Lanjut tanpa akun untuk mencatat keuangan 100% offline di perangkatmu, lengkap dengan profil lokal & kunci PIN.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Seamless Account Linking: Upgrade from Guest Mode to a cloud account anytime with automatic local data migration or cloud-only restore choice.',
          textId: 'Penautan Akun Mulus: Beralih dari Mode Tamu ke akun cloud kapan saja dengan migrasi data lokal otomatis atau opsi pemulihan cloud saja.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.28',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added optional Admin Fee support to Expense transactions with custom nominal entry and quick presets (Free, Rp 1.000, Rp 2.500, Rp 5.000).',
          textId: 'Menambahkan dukungan Biaya Admin opsional pada transaksi Pengeluaran dengan input nominal kustom dan tombol cepat (Gratis, Rp 1.000, Rp 2.500, Rp 5.000).',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Applied tabular figures typography for aligned numerical values, enhanced contrast for income/expense semantic colors, and styled primary action buttons in luminous Sage.',
          textId: 'Menerapkan tipografi tabular figures untuk perataan angka monospaced, meningkatkan kontras warna pemasukan/pengeluaran, dan menyematkan warna Sage kontras tinggi pada tombol aksi utama.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.27',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Consolidated home screen into 3 essential blocks: 1) Total Balance & Cashflow, 2) Unified Financial Health & Period Budget Pulse, 3) Recent Transactions. Removed duplicate accounts card from home.',
          textId: 'Memadatkan halaman utama menjadi 3 blok inti: 1) Saldo & Arus Kas, 2) Kondisi Kesehatan Finansial & Anggaran Terpadu, 3) Transaksi Terakhir. Menghapus kartu akun redundan dari halaman utama.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.26',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Streamlined transaction form with progressive disclosure: core flow (Amount, Category, Account, Save) takes < 5 seconds with zero scrolling; optional details (Date, Notes, Needs/Wants, Receipts) neatly tucked under "More details".',
          textId: 'Menyederhanakan form transaksi dengan progressive disclosure: alur inti (Nominal, Kategori, Dompet, Simpan) selesai dalam < 5 detik tanpa perlu scrolling; detail opsional (Tanggal, Catatan, Kebutuhan/Keinginan, Struk) rapi terlipat di balik "Detail lainnya".',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.25',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added customizable Transfer Admin Fee input with quick presets (Free, Rp 1.000, Rp 2.500, Rp 6.500) and automatic expense deduction from the source wallet.',
          textId: 'Menambahkan kolom input biaya admin transfer yang dapat dikustomisasi bebas lengkap dengan tombol cepat (Gratis, Rp 1.000, Rp 2.500, Rp 6.500) dan pencatatan pengeluaran otomatis dari rekening asal.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added automated local due date reminders for debts and receivables (due today or tomorrow H-1) with daily deduplication to keep obligations on track.',
          textId: 'Menambahkan notifikasi lokal pengingat jatuh tempo utang-piutang (jatuh tempo hari ini atau besok H-1) dengan pencegahan duplikasi harian.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.24',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Integrated in-app mini calculator into the transaction form amount field, supporting multi-item receipt additions and bill splitting.',
          textId: 'Menghadirkan kalkulator mini terintegrasi pada kolom nominal transaksi untuk memudahkan penjumlahan nota belanjaan dan patungan.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added dedicated "000" triple-zero keypad button and quick amount chips (+000, +10k, +50k, +100k) for lightning-fast Rupiah entry.',
          textId: 'Menambahkan tombol angka "000" (tiga nol instan) pada keypad kalkulator dan chip cepat (+000, +10rb, +50rb, +100rb) di bawah input nominal.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.23',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added dedicated interactive Account and Category filter pills to the Transactions page with real-time summary updates and one-tap reset.',
          textId: 'Menambahkan filter interaktif Rekening dan Kategori di halaman Transaksi lengkap dengan pembaruan total ringkasan dan reset 1-ketuk.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Integrated wallet selection for Savings Goals deposits and withdrawals, automatically synchronizing bank balances with financial targets.',
          textId: 'Mengintegrasikan pilihan rekening pada setoran dan penarikan Impian/Tabungan, menyinkronkan saldo rekening dengan target keuangan secara otomatis.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Added wallet account selector when recording debt and split bill repayments, keeping balances consistent.',
          textId: 'Menambahkan pilihan dompet/rekening saat mencatat pelunasan utang dan patungan agar saldo akun selalu akurat.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.22',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Optimized Firestore background auto-sync by removing redundant 60-second polling and full collection fetches, significantly saving quota and battery.',
          textId: 'Mengoptimalkan sinkronisasi cloud dengan menghapus polling 60 detik dan fetch koleksi penuh berulang, sangat menghemat kuota Firestore dan baterai.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified application lifecycle handling into HomeShell, removing duplicate sync triggers from the Home screen.',
          textId: 'Menyatukan manajemen siklus hidup aplikasi ke HomeShell, menghilangkan pemicu sinkronisasi ganda dari layar Beranda.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Updated repository links and theme documentation in README for full consistency.',
          textId: 'Memperbarui tautan repositori resmi dan dokumentasi tema pada README.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.21',
      dateEn: 'November 4, 2026',
      dateId: '4 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Integrated direct Budget navigation into More Features alongside other tools for instant 1-tap access.',
          textId: 'Menambahkan menu Anggaran langsung ke halaman Fitur Lainnya untuk akses instan 1-ketuk.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Removed confusing Active Modules toggles from Settings and More screen; all core modules are always accessible.',
          textId: 'Menghapus toggle Modul Aktif dari Pengaturan dan Fitur Lainnya; semua modul utama kini selalu aktif dan dapat diakses.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Streamlined onboarding by removing module selection step for a faster and friction-free setup.',
          textId: 'Membuat alur onboarding lebih ringkas dengan meniadakan langkah pilih modul.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.20',
      dateEn: 'November 3, 2026',
      dateId: '3 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Removed Quick Action button row from Home screen to deliver an uncluttered, minimalist dashboard.',
          textId: 'Menghapus deretan tombol Quick Action dari layar Beranda untuk tampilan yang lebih bersih dan minimalis.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Replaced manual header sync button with one-tap More Features hub icon, keeping sync feedback subtle.',
          textId: 'Mengganti tombol sinkronisasi manual di header dengan ikon Fitur Lainnya yang instan dan elegan.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added interactive Active Modules summary banner and direct customization button on the More screen.',
          textId: 'Menambahkan banner ringkasan Modul Aktif interaktif dan tombol kustomisasi langsung di halaman Lainnya.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.19',
      dateEn: 'November 3, 2026',
      dateId: '3 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Modular feature selection step in onboarding allowing new users to customize enabled modules.',
          textId: 'Langkah pemilihan modul pada onboarding awal yang memungkinkan pengguna menyesuaikan fitur yang aktif.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Dynamic Home quick actions and budget dashboard that automatically adapt to active modules.',
          textId: 'Aksi cepat Beranda dan kartu anggaran dinamis yang otomatis menyesuaikan dengan modul yang aktif.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Active Modules & Features sheet accessible from Settings and More menus.',
          textId: 'Lembar kelola Modul & Fitur Aktif yang dapat diakses kapan saja dari menu Pengaturan dan Lainnya.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.18',
      dateEn: 'November 3, 2026',
      dateId: '3 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Daily Financial Pulse card with human-centered Safe, Caution, and Limit status indicators on Home screen.',
          textId: 'Kartu Status Finansial Harian dengan indikator visual humanis Aman, Waspada, dan Batas pada layar Beranda.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Real-time daily quota tracker comparing today\'s spending velocity against remaining days and budget caps.',
          textId: 'Pelacak kuota harian waktu nyata yang membandingkan laju belanja hari ini terhadap sisa hari dan batas anggaran.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.17',
      dateEn: 'November 3, 2026',
      dateId: '3 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Modern Gaussian blur effect for hidden balances across Home overview and Wallets & Accounts.',
          textId: 'Efek Gaussian blur modern saat menyembunyikan saldo di kartu Beranda dan Kantong & Rekening.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Cleaned up Home balance card header by removing redundant "All Accounts" badge to avoid text collisions.',
          textId: 'Menghapus badge "Semua Rekening" yang redundan di kartu saldo utama agar tampilan lebih bersih dan tidak bertabrakan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.16',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Resolved looping update prompts by dynamically detecting the installed version via native Android PackageManager.',
          textId: 'Mengatasi pop-up pembaruan berulang dengan mendeteksi versi aplikasi terpasang secara dinamis via PackageManager native Android.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.15',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Direct database SQL transaction search, App Switcher Privacy Shield (FLAG_SECURE), and automatic rollover budget.',
          textId: 'Pencarian transaksi langsung SQL database, Pelindung Privasi App Switcher (FLAG_SECURE), dan rollover sisa anggaran otomatis.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Database indexing optimization and modularized Budget & Settings architecture.',
          textId: 'Optimasi indeks database dan modularisasi arsitektur Anggaran & Pengaturan.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Decommissioned sensitive background notification tracking services and cleaned pending transactions schema.',
          textId: 'Menonaktifkan layanan pelacak notifikasi latar belakang dan membersihkan skema transaksi tertunda.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.14',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Restored smooth native scrolling across all screens by removing dynamic gesture-interrupting listeners.',
          textId: 'Memulihkan responsivitas scroll di seluruh halaman dengan mengembalikan penanganan gestur gulir native.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.13',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified smooth fade scroll transition across all screens in the app for a cohesive, premium experience.',
          textId: 'Menyeragamkan efek transisi scroll pudar halus di seluruh halaman aplikasi agar pengalaman visual konsisten dan mulus.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.12',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed dark theme contrast in About sheet (version badge, quote, headers, and lore icons now brightly legible).',
          textId: 'Memperbaiki kontras tema gelap pada lembar Tentang (badge versi, kutipan, judul, dan ikon kini terlihat jelas).',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Added smooth fade scroll transition at top of Home sheet to prevent abrupt clipping of cards and account chips.',
          textId: 'Menambahkan transisi scroll halus di bagian atas lembar Beranda untuk mencegah elemen terpotong kasar saat digulir.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.11',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed time-based greeting to properly show "Good evening" during midnight and wee hours (00:00 - 04:59) instead of "Good morning".',
          textId: 'Memperbaiki sapaan waktu agar menampilkan "Selamat malam" pada tengah malam dan dini hari (00:00 - 04:59), bukan "Selamat pagi".',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.10',
      dateEn: 'November 2, 2026',
      dateId: '2 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Streamlined Home quick actions with essential workflows (Transfer, Goals, Debts, More) and unified compact period switcher.',
          textId: 'Mengefisienkan aksi cepat Beranda dengan fitur esensial (Transfer, Impian, Utang, Lainnya) dan merampingkan navigasi periode.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Cleaned up duplicate menus between More page (Financial Tools) and Settings page (System Preferences).',
          textId: 'Menata ulang menu tumpang tindih antara halaman Lainnya (Alat Finansial) dan halaman Pengaturan (Preferensi Sistem).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.9',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn:
              'Cleaned up obsolete repository setup files and orphaned assets.',
          textId:
              'Membersihkan file panduan lama dan aset usang dari repositori.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.8',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Refined Botanical Forest theme contrast with richer night pine canvas (#121D17) and floating emerald cards (#1E3026).',
          textId: 'Menyempurnakan kontras tema Botanical Forest dengan latar hijau pinus yang lebih hidup (#121D17) dan kartu mengapung yang jelas (#1E3026).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.7',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added official Brand Lore & Philosophy section in About Wall o\' Pay sheet and web landing page.',
          textId: 'Menambahkan kisah dan filosofi brand resmi pada menu Tentang Wall o\' Pay dan web landing page.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.6',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Adopted new signature botanical forest brand icon across launcher, in-app branding, and web landing page.',
          textId: 'Menerapkan ikon visual baru bertema botanical forest pada ikon launcher, identitas dalam aplikasi, dan web landing page.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.5',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Hardened account deletion flow by cancelling scheduled notifications and purging all local device flags.',
          textId: 'Menyempurnakan alur hapus akun dengan membatalkan pengingat harian dan membersihkan seluruh penanda lokal.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.4',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Synced all user settings (reminders, rollover, alerts, privacy, onboarding) to Cloud Firestore for seamless multi-device continuity.',
          textId: 'Menyinkronkan seluruh pengaturan akun (pengingat harian, rollover, sensor privasi, onboarding) ke cloud agar tidak perlu setting ulang saat ganti perangkat.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Clarified settings layout between automated real-time Cloud Sync and Manual Backup & Export.',
          textId: 'Menata ulang menu Pengaturan untuk memperjelas perbedaan Sinkronisasi Cloud Otomatis dan Cadangan Manual/Ekspor.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.3',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Restored pure native Android layout without desktop wrapper layers.',
          textId: 'Mengembalikan tata letak murni native Android tanpa wrapper desktop tambahan.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Completed comprehensive bilingual localization across recurring schedules, accounts, and review sheets.',
          textId: 'Melengkapi lokalisasi dwibahasa menyeluruh pada jadwal rutin, akun, dan lembar tinjauan transaksi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.2',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed Onboarding Skip & Finish button transition on desktop and offline mode.',
          textId: 'Memperbaiki tombol Lewati & Selesai pada Onboarding yang macet di desktop dan mode offline.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Persisted offline mode without account so desktop launches do not repeatedly show the Firebase screen.',
          textId: 'Menyimpan preferensi mode offline tanpa akun agar desktop tidak berulang kali memunculkan layar Firebase.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added centered responsive container for desktop and widescreen monitors.',
          textId: 'Menambahkan tata letak responsif terpusat untuk PC/laptop layar lebar.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.1',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added privacy balance visibility toggle (eye icon) on the Accounts page HeroCard.',
          textId: 'Menambahkan tombol sensor privasi saldo (ikon mata) langsung pada kartu Total Saldo di halaman Akun.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.11.0',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added structured account categories: Commercial Bank, Digital Bank, E-Wallet, and Cash with section subtotals and counts.',
          textId: 'Pengelompokan akun ke dalam kategori terstruktur: Bank Konvensional, Bank Digital, E-Wallet, dan Tunai lengkap dengan subtotal dan jumlah akun.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Automatic balance-descending ordering within each category for a clean, frictionless financial overview.',
          textId: 'Pengurutan otomatis berdasarkan saldo terbesar di tiap kategori untuk pengalaman finansial yang bersih dan rapi.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.10.0',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added drag-and-drop customization for accounts in Accounts page, allowing custom ordering across the entire app.',
          textId: 'Menambahkan fitur drag-and-drop untuk mengatur dan mengkustomisasi urutan akun di halaman Akun dan seluruh aplikasi.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Added interactive grip handles on account cards and seamless offline storage for preferred order.',
          textId: 'Menambahkan pegangan geser interaktif pada kartu akun serta penyimpanan urutan preferensi secara offline.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.9.2',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Synchronized Total Balance to strictly equal the sum of active accounts listed in Your Accounts.',
          textId: 'Menyelaraskan Total Saldo agar benar-benar persis sama dengan total penjumlahan uang pada daftar Akun Anda.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Streamlined account balance input: simplified label to "Balance" showing real-time current balance instead of starting balance.',
          textId: 'Penyederhanaan input saldo akun: mengganti label menjadi "Saldo" yang menampilkan saldo riil saat ini (bukan saldo awal).',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.9.1',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Refined Home header layout: dynamic greeting on top and prominent username below without truncation.',
          textId: 'Penyempurnaan tata letak header Beranda: sapaan ramah di atas dan nama pengguna tebal di bawah tanpa terpotong.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified Transactions page header: date switcher placed inside curved green app bar consistent with Budget and Insights.',
          textId: 'Penyelarasan header halaman Transaksi: pemilih rentang tanggal disematkan di header hijau melengkung seragam dengan Anggaran dan Wawasan.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.9.0',
      dateEn: 'November 1, 2026',
      dateId: '1 November 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Dedicated Accounts management page with balances, inter-account transfers, and transaction history.',
          textId: 'Halaman manajemen Akun khusus dengan rincian saldo, transfer antar rekening, dan riwayat transaksi.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: '3-Tab Insights layout (Overview, Categories, Trend) with 6-period historical trend table.',
          textId: 'Tampilan Wawasan 3 tab (Ringkasan, Kategori, Tren) dengan tabel perbandingan tren 6 periode.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Income & Expense summary tiles on Transactions page and positive action EmptyStateCards.',
          textId: 'Ringkasan Pemasukan & Pengeluaran di halaman Transaksi serta EmptyStateCard dengan ajakan positif.',
        ),
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Curved sheet headers across Home, Budget, and Insights for a polished, cohesive aesthetic.',
          textId: 'Header lembar melengkung di Beranda, Anggaran, dan Wawasan untuk tampilan yang elegan dan kohesif.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.7',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      isCurrent: false,
      changes: [
        ChangeItem(
          type: ChangeType.changed,
          textEn: 'Unified signature Botanical Forest theme (Night Pine, Velvet Forest & Sage) for a distinctive, cohesive aesthetic identity.',
          textId: 'Tema eksklusif Signature Botanical Forest (Night Pine, Velvet Forest & Sage) untuk identitas visual yang khas dan berkarakter.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Monthly Start Day (Payday) preference: customize the start day of monthly budget cycles (e.g. 25th) with dynamic period calculations.',
          textId: 'Preferensi Tanggal Mulai Bulanan (Gajian): sesuaikan tanggal awal siklus anggaran bulanan (misal tgl 25) dengan kalkulasi periode dinamis.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Synchronized balance masking: hiding Total Balance now simultaneously masks individual wallet amounts in Wallets & Accounts.',
          textId: 'Sinkronisasi sembunyikan saldo: menyembunyikan Total Saldo kini secara serentak juga menyamarkan nominal di bagian Dompet & Rekening.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.6',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed budget zeroing reversion during cloud sync by preventing stale Firestore merge overwrites and adding timestamp conflict resolution.',
          textId: 'Memperbaiki anggaran bernilai 0 yang kembali ke nominal lama saat sinkronisasi cloud dengan mencegah merge usang pada Firestore dan menambahkan pelacakan timestamp.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.5',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Manual "Send to Cloud" button to immediately upload and backup all local SQLite data to Firestore with item count confirmation.',
          textId: 'Tombol manual "Kirim ke Cloud" untuk mengunggah dan mencadangkan seluruh data SQLite lokal langsung ke Firestore lengkap dengan konfirmasi jumlah data.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Manual "Fetch from Cloud" button to restore and pull all latest cloud data into the local device database.',
          textId: 'Tombol manual "Tarik dari Cloud" untuk memulihkan dan mengambil seluruh data terbaru dari cloud ke database lokal.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'In-app Version Changelog viewer in Settings to inspect release notes and patch history offline anytime.',
          textId: 'Fitur Catatan Pembaruan (Changelog) bawaan aplikasi pada menu Pengaturan untuk meninjau riwayat rilis dan patch secara offline kapan saja.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.4',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Resolved Maven Central HTTP 429 rate limit during GitHub Actions CI build by adding Google Cloud Maven mirror and Gradle build caching.',
          textId: 'Mengatasi kendala HTTP 429 rate-limiting pada Maven Central saat build CI di GitHub Actions dengan mirror resmi Google Cloud dan cache dependensi Gradle.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.3',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Permanent account deletion wipe across Firestore collections and username reservations, allowing immediate re-registration.',
          textId: 'Pembersihan tuntas saat hapus akun pada seluruh koleksi Firestore dan reservasi username, memungkinkan nama pengguna didaftarkan ulang seketika.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Multi-language localization for default wallets & accounts (Main Account, Digital Bank, Cash, E-Wallet) across English and Indonesian.',
          textId: 'Dukungan multibahasa untuk nama dompet & rekening bawaan (Rekening Utama, Bank Digital, Tunai, E-Wallet) pada Bahasa Inggris dan Bahasa Indonesia.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.2',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Resolved logout abort caused by missing SQLite table migration for debts and tx_templates.',
          textId: 'Memperbaiki kendala gagal logout akibat migrasi tabel SQLite yang belum selesai pada tabel debts dan tx_templates.',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Added automated SQLite self-healing for missing tables on startup.',
          textId: 'Menambahkan mekanisme pemulihan mandiri (self-healing) otomatis saat aplikasi dibuka jika ada tabel database lokal yang belum terbentuk.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.1',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Complete multi-language localization for the Financial Insight tab (labels, charts, empty states, and dynamic advice).',
          textId: 'Lokalisasi multibahasa lengkap untuk tab Insight Keuangan (label grafik, status kosong, dan ringkasan finansial cerdas).',
        ),
        ChangeItem(
          type: ChangeType.fixed,
          textEn: 'Fixed cross-device budget category synchronization.',
          textId: 'Memperbaiki sinkronisasi kategori anggaran antar-perangkat.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.8.0',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Debts & Split Bills module to track IOUs, bill shares, and partial repayments.',
          textId: 'Modul Hutang & Patungan untuk mencatat siapa berhutang ke siapa, patungan tagihan, dan pelunasan bertahap.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Exportable PDF financial reports with custom date ranges, category breakdowns, and transaction details.',
          textId: 'Ekspor laporan keuangan format PDF lengkap dengan ringkasan kategori dan rincian transaksi untuk periode tanggal fleksibel.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Smart local notifications and daily logging reminder.',
          textId: 'Notifikasi lokal cerdas dan pengingat harian untuk mencatat pengeluaran secara konsisten.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Quick transaction templates for 1-tap logging of routine expenses.',
          textId: 'Template transaksi cepat untuk mencatat pengeluaran berulang dengan satu ketukan.',
        ),
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Needs vs. Wants spending tag allocation for deeper financial clarity.',
          textId: 'Penandaan kategori Kebutuhan (Needs) vs Keinginan (Wants) untuk evaluasi alokasi pengeluaran.',
        ),
      ],
    ),
    ReleaseEntry(
      version: '1.7.0',
      dateEn: 'October 30, 2026',
      dateId: '30 Oktober 2026',
      changes: [
        ChangeItem(
          type: ChangeType.added,
          textEn: 'Replaced Target tab with comprehensive Financial Insight tab featuring cashflow trends, pie charts, and actionable financial summaries.',
          textId: 'Menggantikan tab Target dengan tab Insight Keuangan komprehensif lengkap dengan grafik tren arus kas, diagram kategori, dan ringkasan cerdas.',
        ),
      ],
    ),
  ];
}

/// Menampilkan lembar changelog modal yang elegan.
void showAppChangelogSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const AppChangelogSheet(),
  );
}

class AppChangelogSheet extends StatelessWidget {
  const AppChangelogSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIndonesian = AppLocale.code == 'id';
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return GlassSheetContainer(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.themeColors.primary.withValues(
                          alpha: 0.14,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.themeColors.primary.withValues(
                            alpha: 0.30,
                          ),
                        ),
                      ),
                      child: Icon(
                        Icons.history_edu_rounded,
                        color: context.themeColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('Version Changelog'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr("What's new in Wall o' Pay v{version}", {
                              'version': UpdateCheckerService.currentVersion,
                            }),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: context.tr('Close'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: context.themeColors.borderOutline.withValues(
                  alpha: 0.45,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  itemCount: AppChangelog.releases.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final release = AppChangelog.releases[index];
                    return StaggeredFadeSlide(
                      delay: Duration(milliseconds: (index.clamp(0, 4)) * 45),
                      child: _ReleaseCard(
                        release: release,
                        isIndonesian: isIndonesian,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  const _ReleaseCard({required this.release, required this.isIndonesian});

  final ReleaseEntry release;
  final bool isIndonesian;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final primaryCol = colors.primary;

    return AppCard(
      featured: release.isCurrent,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'v${release.version}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: release.isCurrent ? primaryCol : null,
                ),
              ),
              const SizedBox(width: 8),
              if (release.isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: primaryCol,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isIndonesian ? 'TERBARU' : 'LATEST',
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              const Spacer(),
              Text(
                isIndonesian ? release.dateId : release.dateEn,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...release.changes.map(
            (item) => _ChangeItemRow(item: item, isIndonesian: isIndonesian),
          ),
        ],
      ),
    );
  }
}

class _ChangeItemRow extends StatelessWidget {
  const _ChangeItemRow({required this.item, required this.isIndonesian});

  final ChangeItem item;
  final bool isIndonesian;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;

    Color badgeBg;
    Color badgeFg;
    String badgeLabel;

    switch (item.type) {
      case ChangeType.added:
        badgeFg = colors.income;
        badgeBg = badgeFg.withValues(alpha: 0.14);
        badgeLabel = isIndonesian ? 'BARU' : 'ADDED';
        break;
      case ChangeType.changed:
        badgeFg = colors.accentSecondary;
        badgeBg = badgeFg.withValues(alpha: 0.14);
        badgeLabel = isIndonesian ? 'UBAH' : 'CHANGED';
        break;
      case ChangeType.fixed:
        badgeFg = colors.warning;
        badgeBg = badgeFg.withValues(alpha: 0.14);
        badgeLabel = isIndonesian ? 'PERBAIKAN' : 'FIXED';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                color: badgeFg,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isIndonesian ? item.textId : item.textEn,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
