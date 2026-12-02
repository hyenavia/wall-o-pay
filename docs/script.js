/**
 * Wall o' Pay: Landing page interactive logic
 * Bilingual (EN default / ID), multi-currency preview (IDR / USD),
 * mode switcher, budget calibrator, and GitHub Releases APK resolution.
 */

const REPO_NAME = "hyenavia/wall-o-pay";
const APP_VERSION = "3.10.4";

let activeLang = "en";
let activeCurrency = "IDR";
let activeMode = "pulse";
let activeCalibratorStep = 2;

const I18N = {
  en: {
    skipLink: "Skip to main content",
    navHome: "Home",
    navCapabilities: "Capabilities",
    navInteractive: "Interactive",
    navWidgets: "Widgets",
    navArchitecture: "Architecture",
    navFaq: "FAQ",
    navMenuLabel: "Menu",
    downloadApkShort: "Download APK",
    heroKicker: `Version ${APP_VERSION} · Offline-first Android finance`,
    heroTitle: 'Grow better<br><em class="hero-title-accent">financial habits</em>',
    heroLead:
      "An offline-first personal finance app for Android. Record transactions locally with Drift SQLite, manage 50/30/20 budget pools, and switch between IDR and 6 global currencies, protected by Android Keystore biometrics.",
    heroExploreBtn: "Inspect architecture",
    abiNote:
      'Default APK targets Android 64-bit (<code>arm64-v8a</code>). Using a 32-bit device or emulator? <a href="https://github.com/hyenavia/wall-o-pay/releases/latest" target="_blank" rel="noopener">Choose another ABI on GitHub Releases</a>.',
    proofZeroTelemetry: "Zero telemetry",
    proofSqlite: "Local Drift SQLite",
    proofGlobal: "IDR & global currencies",
    proofOpenSource: "MIT open source",
    cap1Title: "Local Drift SQLite engine",
    cap1Desc: "Offline-first storage with instant local reads and writes without waiting for a server.",
    cap2Title: "Hardware Keystore lock",
    cap2Desc: "2,048-iteration salted HMAC-SHA256 PIN, monotonic anti-tamper lockout, biometrics, and Android 12+ transfer exclusion.",
    cap3Title: "50/30/20 budget pools",
    cap3Desc: "Automatic allocation into Needs, Wants, and Savings with monthly rollover.",
    cap4Title: "Portable local exports",
    cap4Desc: "No ads, no trackers, free PDF & formula-safe CSV exports, and atomic pre-validated JSON backups.",
    trackEyebrow: "Interactive preview",
    trackTitle: "Command your cashflow <em>in real time</em>",
    trackLead:
      "Select a mode or switch currency below to preview how Wall o' Pay calculates your daily safe quota and monthly pools.",
    trackEngineKicker: "Interactive preview mode",
    modePulseName: "Daily Pulse Radar",
    modePulseDetail: "Safe spending pace",
    modePoolsName: "50/30/20 pools",
    modePoolsDetail: "Monthly rollover",
    modeRapidName: "Rapid 5s logging",
    modeRapidDetail: "Inline arithmetic",
    modeDebtName: "Debt & split bills",
    modeDebtDetail: "Due date alerts",
    trackFeat1Title: "Dynamic spending pulse",
    trackFeat1Desc:
      "Adjusts your daily spending limit automatically based on remaining cycle days and fixed bills.",
    trackFeat2Title: "Built in Indonesia, ready globally",
    trackFeat2Desc:
      "Defaults to Rupiah (IDR) and Indonesian or English, with offline switching to USD, EUR, GBP, SGD, MYR, and JPY.",
    widgetsEyebrow: "Android home screen widgets",
    widgetsTitle: "Glanceable numbers, <em>right on your screen</em>",
    widgetsLead:
      "Check your cashflow without opening the full app. Native Android home screen widgets backed by your local Drift SQLite database.",
    w1Brand: "Daily pulse radar",
    w1Status: "Safe",
    w1DialSub: "SAFE TODAY",
    w1Foot: "Remaining November quota",
    w2Brand: "Quick 5s log",
    w2Status: "Local",
    w2Item1: "Dining & coffee",
    w2Item2: "Supermarket needs",
    w2Foot: "Tap home screen widget to log in 5s",
    w3Brand: "50/30/20 allocation",
    w3Status: "Balanced",
    w3Needs: "Needs (50%)",
    w3NeedsPct: "62% spent",
    w3Wants: "Wants (30%)",
    w3WantsPct: "40% spent",
    w3Savings: "Savings (20%)",
    w3SavingsPct: "85% saved",
    archEyebrow: "Architecture & calibrator",
    archTitle: "Engineered for <em>offline control</em>",
    archLead:
      "Test the live budget calibrator below, or inspect how local storage and Android Keystore protect your financial records.",
    calBadge: "Live calibrator",
    calTitle: "Calibrate your daily safe pace",
    calDailyLabel: "Daily Safe Pulse",
    calNeedsLabel: "Needs (50%)",
    calSavingsLabel: "Savings (20%)",
    bentoKeyTitle: "Hardware biometric Keystore",
    bentoKeyDesc:
      "PIN is never stored in plaintext. Protected with 2,048-iteration salted HMAC-SHA256 in Android Keystore, monotonic anti-tamper lockout, fail-closed recovery, and Android 12+ device-transfer exclusion.",
    bentoSqlTitle: "Offline-first & isolated cloud",
    bentoSqlDesc:
      "Drift SQLite runs locally on device with zero cloud requirement. Optional email-only Firebase sync enforces strict owner-only Firestore rules and clean multi-account isolation.",
    bentoExportTitle: "Free export, receipt OCR & multi-currency",
    bentoExportDesc:
      "Built with Indonesian Rupiah (IDR) as primary and ready for USD, EUR, GBP, SGD, MYR, and JPY offline, with on-device receipt OCR, filtered PDF statements, formula-safe CSV, and atomic pre-validated JSON backups.",
    badgePdf: "PDF reports",
    badgeCsv: "CSV spreadsheets",
    badgeJson: "JSON backup",
    themesEyebrow: "Two coastal atmospheres",
    themesTitle: "Choose your <em>coast</em>",
    themesLead:
      "One layout, two palettes. Keep the nocturnal Vice City Sunset default or switch to crisp Vice City Daylight anytime.",
    themeSunsetSub: "Nocturnal twilight plum, sunset magenta, and ocean cyan",
    themeDaylightSub: "Soft lavender plum, crimson magenta, and ocean sapphire contrast",
    faqEyebrow: "About Wall o' Pay",
    faqTitle: "Clear answers,<br><em>zero surprises</em>",
    faqQuote:
      "“A private financial space where every payment you record and every savings reserve stays under your own control.”",
    faqSub:
      "Wall o' Pay is open-source, offline-first, and free of ad trackers or forced cloud subscriptions.",
    faqQ1: "Is Wall o' Pay completely free and ad-free?",
    faqA1:
      "Yes. Wall o' Pay is 100% open-source under the MIT License. There are no ads, no trackers, no subscriptions, and zero paywalls on PDF, CSV, or JSON exports.",
    faqQ2: "Does it work completely without an internet connection?",
    faqA2:
      "Yes. Wall o' Pay uses an offline-first Drift SQLite engine, so logging transactions, checking your Daily Financial Pulse, and reviewing analytics work locally even in airplane mode.",
    faqQ3: "Can I use currencies other than Indonesian Rupiah (IDR)?",
    faqA3:
      "Yes. While IDR (Rp) is the primary default, you can switch anytime in Settings or Onboarding to USD ($), EUR (€), GBP (£), SGD (S$), MYR (RM), or JPY (¥) with matching number separators and quick-amount presets, all 100% offline.",
    faqQ4: "How are my PIN and biometric credentials protected?",
    faqA4:
      "Your PIN is never saved in plaintext. It uses 2,048-iteration salted HMAC-SHA256 inside Android Keystore with native biometrics, monotonic anti-tamper lockout, fail-closed recovery, Android 12+ backup/transfer exclusion, privacy-redacted alerts, and owner-only email cloud sync rules.",
    faqQ5: "Why is it distributed as a direct APK via GitHub Releases?",
    faqA5:
      "Direct distribution via hardened GitHub Actions releases allows anyone to inspect the source code, verify published SHA-256 checksums (SHA256SUMS.txt), and install ABI-split updates immediately without app store review delays.",
    artEyebrow: "Vice City Sunset palette",
    artTitle: 'Signature atmosphere,<br><em class="hero-title-accent">built for daily focus</em>',
    artLead:
      "Warm twilight plum surfaces paired with high-contrast figures for calm evening budget reviews.",
    ctaEyebrow: "Offline personal finance",
    ctaTitle: 'Start building your<br><em class="hero-title-accent">financial habit</em>',
    ctaLead:
      "Keep every transaction and budget pool on your device with Wall o' Pay. Private, offline-first, and open source.",
    viewReleaseNotes: "View release notes",
    footerTagline:
      "Your money, under your control. An offline-first personal finance application crafted in Indonesia with global multi-currency support.",
    footerNavTitle: "Navigation",
    footerInteractive: "Interactive preview",
    footerWidgets: "Android widgets",
    footerCommunityTitle: "Open source & community",
    footerGithub: "GitHub repository",
    footerChangelog: "Changelog",
    footerLicense: "MIT License",
    footerFeedback: "Feedback form"
  },
  id: {
    skipLink: "Lewati ke konten utama",
    navHome: "Beranda",
    navCapabilities: "Keunggulan",
    navInteractive: "Interaktif",
    navWidgets: "Widget",
    navArchitecture: "Arsitektur",
    navFaq: "FAQ",
    navMenuLabel: "Menu",
    downloadApkShort: "Unduh APK",
    heroKicker: `Versi ${APP_VERSION} · Keuangan Android offline-first`,
    heroTitle: 'Bangun kebiasaan<br><em class="hero-title-accent">finansial sehat</em>',
    heroLead:
      "Aplikasi keuangan pribadi offline-first untuk Android. Catat transaksi secara lokal dengan Drift SQLite, atur pos anggaran 50/30/20, dan gunakan IDR atau 6 mata uang global dengan kunci biometrik Android Keystore.",
    heroExploreBtn: "Lihat arsitektur",
    abiNote:
      'APK bawaan menargetkan Android 64-bit (<code>arm64-v8a</code>). Memakai perangkat 32-bit atau emulator? <a href="https://github.com/hyenavia/wall-o-pay/releases/latest" target="_blank" rel="noopener">Pilih ABI lain di GitHub Releases</a>.',
    proofZeroTelemetry: "Tanpa telemetri",
    proofSqlite: "Drift SQLite lokal",
    proofGlobal: "IDR & mata uang global",
    proofOpenSource: "Open source MIT",
    cap1Title: "Mesin Drift SQLite lokal",
    cap1Desc: "Penyimpanan offline-first dengan baca dan tulis data lokal tanpa menunggu server.",
    cap2Title: "Kunci Hardware Keystore",
    cap2Desc: "Hash PIN salted HMAC-SHA256 2.048 iterasi, lockout monotonik anti-manipulasi, biometrik, dan proteksi transfer Android 12+.",
    cap3Title: "Pos anggaran 50/30/20",
    cap3Desc: "Pembagian otomatis ke Kebutuhan, Keinginan, dan Tabungan dengan rollover bulanan.",
    cap4Title: "Ekspor data lokal bebas",
    cap4Desc: "Tanpa iklan, tanpa pelacak, ekspor PDF & CSV aman formula gratis, serta cadangan JSON tervalidasi atomik.",
    trackEyebrow: "Pratinjau interaktif",
    trackTitle: "Kendalikan arus kas <em>secara langsung</em>",
    trackLead:
      "Pilih mode atau ganti mata uang di bawah untuk melihat bagaimana Wall o' Pay menghitung kuota harian dan pos bulanan Anda.",
    trackEngineKicker: "Mode pratinjau interaktif",
    modePulseName: "Radar Nadi Harian",
    modePulseDetail: "Laju belanja aman",
    modePoolsName: "Pos 50/30/20",
    modePoolsDetail: "Rollover bulanan",
    modeRapidName: "Catat cepat 5 detik",
    modeRapidDetail: "Kalkulator langsung",
    modeDebtName: "Utang & patungan",
    modeDebtDetail: "Pengingat jatuh tempo",
    trackFeat1Title: "Nadi belanja dinamis",
    trackFeat1Desc:
      "Menyesuaikan batas belanja harian secara otomatis berdasarkan sisa hari periode dan tagihan rutin.",
    trackFeat2Title: "Karya Indonesia, siap global",
    trackFeat2Desc:
      "Hadir dengan Rupiah (IDR) dan Bahasa Indonesia/Inggris, serta mendukung USD, EUR, GBP, SGD, MYR, dan JPY secara offline.",
    widgetsEyebrow: "Widget layar utama Android",
    widgetsTitle: "Angka penting, <em>langsung di layar utama</em>",
    widgetsLead:
      "Pantau arus kas tanpa membuka penuh aplikasi lewat widget Android yang membaca database lokal Drift SQLite.",
    w1Brand: "Radar nadi harian",
    w1Status: "Aman",
    w1DialSub: "AMAN HARI INI",
    w1Foot: "Sisa kuota November",
    w2Brand: "Catat cepat 5 detik",
    w2Status: "Lokal",
    w2Item1: "Kopi & makan",
    w2Item2: "Belanja kebutuhan",
    w2Foot: "Ketuk widget di layar utama untuk catat 5 detik",
    w3Brand: "Alokasi 50/30/20",
    w3Status: "Seimbang",
    w3Needs: "Kebutuhan (50%)",
    w3NeedsPct: "62% terpakai",
    w3Wants: "Keinginan (30%)",
    w3WantsPct: "40% terpakai",
    w3Savings: "Tabungan (20%)",
    w3SavingsPct: "85% tersimpan",
    archEyebrow: "Arsitektur & kalibrator",
    archTitle: "Dirancang untuk <em>kendali offline</em>",
    archLead:
      "Coba kalibrator anggaran di bawah ini, atau lihat bagaimana penyimpanan lokal dan Android Keystore menjaga data keuangan Anda.",
    calBadge: "Kalibrator langsung",
    calTitle: "Kalibrasi laju belanja harian Anda",
    calDailyLabel: "Nadi Aman Harian",
    calNeedsLabel: "Kebutuhan (50%)",
    calSavingsLabel: "Tabungan (20%)",
    bentoKeyTitle: "Biometric hardware Keystore",
    bentoKeyDesc:
      "PIN tidak pernah disimpan polos. Dilindungi salted HMAC-SHA256 2.048 iterasi di Android Keystore, lockout monotonik anti-manipulasi jam, pemulihan fail-closed, dan pengecualian transfer perangkat Android 12+.",
    bentoSqlTitle: "Offline-first & cloud terisolasi",
    bentoSqlDesc:
      "Drift SQLite berjalan penuh secara lokal tanpa kewajiban cloud. Sinkronisasi Firebase opsional berbasis email dilindungi aturan Firestore khusus pemilik dan isolasi multi-akun ketat.",
    bentoExportTitle: "Ekspor gratis, OCR struk & multi-mata uang",
    bentoExportDesc:
      "Hadir dengan IDR sebagai utama serta dukungan offline USD, EUR, GBP, SGD, MYR, dan JPY, lengkap dengan OCR struk di perangkat, laporan PDF terfilter, CSV aman formula, dan cadangan JSON tervalidasi atomik.",
    badgePdf: "Laporan PDF",
    badgeCsv: "Spreadsheet CSV",
    badgeJson: "Cadangan JSON",
    themesEyebrow: "Dua atmosfer pesisir",
    themesTitle: "Pilih suasana <em>pantai Anda</em>",
    themesLead:
      "Satu tata letak, dua palet warna. Pertahankan tema malam Vice City Sunset atau beralih ke Vice City Daylight kapan saja.",
    themeSunsetSub: "Plum malam pekat, magenta senja, dan cyan pesisir",
    themeDaylightSub: "Lavender plum lembut, magenta kirmizi, dan kontras safir siang hari",
    faqEyebrow: "Tentang Wall o' Pay",
    faqTitle: "Jawaban jelas,<br><em>tanpa kejutan</em>",
    faqQuote:
      "“Ruang keuangan pribadi tempat setiap transaksi yang Anda catat dan dana tabungan tetap berada di bawah kendali Anda.”",
    faqSub:
      "Wall o' Pay bersifat open-source, offline-first, dan bebas dari pelacak iklan maupun langganan cloud paksa.",
    faqQ1: "Apakah Wall o' Pay benar-benar gratis dan bebas iklan?",
    faqA1:
      "Ya. Wall o' Pay 100% open-source berlisensi MIT. Tanpa iklan, tanpa pelacak, tanpa langganan, dan ekspor PDF, CSV, maupun JSON gratis selamanya.",
    faqQ2: "Apakah aplikasi tetap berjalan penuh tanpa koneksi internet?",
    faqA2:
      "Ya. Mesin Drift SQLite offline-first membuat pencatatan transaksi, Radar Nadi Harian, dan analitik bekerja lokal bahkan dalam mode pesawat.",
    faqQ3: "Apakah bisa memakai mata uang selain Rupiah (IDR)?",
    faqA3:
      "Ya. Meski IDR (Rp) menjadi default utama, Anda bisa beralih kapan saja di Pengaturan atau Onboarding ke USD ($), EUR (€), GBP (£), SGD (S$), MYR (RM), atau JPY (¥) secara offline.",
    faqQ4: "Bagaimana PIN dan biometrik saya diamankan?",
    faqA4:
      "PIN tidak pernah disimpan polos, melainkan dilindungi salted HMAC-SHA256 2.048 iterasi di Android Keystore bersama biometrik native, lockout monotonik anti-manipulasi jam, pemulihan fail-closed, pengecualian transfer Android 12+, notifikasi privasi ter-redaksi, dan aturan cloud khusus pemilik.",
    faqQ5: "Mengapa dirilis sebagai APK langsung di GitHub Releases?",
    faqA5:
      "Distribusi langsung melalui pipeline GitHub Actions yang diperketat memudahkan siapa pun meninjau kode sumber, memverifikasi checksum SHA-256 (SHA256SUMS.txt), dan mengunduh pembaruan per ABI secara langsung tanpa jeda peninjauan toko aplikasi.",
    artEyebrow: "Palet Vice City Sunset",
    artTitle: 'Atmosfer khas,<br><em class="hero-title-accent">dirancang untuk fokus</em>',
    artLead:
      "Permukaan plum senja yang hangat dipadukan dengan angka kontras tinggi untuk tinjauan anggaran harian yang tenang.",
    ctaEyebrow: "Keuangan pribadi offline",
    ctaTitle: 'Mulai bangun<br><em class="hero-title-accent">kebiasaan finansial</em>',
    ctaLead:
      "Simpan setiap transaksi dan pos anggaran di perangkat Anda bersama Wall o' Pay. Privat, offline-first, dan open source.",
    viewReleaseNotes: "Lihat catatan rilis",
    footerTagline:
      "Uang Anda, kendali Anda. Aplikasi keuangan pribadi offline-first yang dibuat di Indonesia dengan dukungan multi-mata uang global.",
    footerNavTitle: "Navigasi",
    footerInteractive: "Pratinjau interaktif",
    footerWidgets: "Widget Android",
    footerCommunityTitle: "Open source & komunitas",
    footerGithub: "Repositori GitHub",
    footerChangelog: "Catatan perubahan",
    footerLicense: "Lisensi MIT",
    footerFeedback: "Formulir masukan"
  }
};

const MODE_DATA = {
  IDR: {
    en: {
      pulse: {
        cardLabel: "Active Safe Daily Quota",
        amount: "Rp 145.000",
        amountSub: "/ day safe to spend",
        badgeText: "Safe Speed",
        badgeClass: "badge-safe",
        meterScale: 0.38,
        meterGradient: "var(--oled-emerald)",
        stats: [
          { label: "Remaining", val: "Rp 4.35M", pos: false },
          { label: "Cycle", val: "18 Days", pos: false },
          { label: "Buffer", val: "+14.2%", pos: true }
        ],
        txTitle: "Primary Salary (Cashflow In)",
        txSub: "Direct Deposit · Today",
        txAmount: "+Rp 8.500.000",
        txIsPositive: true,
        tx2Title: "Morning Espresso & Oat",
        tx2Sub: "Wants Pool · 08:24",
        tx2Amount: "-Rp 34.000",
        tx2IsPositive: false,
        dockTab: "home",
        card2Label: "Monthly Safe Velocity",
        card2Value: "62% Remaining",
        card2Sub: "Steady surplus momentum",
        chartLine: "M0,58 Q40,48 80,36 T160,26 T220,14",
        chartArea: "M0,58 Q40,48 80,36 T160,26 T220,14 L220,72 L0,72 Z",
        chartDotX: 165,
        chartDotY: 25,
        breakdown: [
          { label: "Needs Pool", val: "50%", scale: 0.5 },
          { label: "Wants Pool", val: "30%", scale: 0.3 },
          { label: "Savings Reserve", val: "20%", scale: 0.2 }
        ],
        mascotAvatar: "images/chibi/chibi_01.png"
      },
      pools: {
        cardLabel: "Monthly Pool Allocation",
        amount: "Rp 8.500.000",
        amountSub: "Needs (50%) · Wants (30%) · Savings (20%)",
        badgeText: "50/30/20",
        badgeClass: "badge-pools",
        meterScale: 0.5,
        meterGradient: "var(--oled-cyan)",
        stats: [
          { label: "Needs", val: "Rp 4.25M", pos: false },
          { label: "Wants", val: "Rp 2.55M", pos: false },
          { label: "Saved", val: "Rp 1.70M", pos: true }
        ],
        txTitle: "Emergency Reserve Deposit",
        txSub: "Savings Pool (20%) · Automatic",
        txAmount: "+Rp 1.700.000",
        txIsPositive: true,
        tx2Title: "Monthly Fiber & Utilities",
        tx2Sub: "Needs Pool (50%) · Auto-Logged",
        tx2Amount: "-Rp 420.000",
        tx2IsPositive: false,
        dockTab: "budget",
        card2Label: "Needs Pool Usage",
        card2Value: "62% Spent",
        card2Sub: "Groceries & utilities on track",
        chartLine: "M0,54 Q55,44 105,34 T175,28 T220,20",
        chartArea: "M0,54 Q55,44 105,34 T175,28 T220,20 L220,72 L0,72 Z",
        chartDotX: 135,
        chartDotY: 31,
        breakdown: [
          { label: "Needs Utilized", val: "62%", scale: 0.62 },
          { label: "Wants Utilized", val: "41%", scale: 0.41 },
          { label: "Savings Locked", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_03.png"
      },
      rapid: {
        cardLabel: "Local SQLite Transaction",
        amount: "-Rp 28.000",
        amountSub: "Built-in Math: 18000 + 10000",
        badgeText: "Saved Local",
        badgeClass: "badge-fast",
        meterScale: 0.18,
        meterGradient: "var(--oled-orange)",
        stats: [
          { label: "Storage", val: "SQLite", pos: true },
          { label: "Vault", val: "Receipt", pos: false },
          { label: "Mode", val: "Offline", pos: false }
        ],
        txTitle: "Coffee & Pastry",
        txSub: "Food & Dining · Photo Receipt Vault",
        txAmount: "-Rp 28.000",
        txIsPositive: false,
        tx2Title: "Commuter Rail Top-Up",
        tx2Sub: "Transport · Inline Calc",
        tx2Amount: "-Rp 50.000",
        tx2IsPositive: false,
        dockTab: "tx",
        card2Label: "Local Storage Engine",
        card2Value: "Drift SQLite",
        card2Sub: "Written on device · No server wait",
        chartLine: "M0,48 Q45,52 95,40 T165,30 T220,18",
        chartArea: "M0,48 Q45,52 95,40 T165,30 T220,18 L220,72 L0,72 Z",
        chartDotX: 110,
        chartDotY: 38,
        breakdown: [
          { label: "SQLite Commit", val: "Local", scale: 0.92 },
          { label: "Keystore Lock", val: "Active", scale: 1.0 },
          { label: "Cloud Queue", val: "0 Pending", scale: 0.12 }
        ],
        mascotAvatar: "images/chibi/chibi_04.png"
      },
      debt: {
        cardLabel: "Active Receivables & Debts",
        amount: "Rp 1.250.000",
        amountSub: "3 settled · 1 pending due in 4 days",
        badgeText: "Due Alert",
        badgeClass: "badge-due",
        meterScale: 0.75,
        meterGradient: "var(--oled-magenta)",
        stats: [
          { label: "Settled", val: "3 / 4", pos: true },
          { label: "Next Due", val: "4 Days", pos: false },
          { label: "Owed", val: "Rp 350K", pos: true }
        ],
        txTitle: "Dinner Party Split (Sarah)",
        txSub: "Custom Split Bill · Pending Due",
        txAmount: "+Rp 350.000",
        txIsPositive: true,
        tx2Title: "Studio Gear Installment",
        tx2Sub: "Auto-Payoff · Settled",
        tx2Amount: "-Rp 450.000",
        tx2IsPositive: false,
        dockTab: "goals",
        card2Label: "Payoff Countdown",
        card2Value: "4 Days Left",
        card2Sub: "Local due reminder set",
        chartLine: "M0,62 Q50,52 100,38 T170,22 T220,12",
        chartArea: "M0,62 Q50,52 100,38 T170,22 T220,12 L220,72 L0,72 Z",
        chartDotX: 195,
        chartDotY: 16,
        breakdown: [
          { label: "Sarah Split", val: "75%", scale: 0.75 },
          { label: "Alex Split", val: "100%", scale: 1.0 },
          { label: "Team Lunch", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_08.png"
      }
    },
    id: {
      pulse: {
        cardLabel: "Kuota Aman Harian Aktif",
        amount: "Rp 145.000",
        amountSub: "/ hari aman dibelanjakan",
        badgeText: "Laju Aman",
        badgeClass: "badge-safe",
        meterScale: 0.38,
        meterGradient: "var(--oled-emerald)",
        stats: [
          { label: "Tersisa", val: "Rp 4,35jt", pos: false },
          { label: "Siklus", val: "18 Hari", pos: false },
          { label: "Buffer", val: "+14,2%", pos: true }
        ],
        txTitle: "Gaji Utama (Arus Masuk)",
        txSub: "Transfer Masuk · Hari Ini",
        txAmount: "+Rp 8.500.000",
        txIsPositive: true,
        tx2Title: "Kopi Susu Pagi",
        tx2Sub: "Pos Keinginan · 08:24",
        tx2Amount: "-Rp 34.000",
        tx2IsPositive: false,
        dockTab: "home",
        card2Label: "Kecepatan Aman Bulanan",
        card2Value: "62% Tersisa",
        card2Sub: "Momentum surplus stabil",
        chartLine: "M0,58 Q40,48 80,36 T160,26 T220,14",
        chartArea: "M0,58 Q40,48 80,36 T160,26 T220,14 L220,72 L0,72 Z",
        chartDotX: 165,
        chartDotY: 25,
        breakdown: [
          { label: "Pos Kebutuhan", val: "50%", scale: 0.5 },
          { label: "Pos Keinginan", val: "30%", scale: 0.3 },
          { label: "Cadangan Tabungan", val: "20%", scale: 0.2 }
        ],
        mascotAvatar: "images/chibi/chibi_01.png"
      },
      pools: {
        cardLabel: "Alokasi Pos Bulanan",
        amount: "Rp 8.500.000",
        amountSub: "Kebutuhan (50%) · Keinginan (30%) · Tabungan (20%)",
        badgeText: "50/30/20",
        badgeClass: "badge-pools",
        meterScale: 0.5,
        meterGradient: "var(--oled-cyan)",
        stats: [
          { label: "Kebutuhan", val: "Rp 4,25jt", pos: false },
          { label: "Keinginan", val: "Rp 2,55jt", pos: false },
          { label: "Tabungan", val: "Rp 1,70jt", pos: true }
        ],
        txTitle: "Setoran Dana Darurat",
        txSub: "Pos Tabungan (20%) · Otomatis",
        txAmount: "+Rp 1.700.000",
        txIsPositive: true,
        tx2Title: "Internet & Utilitas Bulanan",
        tx2Sub: "Pos Kebutuhan (50%) · Otomatis",
        tx2Amount: "-Rp 420.000",
        tx2IsPositive: false,
        dockTab: "budget",
        card2Label: "Pemakaian Pos Kebutuhan",
        card2Value: "62% Terpakai",
        card2Sub: "Belanja & tagihan terkendali",
        chartLine: "M0,54 Q55,44 105,34 T175,28 T220,20",
        chartArea: "M0,54 Q55,44 105,34 T175,28 T220,20 L220,72 L0,72 Z",
        chartDotX: 135,
        chartDotY: 31,
        breakdown: [
          { label: "Kebutuhan Terpakai", val: "62%", scale: 0.62 },
          { label: "Keinginan Terpakai", val: "41%", scale: 0.41 },
          { label: "Tabungan Terkunci", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_03.png"
      },
      rapid: {
        cardLabel: "Transaksi SQLite Lokal",
        amount: "-Rp 28.000",
        amountSub: "Hitung Langsung: 18000 + 10000",
        badgeText: "Tersimpan",
        badgeClass: "badge-fast",
        meterScale: 0.18,
        meterGradient: "var(--oled-orange)",
        stats: [
          { label: "Simpan", val: "SQLite", pos: true },
          { label: "Struk", val: "Lokal", pos: false },
          { label: "Mode", val: "Offline", pos: false }
        ],
        txTitle: "Kopi & Roti Pagi",
        txSub: "Makan & Minum · Foto Struk",
        txAmount: "-Rp 28.000",
        txIsPositive: false,
        tx2Title: "Isi Ulang KRL Commuter",
        tx2Sub: "Transportasi · Kalkulator",
        tx2Amount: "-Rp 50.000",
        tx2IsPositive: false,
        dockTab: "tx",
        card2Label: "Mesin Penyimpanan Lokal",
        card2Value: "Drift SQLite",
        card2Sub: "Tersimpan di perangkat · Tanpa tunggu server",
        chartLine: "M0,48 Q45,52 95,40 T165,30 T220,18",
        chartArea: "M0,48 Q45,52 95,40 T165,30 T220,18 L220,72 L0,72 Z",
        chartDotX: 110,
        chartDotY: 38,
        breakdown: [
          { label: "Commit SQLite", val: "Lokal", scale: 0.92 },
          { label: "Kunci Keystore", val: "Aktif", scale: 1.0 },
          { label: "Antrean Cloud", val: "0 Pending", scale: 0.12 }
        ],
        mascotAvatar: "images/chibi/chibi_04.png"
      },
      debt: {
        cardLabel: "Piutang & Tagihan Aktif",
        amount: "Rp 1.250.000",
        amountSub: "3 lunas · 1 jatuh tempo 4 hari lagi",
        badgeText: "Pengingat",
        badgeClass: "badge-due",
        meterScale: 0.75,
        meterGradient: "var(--oled-magenta)",
        stats: [
          { label: "Lunas", val: "3 / 4", pos: true },
          { label: "Tempo", val: "4 Hari", pos: false },
          { label: "Piutang", val: "Rp 350rb", pos: true }
        ],
        txTitle: "Patungan Makan Malam (Sarah)",
        txSub: "Split Bill Kustom · Menunggu",
        txAmount: "+Rp 350.000",
        txIsPositive: true,
        tx2Title: "Cicilan Perangkat Kerja",
        tx2Sub: "Bayar Otomatis · Lunas",
        tx2Amount: "-Rp 450.000",
        tx2IsPositive: false,
        dockTab: "goals",
        card2Label: "Hitung Mundur Pelunasan",
        card2Value: "4 Hari Lagi",
        card2Sub: "Pengingat lokal aktif",
        chartLine: "M0,62 Q50,52 100,38 T170,22 T220,12",
        chartArea: "M0,62 Q50,52 100,38 T170,22 T220,12 L220,72 L0,72 Z",
        chartDotX: 195,
        chartDotY: 16,
        breakdown: [
          { label: "Patungan Sarah", val: "75%", scale: 0.75 },
          { label: "Patungan Alex", val: "100%", scale: 1.0 },
          { label: "Makan Tim", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_08.png"
      }
    }
  },
  USD: {
    en: {
      pulse: {
        cardLabel: "Active Safe Daily Quota",
        amount: "$42",
        amountSub: "/ day safe to spend",
        badgeText: "Safe Speed",
        badgeClass: "badge-safe",
        meterScale: 0.38,
        meterGradient: "var(--oled-emerald)",
        stats: [
          { label: "Remaining", val: "$1,250", pos: false },
          { label: "Cycle", val: "18 Days", pos: false },
          { label: "Buffer", val: "+14.2%", pos: true }
        ],
        txTitle: "Primary Salary (Cashflow In)",
        txSub: "Direct Deposit · Today",
        txAmount: "+$2,500",
        txIsPositive: true,
        tx2Title: "Morning Espresso & Oat",
        tx2Sub: "Wants Pool · 08:24",
        tx2Amount: "-$6",
        tx2IsPositive: false,
        dockTab: "home",
        card2Label: "Monthly Safe Velocity",
        card2Value: "62% Remaining",
        card2Sub: "Steady surplus momentum",
        chartLine: "M0,58 Q40,48 80,36 T160,26 T220,14",
        chartArea: "M0,58 Q40,48 80,36 T160,26 T220,14 L220,72 L0,72 Z",
        chartDotX: 165,
        chartDotY: 25,
        breakdown: [
          { label: "Needs Pool", val: "50%", scale: 0.5 },
          { label: "Wants Pool", val: "30%", scale: 0.3 },
          { label: "Savings Reserve", val: "20%", scale: 0.2 }
        ],
        mascotAvatar: "images/chibi/chibi_01.png"
      },
      pools: {
        cardLabel: "Monthly Pool Allocation",
        amount: "$2,500",
        amountSub: "Needs (50%) · Wants (30%) · Savings (20%)",
        badgeText: "50/30/20",
        badgeClass: "badge-pools",
        meterScale: 0.5,
        meterGradient: "var(--oled-cyan)",
        stats: [
          { label: "Needs", val: "$1,250", pos: false },
          { label: "Wants", val: "$750", pos: false },
          { label: "Saved", val: "$500", pos: true }
        ],
        txTitle: "Emergency Reserve Deposit",
        txSub: "Savings Pool (20%) · Automatic",
        txAmount: "+$500",
        txIsPositive: true,
        tx2Title: "Monthly Fiber & Utilities",
        tx2Sub: "Needs Pool (50%) · Auto-Logged",
        tx2Amount: "-$115",
        tx2IsPositive: false,
        dockTab: "budget",
        card2Label: "Needs Pool Usage",
        card2Value: "62% Spent",
        card2Sub: "Groceries & utilities on track",
        chartLine: "M0,54 Q55,44 105,34 T175,28 T220,20",
        chartArea: "M0,54 Q55,44 105,34 T175,28 T220,20 L220,72 L0,72 Z",
        chartDotX: 135,
        chartDotY: 31,
        breakdown: [
          { label: "Needs Utilized", val: "62%", scale: 0.62 },
          { label: "Wants Utilized", val: "41%", scale: 0.41 },
          { label: "Savings Locked", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_03.png"
      },
      rapid: {
        cardLabel: "Local SQLite Transaction",
        amount: "-$12",
        amountSub: "Built-in Math: 7 + 5",
        badgeText: "Saved Local",
        badgeClass: "badge-fast",
        meterScale: 0.18,
        meterGradient: "var(--oled-orange)",
        stats: [
          { label: "Storage", val: "SQLite", pos: true },
          { label: "Vault", val: "Receipt", pos: false },
          { label: "Mode", val: "Offline", pos: false }
        ],
        txTitle: "Coffee & Pastry",
        txSub: "Food & Dining · Photo Receipt Vault",
        txAmount: "-$12",
        txIsPositive: false,
        tx2Title: "Metro Transit Pass",
        tx2Sub: "Transport · Inline Calc",
        tx2Amount: "-$25",
        tx2IsPositive: false,
        dockTab: "tx",
        card2Label: "Local Storage Engine",
        card2Value: "Drift SQLite",
        card2Sub: "Written on device · No server wait",
        chartLine: "M0,48 Q45,52 95,40 T165,30 T220,18",
        chartArea: "M0,48 Q45,52 95,40 T165,30 T220,18 L220,72 L0,72 Z",
        chartDotX: 110,
        chartDotY: 38,
        breakdown: [
          { label: "SQLite Commit", val: "Local", scale: 0.92 },
          { label: "Keystore Lock", val: "Active", scale: 1.0 },
          { label: "Cloud Queue", val: "0 Pending", scale: 0.12 }
        ],
        mascotAvatar: "images/chibi/chibi_04.png"
      },
      debt: {
        cardLabel: "Active Receivables & Debts",
        amount: "$320",
        amountSub: "3 settled · 1 pending due in 4 days",
        badgeText: "Due Alert",
        badgeClass: "badge-due",
        meterScale: 0.75,
        meterGradient: "var(--oled-magenta)",
        stats: [
          { label: "Settled", val: "3 / 4", pos: true },
          { label: "Next Due", val: "4 Days", pos: false },
          { label: "Owed", val: "$85", pos: true }
        ],
        txTitle: "Dinner Party Split (Sarah)",
        txSub: "Custom Split Bill · Pending Due",
        txAmount: "+$85",
        txIsPositive: true,
        tx2Title: "Studio Gear Installment",
        tx2Sub: "Auto-Payoff · Settled",
        tx2Amount: "-$120",
        tx2IsPositive: false,
        dockTab: "goals",
        card2Label: "Payoff Countdown",
        card2Value: "4 Days Left",
        card2Sub: "Local due reminder set",
        chartLine: "M0,62 Q50,52 100,38 T170,22 T220,12",
        chartArea: "M0,62 Q50,52 100,38 T170,22 T220,12 L220,72 L0,72 Z",
        chartDotX: 195,
        chartDotY: 16,
        breakdown: [
          { label: "Sarah Split", val: "75%", scale: 0.75 },
          { label: "Alex Split", val: "100%", scale: 1.0 },
          { label: "Team Lunch", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_08.png"
      }
    },
    id: {
      pulse: {
        cardLabel: "Kuota Aman Harian Aktif",
        amount: "$42",
        amountSub: "/ hari aman dibelanjakan",
        badgeText: "Laju Aman",
        badgeClass: "badge-safe",
        meterScale: 0.38,
        meterGradient: "var(--oled-emerald)",
        stats: [
          { label: "Tersisa", val: "$1,250", pos: false },
          { label: "Siklus", val: "18 Hari", pos: false },
          { label: "Buffer", val: "+14,2%", pos: true }
        ],
        txTitle: "Gaji Utama (Arus Masuk)",
        txSub: "Transfer Masuk · Hari Ini",
        txAmount: "+$2,500",
        txIsPositive: true,
        tx2Title: "Kopi Susu Pagi",
        tx2Sub: "Pos Keinginan · 08:24",
        tx2Amount: "-$6",
        tx2IsPositive: false,
        dockTab: "home",
        card2Label: "Kecepatan Aman Bulanan",
        card2Value: "62% Tersisa",
        card2Sub: "Momentum surplus stabil",
        chartLine: "M0,58 Q40,48 80,36 T160,26 T220,14",
        chartArea: "M0,58 Q40,48 80,36 T160,26 T220,14 L220,72 L0,72 Z",
        chartDotX: 165,
        chartDotY: 25,
        breakdown: [
          { label: "Pos Kebutuhan", val: "50%", scale: 0.5 },
          { label: "Pos Keinginan", val: "30%", scale: 0.3 },
          { label: "Cadangan Tabungan", val: "20%", scale: 0.2 }
        ],
        mascotAvatar: "images/chibi/chibi_01.png"
      },
      pools: {
        cardLabel: "Alokasi Pos Bulanan",
        amount: "$2,500",
        amountSub: "Kebutuhan (50%) · Keinginan (30%) · Tabungan (20%)",
        badgeText: "50/30/20",
        badgeClass: "badge-pools",
        meterScale: 0.5,
        meterGradient: "var(--oled-cyan)",
        stats: [
          { label: "Kebutuhan", val: "$1,250", pos: false },
          { label: "Keinginan", val: "$750", pos: false },
          { label: "Tabungan", val: "$500", pos: true }
        ],
        txTitle: "Setoran Dana Darurat",
        txSub: "Pos Tabungan (20%) · Otomatis",
        txAmount: "+$500",
        txIsPositive: true,
        tx2Title: "Internet & Utilitas Bulanan",
        tx2Sub: "Pos Kebutuhan (50%) · Otomatis",
        tx2Amount: "-$115",
        tx2IsPositive: false,
        dockTab: "budget",
        card2Label: "Pemakaian Pos Kebutuhan",
        card2Value: "62% Terpakai",
        card2Sub: "Belanja & tagihan terkendali",
        chartLine: "M0,54 Q55,44 105,34 T175,28 T220,20",
        chartArea: "M0,54 Q55,44 105,34 T175,28 T220,20 L220,72 L0,72 Z",
        chartDotX: 135,
        chartDotY: 31,
        breakdown: [
          { label: "Kebutuhan Terpakai", val: "62%", scale: 0.62 },
          { label: "Keinginan Terpakai", val: "41%", scale: 0.41 },
          { label: "Tabungan Terkunci", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_03.png"
      },
      rapid: {
        cardLabel: "Transaksi SQLite Lokal",
        amount: "-$12",
        amountSub: "Hitung Langsung: 7 + 5",
        badgeText: "Tersimpan",
        badgeClass: "badge-fast",
        meterScale: 0.18,
        meterGradient: "var(--oled-orange)",
        stats: [
          { label: "Simpan", val: "SQLite", pos: true },
          { label: "Struk", val: "Lokal", pos: false },
          { label: "Mode", val: "Offline", pos: false }
        ],
        txTitle: "Kopi & Roti Pagi",
        txSub: "Makan & Minum · Foto Struk",
        txAmount: "-$12",
        txIsPositive: false,
        tx2Title: "Tiket Transportasi",
        tx2Sub: "Transportasi · Kalkulator",
        tx2Amount: "-$25",
        tx2IsPositive: false,
        dockTab: "tx",
        card2Label: "Mesin Penyimpanan Lokal",
        card2Value: "Drift SQLite",
        card2Sub: "Tersimpan di perangkat · Tanpa tunggu server",
        chartLine: "M0,48 Q45,52 95,40 T165,30 T220,18",
        chartArea: "M0,48 Q45,52 95,40 T165,30 T220,18 L220,72 L0,72 Z",
        chartDotX: 110,
        chartDotY: 38,
        breakdown: [
          { label: "Commit SQLite", val: "Lokal", scale: 0.92 },
          { label: "Kunci Keystore", val: "Aktif", scale: 1.0 },
          { label: "Antrean Cloud", val: "0 Pending", scale: 0.12 }
        ],
        mascotAvatar: "images/chibi/chibi_04.png"
      },
      debt: {
        cardLabel: "Piutang & Tagihan Aktif",
        amount: "$320",
        amountSub: "3 lunas · 1 jatuh tempo 4 hari lagi",
        badgeText: "Pengingat",
        badgeClass: "badge-due",
        meterScale: 0.75,
        meterGradient: "var(--oled-magenta)",
        stats: [
          { label: "Lunas", val: "3 / 4", pos: true },
          { label: "Tempo", val: "4 Hari", pos: false },
          { label: "Piutang", val: "$85", pos: true }
        ],
        txTitle: "Patungan Makan Malam (Sarah)",
        txSub: "Split Bill Kustom · Menunggu",
        txAmount: "+$85",
        txIsPositive: true,
        tx2Title: "Cicilan Perangkat Kerja",
        tx2Sub: "Bayar Otomatis · Lunas",
        tx2Amount: "-$120",
        tx2IsPositive: false,
        dockTab: "goals",
        card2Label: "Hitung Mundur Pelunasan",
        card2Value: "4 Hari Lagi",
        card2Sub: "Pengingat lokal aktif",
        chartLine: "M0,62 Q50,52 100,38 T170,22 T220,12",
        chartArea: "M0,62 Q50,52 100,38 T170,22 T220,12 L220,72 L0,72 Z",
        chartDotX: 195,
        chartDotY: 16,
        breakdown: [
          { label: "Patungan Sarah", val: "75%", scale: 0.75 },
          { label: "Patungan Alex", val: "100%", scale: 1.0 },
          { label: "Makan Tim", val: "100%", scale: 1.0 }
        ],
        mascotAvatar: "images/chibi/chibi_08.png"
      }
    }
  }
};

const CALIBRATOR_DATA = {
  IDR: [
    {
      tick: "3M",
      income: 3000000,
      daily: 50000,
      needs: 1500000,
      savings: 600000,
      hintEn: "Lean monthly budget. Rp 50.000/day keeps daily spending steady through the cycle.",
      hintId: "Anggaran bulanan ramping. Rp 50.000/hari menjaga pengeluaran harian tetap terkendali."
    },
    {
      tick: "5M",
      income: 5000000,
      daily: 85000,
      needs: 2500000,
      savings: 1000000,
      hintEn: "Balanced baseline. 50% covers core needs while setting aside Rp 1.000.000 in savings every month.",
      hintId: "Dasar yang seimbang. 50% menjaga kebutuhan pokok sambil menyisihkan Rp 1.000.000 tabungan per bulan."
    },
    {
      tick: "8.5M",
      income: 8500000,
      daily: 145000,
      needs: 4250000,
      savings: 1700000,
      hintEn: "Balanced 50/30/20 baseline. A daily limit of Rp 145.000/day keeps spending steady through month-end.",
      hintId: "Patokan 50/30/20 seimbang. Batas aman Rp 145.000/hari menjaga pengeluaran tetap stabil hingga akhir bulan."
    },
    {
      tick: "12.5M",
      income: 12500000,
      daily: 215000,
      needs: 6250000,
      savings: 2500000,
      hintEn: "Higher savings reserve. Rp 2.500.000 goes into your 20% savings pool each month.",
      hintId: "Cadangan tabungan lebih besar. Rp 2.500.000 masuk ke pos tabungan 20% setiap bulan."
    },
    {
      tick: "18M",
      income: 18000000,
      daily: 310000,
      needs: 9000000,
      savings: 3600000,
      hintEn: "Wide discretionary buffer. Daily wants stay paced without cutting into long-term reserves.",
      hintId: "Ruang fleksibel lebih lega. Pengeluaran keinginan tetap terjaga tanpa mengganggu cadangan jangka panjang."
    },
    {
      tick: "25M",
      income: 25000000,
      daily: 430000,
      needs: 12500000,
      savings: 5000000,
      hintEn: "High-reserve allocation. Rp 5.000.000 per month is reserved offline inside your savings pool.",
      hintId: "Alokasi cadangan tinggi. Rp 5.000.000 per bulan disisihkan secara offline di pos tabungan."
    }
  ],
  USD: [
    {
      tick: "$1K",
      income: 1000,
      daily: 16,
      needs: 500,
      savings: 200,
      hintEn: "Lean monthly budget. $16/day keeps daily spending steady through the cycle.",
      hintId: "Anggaran bulanan ramping. $16/hari menjaga pengeluaran harian tetap terkendali."
    },
    {
      tick: "$1.8K",
      income: 1800,
      daily: 30,
      needs: 900,
      savings: 360,
      hintEn: "Balanced baseline. 50% covers core needs while setting aside $360 in savings every month.",
      hintId: "Dasar yang seimbang. 50% menjaga kebutuhan pokok sambil menyisihkan $360 setiap bulan."
    },
    {
      tick: "$2.5K",
      income: 2500,
      daily: 42,
      needs: 1250,
      savings: 500,
      hintEn: "Balanced 50/30/20 baseline. A daily limit of $42/day keeps spending steady through month-end.",
      hintId: "Patokan 50/30/20 seimbang. Batas aman $42/hari menjaga pengeluaran tetap stabil hingga akhir bulan."
    },
    {
      tick: "$4K",
      income: 4000,
      daily: 66,
      needs: 2000,
      savings: 800,
      hintEn: "Higher savings reserve. $800 goes into your 20% savings pool each month.",
      hintId: "Cadangan tabungan lebih besar. $800 masuk ke pos tabungan 20% setiap bulan."
    },
    {
      tick: "$6.5K",
      income: 6500,
      daily: 108,
      needs: 3250,
      savings: 1300,
      hintEn: "Wide discretionary buffer. Daily wants stay paced without cutting into long-term reserves.",
      hintId: "Ruang fleksibel lebih lega. Pengeluaran keinginan tetap terjaga tanpa mengganggu cadangan jangka panjang."
    },
    {
      tick: "$10K",
      income: 10000,
      daily: 165,
      needs: 5000,
      savings: 2000,
      hintEn: "High-reserve allocation. $2,000 per month is reserved offline inside your savings pool.",
      hintId: "Alokasi cadangan tinggi. $2,000 per bulan disisihkan secara offline di pos tabungan."
    }
  ]
};

function formatCurrencyAmount(val, currency) {
  if (currency === "USD") {
    return "$" + val.toLocaleString("en-US");
  }
  return "Rp " + val.toLocaleString("id-ID");
}

function setButtonLabel(button, text) {
  if (!button) return;
  const labelSpan = button.querySelector("span:not(.btn-shimmer)");
  if (labelSpan) {
    labelSpan.textContent = text;
  }
}

function parseSemVer(v) {
  if (!v) return [0, 0, 0];
  const clean = v.toString().replace(/^v/i, "").split("-")[0];
  return clean.split(".").map(n => parseInt(n, 10) || 0);
}

function isVersionGreater(v1, v2) {
  const p1 = parseSemVer(v1);
  const p2 = parseSemVer(v2);
  for (let i = 0; i < Math.max(p1.length, p2.length); i++) {
    const num1 = p1[i] || 0;
    const num2 = p2[i] || 0;
    if (num1 > num2) return true;
    if (num1 < num2) return false;
  }
  return false;
}

let resolvedRemoteTag = null;

function syncDownloadLabels() {
  const verText = resolvedRemoteTag || `v${APP_VERSION}`;
  const labelWord = activeLang === "id" ? "Unduh APK" : "Download APK";

  document.querySelectorAll(".app-version-tag").forEach(el => {
    el.textContent = verText;
  });

  const heroDownloadBtn = document.getElementById("hero-download-btn");
  if (heroDownloadBtn) {
    setButtonLabel(heroDownloadBtn, `${labelWord} (${verText})`);
  }

  const ctaDownloadBtn = document.getElementById("cta-download-btn");
  if (ctaDownloadBtn) {
    setButtonLabel(ctaDownloadBtn, `${labelWord} (${verText})`);
  }
}

function fetchLatestReleaseVersion() {
  const directApkUrl = `https://github.com/${REPO_NAME}/releases/latest/download/Wall_o_Pay.apk`;
  syncDownloadLabels();

  fetch(`https://api.github.com/repos/${REPO_NAME}/releases/latest`)
    .then(res => {
      if (!res.ok) throw new Error("GitHub API offline or rate-limited");
      return res.json();
    })
    .then(data => {
      if (data.tag_name) {
        const tag = data.tag_name;
        if (isVersionGreater(tag, APP_VERSION)) {
          resolvedRemoteTag = tag.startsWith("v") ? tag : `v${tag}`;
        }
        syncDownloadLabels();

        const apkAsset =
          data.assets?.find(a => a.name === "Wall_o_Pay.apk") ||
          data.assets?.find(a => a.name.endsWith("_arm64-v8a.apk")) ||
          data.assets?.find(a => a.name.endsWith(".apk"));
        const downloadUrl = apkAsset ? apkAsset.browser_download_url : directApkUrl;
        document.querySelectorAll(".apk-download-btn").forEach(link => {
          link.href = downloadUrl;
        });
      }
    })
    .catch(() => {
      document.querySelectorAll(".apk-download-btn").forEach(link => {
        link.href = directApkUrl;
      });
    });
}

function updateMockupGreeting() {
  const now = new Date();
  const timeString = `${String(now.getHours()).padStart(2, "0")}:${String(now.getMinutes()).padStart(2, "0")}`;

  const timeEl = document.getElementById("phone-time-display");
  if (timeEl) timeEl.textContent = timeString;

  const timeBEl = document.getElementById("phone-b-time-display");
  if (timeBEl) timeBEl.textContent = timeString;

  const greetEl = document.getElementById("phone-greet-display");
  if (greetEl) {
    const hour = now.getHours();
    if (activeLang === "id") {
      if (hour >= 5 && hour < 11) greetEl.textContent = "Selamat pagi,";
      else if (hour >= 11 && hour < 15) greetEl.textContent = "Selamat siang,";
      else if (hour >= 15 && hour < 18) greetEl.textContent = "Selamat sore,";
      else greetEl.textContent = "Selamat malam,";
    } else {
      if (hour < 12) greetEl.textContent = "Good morning,";
      else if (hour < 17) greetEl.textContent = "Good afternoon,";
      else greetEl.textContent = "Good evening,";
    }
  }
}

function triggerMorph(el, className = "phone-morph-in") {
  if (!el) return;
  el.classList.remove(className);
  void el.offsetWidth;
  el.classList.add(className);
}

function renderPhoneMockups(animate = false) {
  const langSet = MODE_DATA[activeCurrency]?.[activeLang] || MODE_DATA.IDR.en;
  const data = langSet[activeMode];
  if (!data) return;

  const labelEl = document.getElementById("mockup-card-label");
  if (labelEl) labelEl.textContent = data.cardLabel;

  const amtEl = document.getElementById("mockup-amount-val");
  if (amtEl) amtEl.textContent = data.amount;

  const subEl = document.getElementById("mockup-amount-sub");
  if (subEl) subEl.textContent = data.amountSub;

  const badgeEl = document.getElementById("mockup-mode-badge");
  if (badgeEl) {
    badgeEl.textContent = data.badgeText;
    badgeEl.className = `mock-safe-badge ${data.badgeClass}`;
  }

  const meterFill = document.getElementById("mockup-meter-fill");
  if (meterFill) {
    meterFill.style.transform = `scaleX(${data.meterScale})`;
    meterFill.style.background = data.meterGradient;
  }

  const MODE_RING_PCT = { pulse: 62, pools: 50, rapid: 82, debt: 75 };
  const ringPct = MODE_RING_PCT[activeMode] ?? 62;
  const ringProgress = document.getElementById("mockup-ring-progress");
  const ringPctEl = document.getElementById("mockup-ring-pct");
  if (ringProgress) {
    const circumference = 157.08;
    ringProgress.style.strokeDashoffset = (circumference * (1 - ringPct / 100)).toFixed(2);
    ringProgress.style.stroke = data.meterGradient;
  }
  if (ringPctEl) {
    animateRingPercent(ringPctEl, ringPct, animate);
  }

  const widgetRing = document.getElementById("widget-dial-ring");
  if (widgetRing) {
    const widgetCirc = 251.2;
    widgetRing.style.strokeDashoffset = (widgetCirc * (1 - ringPct / 100)).toFixed(2);
  }

  data.stats.forEach((st, idx) => {
    const sLabel = document.getElementById(`mockup-stat${idx + 1}-label`);
    const sVal = document.getElementById(`mockup-stat${idx + 1}-val`);
    if (sLabel) sLabel.textContent = st.label;
    if (sVal) {
      sVal.textContent = st.val;
      sVal.className = `mini-stat-val${st.pos ? " pos" : ""}`;
    }
  });

  const txTitleEl = document.getElementById("mockup-tx-title");
  if (txTitleEl) txTitleEl.textContent = data.txTitle;

  const txSubEl = document.getElementById("mockup-tx-sub");
  if (txSubEl) txSubEl.textContent = data.txSub;

  const txValEl = document.getElementById("mockup-tx-val");
  if (txValEl) {
    txValEl.textContent = data.txAmount;
    txValEl.className = `tx-val ${data.txIsPositive ? "pos" : "neg"}`;
  }

  const tx2TitleEl = document.getElementById("mockup-tx2-title");
  if (tx2TitleEl) tx2TitleEl.textContent = data.tx2Title;

  const tx2SubEl = document.getElementById("mockup-tx2-sub");
  if (tx2SubEl) tx2SubEl.textContent = data.tx2Sub;

  const tx2ValEl = document.getElementById("mockup-tx2-val");
  if (tx2ValEl) {
    tx2ValEl.textContent = data.tx2Amount;
    tx2ValEl.className = `tx-val ${data.tx2IsPositive ? "pos" : "neg"}`;
  }

  document.querySelectorAll("#mockup-bottom-dock .dock-item").forEach(item => {
    item.classList.toggle("active", item.getAttribute("data-dock") === data.dockTab);
  });

  const avatarImg = document.getElementById("phone-avatar-img");
  if (avatarImg && data.mascotAvatar) {
    avatarImg.src = data.mascotAvatar;
    if (animate) {
      avatarImg.classList.remove("pop");
      void avatarImg.offsetWidth;
      avatarImg.classList.add("pop");
      setTimeout(() => avatarImg.classList.remove("pop"), 260);
    }
  }

  const card2Label = document.getElementById("mockup-b-label");
  if (card2Label) card2Label.textContent = data.card2Label;

  const card2Val = document.getElementById("mockup-b-value");
  if (card2Val) card2Val.textContent = data.card2Value;

  const card2Sub = document.getElementById("mockup-b-sub");
  if (card2Sub) card2Sub.textContent = data.card2Sub;

  const chartLine = document.getElementById("mockup-chart-line");
  if (chartLine) chartLine.setAttribute("d", data.chartLine);

  const chartArea = document.getElementById("mockup-chart-area");
  if (chartArea) chartArea.setAttribute("d", data.chartArea);

  const chartDot = document.getElementById("mockup-chart-dot");
  if (chartDot) {
    chartDot.setAttribute("cx", data.chartDotX);
    chartDot.setAttribute("cy", data.chartDotY);
  }

  const chartHalo = document.getElementById("mockup-chart-halo");
  if (chartHalo) {
    chartHalo.setAttribute("cx", data.chartDotX);
    chartHalo.setAttribute("cy", data.chartDotY);
  }

  data.breakdown.forEach((bd, idx) => {
    const bLabel = document.getElementById(`mockup-bd${idx + 1}-label`);
    const bVal = document.getElementById(`mockup-bd${idx + 1}-val`);
    const bBar = document.getElementById(`mockup-bd${idx + 1}-bar`);
    if (bLabel) bLabel.textContent = bd.label;
    if (bVal) bVal.textContent = bd.val;
    if (bBar) bBar.style.transform = `scaleX(${bd.scale})`;
  });

  if (animate) {
    triggerMorph(document.getElementById("mockup-phone-a-card"));
    triggerMorph(document.getElementById("mockup-tx-list"));
    triggerMorph(document.getElementById("mockup-phone-b-card"));
    triggerMorph(document.getElementById("mockup-breakdown-card"));
  }
}

function renderWidgetsCurrency() {
  const dialVal = document.getElementById("widget-dial-val");
  const dialSub = document.getElementById("widget-dial-sub");
  const log1 = document.getElementById("widget-log-val-1");
  const log2 = document.getElementById("widget-log-val-2");

  if (dialSub) {
    dialSub.textContent = activeLang === "id" ? "Aman hari ini" : "Safe today";
  }

  if (activeCurrency === "USD") {
    if (dialVal) dialVal.textContent = "$42";
    if (log1) log1.textContent = "-$6";
    if (log2) log2.textContent = "-$48";
  } else {
    if (dialVal) dialVal.textContent = activeLang === "id" ? "Rp 145rb" : "Rp 145K";
    if (log1) log1.textContent = "-Rp 28.000";
    if (log2) log2.textContent = "-Rp 185.000";
  }
}

const calibratorAnimState = {
  income: 8500000,
  daily: 145000,
  needs: 4250000,
  savings: 1700000,
  rafId: null
};

function renderCalibratorValues(vals, moSuffix, daySuffix, readout, dailyQuotaEl, needsEl, savingsEl) {
  if (readout) {
    readout.textContent = `${formatCurrencyAmount(Math.round(vals.income), activeCurrency)} ${moSuffix}`;
  }
  if (dailyQuotaEl) {
    dailyQuotaEl.innerHTML = `${formatCurrencyAmount(Math.round(vals.daily), activeCurrency)} <small>${daySuffix}</small>`;
  }
  if (needsEl) {
    needsEl.textContent = formatCurrencyAmount(Math.round(vals.needs), activeCurrency);
  }
  if (savingsEl) {
    savingsEl.textContent = formatCurrencyAmount(Math.round(vals.savings), activeCurrency);
  }
}

function renderCalibrator(idx, animate = false) {
  activeCalibratorStep = idx;
  const tiers = CALIBRATOR_DATA[activeCurrency] || CALIBRATOR_DATA.IDR;
  const tier = tiers[idx];
  if (!tier) return;

  const slider = document.getElementById("income-scrubber-range");
  const readout = document.getElementById("calibrator-income-readout");
  const dailyQuotaEl = document.getElementById("calibrator-daily-quota");
  const needsEl = document.getElementById("calibrator-needs-amount");
  const savingsEl = document.getElementById("calibrator-savings-amount");
  const hintEl = document.getElementById("calibrator-hint-text");
  const ticks = document.querySelectorAll(".scrubber-ticks-row .tick");

  if (slider) slider.value = idx;

  const moSuffix = activeLang === "id" ? "/ bln" : "/ mo";
  const daySuffix = activeLang === "id" ? "/ hari aman" : "/ day safe";

  if (hintEl) {
    hintEl.textContent = activeLang === "id" ? tier.hintId : tier.hintEn;
  }

  ticks.forEach((t, i) => {
    if (tiers[i]) t.textContent = tiers[i].tick;
    const stepVal = parseInt(t.getAttribute("data-step"), 10);
    t.classList.toggle("active", stepVal === idx);
  });

  if (calibratorAnimState.rafId) {
    cancelAnimationFrame(calibratorAnimState.rafId);
    calibratorAnimState.rafId = null;
  }

  const reducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const currencySwitched = Math.abs(calibratorAnimState.income - tier.income) > tier.income * 25;

  if (!animate || reducedMotion || currencySwitched) {
    calibratorAnimState.income = tier.income;
    calibratorAnimState.daily = tier.daily;
    calibratorAnimState.needs = tier.needs;
    calibratorAnimState.savings = tier.savings;
    renderCalibratorValues(tier, moSuffix, daySuffix, readout, dailyQuotaEl, needsEl, savingsEl);
    return;
  }

  const start = {
    income: calibratorAnimState.income,
    daily: calibratorAnimState.daily,
    needs: calibratorAnimState.needs,
    savings: calibratorAnimState.savings
  };
  const startTime = performance.now();
  const duration = 220;

  const step = now => {
    const t = Math.min(1, (now - startTime) / duration);
    const eased = 1 - Math.pow(1 - t, 3);
    const current = {
      income: start.income + (tier.income - start.income) * eased,
      daily: start.daily + (tier.daily - start.daily) * eased,
      needs: start.needs + (tier.needs - start.needs) * eased,
      savings: start.savings + (tier.savings - start.savings) * eased
    };
    calibratorAnimState.income = current.income;
    calibratorAnimState.daily = current.daily;
    calibratorAnimState.needs = current.needs;
    calibratorAnimState.savings = current.savings;
    renderCalibratorValues(current, moSuffix, daySuffix, readout, dailyQuotaEl, needsEl, savingsEl);

    if (t < 1) {
      calibratorAnimState.rafId = requestAnimationFrame(step);
    } else {
      calibratorAnimState.rafId = null;
    }
  };

  calibratorAnimState.rafId = requestAnimationFrame(step);
}

function applyLanguage(lang, persist = true) {
  activeLang = lang === "id" ? "id" : "en";
  document.documentElement.lang = activeLang;

  if (persist) {
    try {
      localStorage.setItem("wop_lang", activeLang);
    } catch (_) {}
  }

  const dict = I18N[activeLang];
  document.querySelectorAll("[data-i18n]").forEach(el => {
    const key = el.getAttribute("data-i18n");
    if (dict[key] !== undefined) {
      el.textContent = dict[key];
    }
  });
  document.querySelectorAll("[data-i18n-html]").forEach(el => {
    const key = el.getAttribute("data-i18n-html");
    if (dict[key] !== undefined) {
      el.innerHTML = dict[key];
    }
  });

  document.querySelectorAll(".lang-btn").forEach(btn => {
    const isMatch = btn.getAttribute("data-lang") === activeLang;
    btn.classList.toggle("active", isMatch);
    btn.setAttribute("aria-pressed", isMatch ? "true" : "false");
  });

  syncDownloadLabels();
  updateMockupGreeting();
  renderPhoneMockups(false);
  renderWidgetsCurrency();
  renderCalibrator(activeCalibratorStep, false);
}

function applyCurrency(currency, animate = true) {
  activeCurrency = currency === "USD" ? "USD" : "IDR";
  document.querySelectorAll(".currency-btn").forEach(btn => {
    const isMatch = btn.getAttribute("data-currency") === activeCurrency;
    btn.classList.toggle("active", isMatch);
    btn.setAttribute("aria-pressed", isMatch ? "true" : "false");
  });

  renderPhoneMockups(animate);
  renderWidgetsCurrency();
  renderCalibrator(activeCalibratorStep, animate);
}

function setupLanguageSwitcher() {
  let savedLang = "en";
  try {
    const stored = localStorage.getItem("wop_lang");
    if (stored === "id" || stored === "en") savedLang = stored;
  } catch (_) {}

  document.querySelectorAll(".lang-btn").forEach(btn => {
    btn.addEventListener("click", () => {
      const nextLang = btn.getAttribute("data-lang");
      if (nextLang !== activeLang) {
        applyLanguage(nextLang, true);
      }
    });
  });

  applyLanguage(savedLang, false);
}

function setupCurrencySwitcher() {
  document.querySelectorAll(".currency-btn").forEach(btn => {
    btn.addEventListener("click", () => {
      const nextCur = btn.getAttribute("data-currency");
      if (nextCur !== activeCurrency) {
        applyCurrency(nextCur, true);
      }
    });
  });
}

let ringPctAnimFrame = null;
let lastRenderedRingPct = 62;

function prefersReducedMotion() {
  return Boolean(
    window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches
  );
}

function animateRingPercent(el, targetPct, animate) {
  if (!el) return;
  if (ringPctAnimFrame) {
    cancelAnimationFrame(ringPctAnimFrame);
    ringPctAnimFrame = null;
  }
  if (!animate || prefersReducedMotion()) {
    lastRenderedRingPct = targetPct;
    el.textContent = `${targetPct}%`;
    return;
  }
  const startPct = lastRenderedRingPct;
  const startTime = performance.now();
  const duration = 560;
  const tick = now => {
    const t = Math.min(1, (now - startTime) / duration);
    const eased = 1 - Math.pow(1 - t, 3);
    const val = Math.round(startPct + (targetPct - startPct) * eased);
    el.textContent = `${val}%`;
    if (t < 1) {
      ringPctAnimFrame = requestAnimationFrame(tick);
    } else {
      lastRenderedRingPct = targetPct;
      ringPctAnimFrame = null;
    }
  };
  ringPctAnimFrame = requestAnimationFrame(tick);
}

function selectCashflowMode(modeKey, animate = true) {
  if (!modeKey) return;
  activeMode = modeKey;
  document.querySelectorAll(".route-pill").forEach(p => {
    const isMatch = p.getAttribute("data-mode") === modeKey;
    p.classList.toggle("active", isMatch);
    p.setAttribute("aria-selected", isMatch ? "true" : "false");
  });
  renderPhoneMockups(animate);
}

function setupCashflowSwitcher() {
  const pills = document.querySelectorAll(".route-pill");
  if (!pills.length) return;

  pills.forEach(pill => {
    pill.addEventListener("click", () => {
      selectCashflowMode(pill.getAttribute("data-mode"), true);
    });
  });

  document.querySelectorAll("#mockup-bottom-dock .dock-item[data-mode-target]").forEach(btn => {
    btn.addEventListener("click", () => {
      selectCashflowMode(btn.getAttribute("data-mode-target"), true);
    });
  });
}

function setupPulseCalibrator() {
  const slider = document.getElementById("income-scrubber-range");
  if (!slider) return;

  const ticks = document.querySelectorAll(".scrubber-ticks-row .tick");

  slider.addEventListener("input", e => {
    renderCalibrator(parseInt(e.target.value, 10), true);
  });

  ticks.forEach(t => {
    t.addEventListener("click", () => {
      renderCalibrator(parseInt(t.getAttribute("data-step"), 10), true);
    });
  });

  renderCalibrator(2, false);
}

function setupActiveNav() {
  const navLinks = Array.from(document.querySelectorAll(".nav-list a.nav-link"));
  const header = document.getElementById("site-header");
  const navTargets = navLinks
    .map(link => {
      const href = link.getAttribute("href") || "";
      const id = href.startsWith("#") ? href.slice(1) : "";
      const el = id ? document.getElementById(id) : null;
      return el ? { id, el, link } : null;
    })
    .filter(Boolean);

  if (!navTargets.length) return;

  const setActiveId = activeId => {
    navTargets.forEach(({ id, link }) => {
      const isMatch = id === activeId;
      link.classList.toggle("on", isMatch);
      if (isMatch) {
        link.setAttribute("aria-current", "location");
      } else {
        link.removeAttribute("aria-current");
      }
    });
  };

  const onScroll = () => {
    const scrollY = window.scrollY;
    if (header) {
      header.classList.toggle("scrolled", scrollY > 20);
    }

    if (scrollY < 80) {
      setActiveId("home");
      return;
    }

    const probeY = scrollY + Math.min(180, window.innerHeight * 0.28);
    let current = "home";
    navTargets.forEach(({ id, el }) => {
      const docTop = el.getBoundingClientRect().top + scrollY;
      if (probeY >= docTop) {
        current = id;
      }
    });

    const nearBottom =
      window.innerHeight + scrollY >= document.documentElement.scrollHeight - 24;
    if (nearBottom) {
      current = navTargets[navTargets.length - 1].id;
    }

    setActiveId(current);
  };

  navTargets.forEach(({ id, link }) => {
    link.addEventListener("click", () => setActiveId(id));
  });

  window.addEventListener("scroll", onScroll, { passive: true });
  window.addEventListener("resize", onScroll, { passive: true });
  onScroll();
}

function setupMobileNav() {
  const toggle = document.getElementById("mobile-toggle");
  const navList = document.querySelector(".nav-list");
  if (!toggle || !navList) return;

  const closeNav = () => {
    navList.classList.remove("active");
    toggle.setAttribute("aria-expanded", "false");
  };

  const openNav = () => {
    navList.classList.add("active");
    toggle.setAttribute("aria-expanded", "true");
  };

  toggle.addEventListener("click", () => {
    const isOpen = navList.classList.contains("active");
    if (isOpen) {
      closeNav();
    } else {
      openNav();
    }
  });

  navList.querySelectorAll("a").forEach(link => {
    link.addEventListener("click", closeNav);
  });

  document.addEventListener("keydown", e => {
    if (e.key === "Escape" && navList.classList.contains("active")) {
      closeNav();
      toggle.focus();
    }
  });
}

function applyTheme(theme, persist = true) {
  const next = theme === "daylight" ? "daylight" : "sunset";
  document.documentElement.setAttribute("data-theme", next);

  const metaScheme = document.getElementById("meta-color-scheme");
  if (metaScheme) {
    metaScheme.setAttribute("content", next === "daylight" ? "light" : "dark");
  }

  const metaTheme = document.getElementById("meta-theme-color");
  if (metaTheme) {
    metaTheme.setAttribute("content", next === "daylight" ? "#EBE5F4" : "#14092B");
  }

  const labelEl = document.getElementById("theme-toggle-label");
  if (labelEl) {
    labelEl.textContent = next === "daylight" ? "Daylight" : "Sunset";
  }

  const editionEl = document.getElementById("hero-art-edition");
  if (editionEl) {
    editionEl.textContent = next === "daylight" ? "Vice City Daylight" : "Vice City Sunset";
  }

  document.querySelectorAll(".theme-card[data-theme-choice]").forEach(card => {
    const isMatch = card.getAttribute("data-theme-choice") === next;
    card.classList.toggle("active", isMatch);
    card.setAttribute("aria-pressed", isMatch ? "true" : "false");
  });

  if (persist) {
    try {
      localStorage.setItem("wop_theme", next);
    } catch (_) {}
  }
}

function setupScrollReveals() {
  const nodes = document.querySelectorAll("[data-reveal]");
  if (!nodes.length || prefersReducedMotion() || typeof IntersectionObserver === "undefined") {
    return;
  }

  document.documentElement.classList.add("motion-ready");

  nodes.forEach(node => {
    const delay = parseInt(node.getAttribute("data-reveal-delay") || "0", 10);
    if (!Number.isNaN(delay) && delay > 0) {
      node.style.setProperty("--reveal-delay", `${delay}ms`);
    }
  });

  // Bidirectional reveal: cascades cleanly every time the user scrolls up or down into view
  const revealObserver = new IntersectionObserver(
    entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible");
        } else {
          entry.target.classList.remove("is-visible");
        }
      });
    },
    { threshold: 0.06, rootMargin: "0px 0px -12px 0px" }
  );

  nodes.forEach(node => revealObserver.observe(node));

  // Repeatable sweep for Android Widget allocation meters & radial dial
  const widgetsSection = document.getElementById("widgets");
  if (widgetsSection) {
    const meterFills = widgetsSection.querySelectorAll(".mock-meter-fill[data-target-scale]");
    const widgetDial = document.getElementById("widget-dial-ring");
    let widgetTimers = [];

    const resetWidgets = () => {
      widgetTimers.forEach(id => clearTimeout(id));
      widgetTimers = [];
      meterFills.forEach(fill => {
        fill.style.transform = "scaleX(0)";
      });
      if (widgetDial) {
        widgetDial.style.strokeDashoffset = "251.2";
      }
    };

    resetWidgets();

    const widgetObserver = new IntersectionObserver(
      entries => {
        entries.forEach(entry => {
          if (entry.isIntersecting) {
            widgetTimers.forEach(id => clearTimeout(id));
            widgetTimers = [];
            requestAnimationFrame(() => {
              meterFills.forEach((fill, idx) => {
                const target = fill.getAttribute("data-target-scale") || "0.5";
                widgetTimers.push(
                  setTimeout(() => {
                    fill.style.transform = `scaleX(${target})`;
                  }, 120 + idx * 90)
                );
              });
              if (widgetDial) {
                widgetTimers.push(
                  setTimeout(() => {
                    widgetDial.style.strokeDashoffset = "65";
                  }, 140)
                );
              }
            });
          } else {
            resetWidgets();
          }
        });
      },
      { threshold: 0.12 }
    );
    widgetObserver.observe(widgetsSection);
  }

  // Repeatable sweep for Interactive Phone Mockup meters & radial ring on scroll re-entry
  const interactiveSection = document.getElementById("interactive");
  if (interactiveSection) {
    let interactiveRevealedOnce = false;
    const phoneObserver = new IntersectionObserver(
      entries => {
        entries.forEach(entry => {
          if (entry.isIntersecting) {
            if (interactiveRevealedOnce) {
              renderPhoneMockups(true);
            }
            interactiveRevealedOnce = true;
          } else if (interactiveRevealedOnce) {
            const ring = document.getElementById("mockup-ring-progress");
            const meter = document.getElementById("mockup-meter-fill");
            if (ring) ring.style.strokeDashoffset = "157.08";
            if (meter) meter.style.transform = "scaleX(0)";
            document.querySelectorAll("#mockup-breakdown-card .mock-meter-fill").forEach(bar => {
              bar.style.transform = "scaleX(0)";
            });
          }
        });
      },
      { threshold: 0.12 }
    );
    phoneObserver.observe(interactiveSection);
  }
}

function setupTactilePress() {
  if (prefersReducedMotion()) return;

  const TACTILE_SELECTOR = [
    ".scrubber-ticks-row .tick",
    ".dock-item",
    ".currency-btn",
    ".lang-btn",
    ".theme-toggle-btn",
    ".btn",
    ".route-pill",
    ".phone-tx-tile",
    ".theme-card",
    ".feature-item",
    ".telemetry-item",
    ".faq-item",
    ".widget-card",
    ".bento-card"
  ].join(", ");

  let activeEl = null;
  let startX = 0;
  let startY = 0;

  const release = () => {
    if (activeEl) {
      activeEl.classList.remove("is-pressing");
      activeEl = null;
    }
  };

  document.addEventListener("pointerdown", e => {
    if (e.button !== undefined && e.button !== 0 && e.pointerType === "mouse") return;
    const rawTarget = e.target;
    if (!(rawTarget instanceof Element)) return;
    if (rawTarget.closest("input, textarea, select")) return;

    const el = rawTarget.closest(TACTILE_SELECTOR);
    if (!el) return;
    release();
    activeEl = el;
    startX = e.clientX;
    startY = e.clientY;
    activeEl.classList.add("is-pressing");
  }, { passive: true });

  document.addEventListener("pointermove", e => {
    if (!activeEl) return;
    const dx = e.clientX - startX;
    const dy = e.clientY - startY;
    if (dx * dx + dy * dy > 100) {
      release();
    }
  }, { passive: true });

  document.addEventListener("pointerup", release, { passive: true });
  document.addEventListener("pointercancel", release, { passive: true });
  window.addEventListener("blur", release);
}

function setupThemeSwitcher() {
  let savedTheme = "sunset";
  try {
    const stored = localStorage.getItem("wop_theme");
    if (stored === "daylight" || stored === "sunset") savedTheme = stored;
  } catch (_) {}

  const toggleBtn = document.getElementById("theme-toggle");
  if (toggleBtn) {
    toggleBtn.addEventListener("click", () => {
      const current = document.documentElement.getAttribute("data-theme") === "daylight" ? "daylight" : "sunset";
      applyTheme(current === "daylight" ? "sunset" : "daylight", true);
    });
  }

  document.querySelectorAll(".theme-card[data-theme-choice]").forEach(card => {
    card.addEventListener("click", () => {
      const choice = card.getAttribute("data-theme-choice");
      if (choice) applyTheme(choice, true);
    });
  });

  applyTheme(savedTheme, false);
}

document.addEventListener("DOMContentLoaded", () => {
  if (window.location.protocol === "file:") {
    document.querySelectorAll("[data-changelog-link]").forEach((a) => {
      a.setAttribute("href", "changelog/index.html");
    });
  }
  setupThemeSwitcher();
  setupLanguageSwitcher();
  setupCurrencySwitcher();
  fetchLatestReleaseVersion();
  setupCashflowSwitcher();
  setupPulseCalibrator();
  setupActiveNav();
  setupMobileNav();
  setupScrollReveals();
  setupTactilePress();
});
