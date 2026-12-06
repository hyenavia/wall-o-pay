# Wall o' Pay 🌲

<div align="center">

<p align="center">
  <img src="docs/images/banner.png" alt="Wall o' Pay — Misty Pine Brand Identity Banner" width="100%" style="border-radius: 14px; max-width: 960px;">
</p>

### _Clearer Cashflow, Calmer Days_

**Calm, Lightning-Fast & Offline-First Personal Finance Tracker**

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Database](https://img.shields.io/badge/Database-Drift%20SQLite-1C2D37?logo=sqlite&logoColor=white)](https://drift.simonbinder.eu/)
[![Security](https://img.shields.io/badge/Security-Keystore%20%7C%20Biometrics-155B58?logo=android&logoColor=white)](https://github.com/hyenavia/wall-o-pay)
[![Cloud](https://img.shields.io/badge/Cloud-Firebase%20Auth%20%26%20Firestore-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-teal.svg)](LICENSE)
[![Version](https://img.shields.io/badge/Version-4.0.0-155B58.svg)](CHANGELOG.md)

[🌐 Visit Landing Page](https://hyenavia.github.io/wall-o-pay/) • [📥 Download Latest APK](https://github.com/hyenavia/wall-o-pay/releases/latest) • [🎨 Design System](DESIGN.md) • [📐 Architecture Guide](ARCHITECTURE.md) • [📋 Changelog](CHANGELOG.md)

</div>

---

## 🌟 Overview

**Wall o' Pay** is a modern, high-performance personal finance and cashflow tracker built with Flutter. Engineered with a strict **Offline-First Reactive Architecture** powered by Drift SQLite and Flutter Riverpod, the app operates instantaneously with zero network latency and works 100% offline.

When you're ready to back up or sync across devices, Wall o' Pay offers optional, seamless synchronization with Firebase Authentication and Cloud Firestore, backed by hardware-grade encryption on your device.

---

## 🚀 Highlights in Latest Release (v4.0.0)

Wall o' Pay v4.0.0 launches the **Misty Pine — Hybrid Mix** major era across the entire Flutter codebase, documentation, and landing page—unifying the *"Clearer cashflow, calmer days."* identity, retiring all legacy Vice City / Botanical theme aliases, and pairing with the **Vault Lock** splash screen, transparent Android launcher icon, and **Mint Tap** chime:

- 🌲 **Misty Pine — Hybrid Mix Design System:** Medium-dark alpine pine header canopy (`#1C2D37` → `#243946`), smoked-glass Hero Card (`#254451` → `#19303A`), and floating pine dock anchored over low-glare shaded river-mist reading surfaces (`#C0CFD4` / `#CDDADE`), with 100% WCAG AA verified contrast across all semantic tokens.
- ✨ **Vault Lock Hybrid Splash & Mint Tap Notification Chime:** Silent `1050ms` Vault Lock splash pairing a 3-layer converging emblem and 9-glyph kinetic wordmark (`Wall o’ Pay`) over the Misty Pine Hybrid two-zone layout, seamless `#12232B` Android 12+ cold-start handoff, and the studio-synthesized **Mint Tap** (`G5 → D6`) Android notification ringtone.
- 🔤 **Modern Financial Typography:** **Outfit** for display headings & tabular currency figures, **Inter** for UI and body copy, and **JetBrains Mono** for technical ledger metadata.
- 🌍 **Built in Indonesia, Ready Globally:** Defaults to Indonesian Rupiah (`IDR`) with instant offline switching to `USD`, `EUR`, `GBP`, `SGD`, `MYR`, and `JPY` (localized separators, symbols, and quick-amount presets) plus full **EN / ID** bilingual support.
- 🛡️ **Hardware-Backed App Lock & Monotonic Anti-Tamper:** 2,048-iteration salted HMAC-SHA256 PINs stored in **Android Keystore / iOS Keychain**, instant biometric unlock (`local_auth`), monotonic lockout & auto-lock timers (`SystemClock.elapsedRealtime()` + `Stopwatch`) immune to OS clock tampering, and fail-closed Forgot-PIN recovery with explicit post-login confirmation.
- 🔐 **Privacy, Multi-Account Isolation & Android 12+ D2D Protection:** Strict `android:dataExtractionRules` excluding local SQLite DB, preferences, and files from cloud backup & Device-to-Device transfer, centralized fail-closed logout cleanup, persistent Guest-to-Account merge choice, and privacy-redacted budget alert notifications.
- ☁️ **Email-Only Auth & Hardened Cloud Firestore Rules:** Retired public `/usernames` resolution (closing unauthenticated email/UID enumeration), bound `/users/{uid}.email` to `request.auth.token.email`, atomic sign-up rollback with sync gating, and fail-closed account deletion that never deletes Auth before cloud data is wiped.
- 📲 **Hardened Android Share Intent, OCR & ReDoS-Safe Parsing:** Off-UI-thread shared receipt copying with 5s timeout, self-`content://` & `file://` rejection, image magic-byte validation, bounded pre-unlock staging, on-device ML Kit OCR, and linear-time ReDoS-free `TransactionParser`.
- 📦 **Atomic Pre-Validated Backups & Hardened CI/CD:** Up-front JSON backup validation before SQLite writes, non-destructive budget config merge, formula-safe CSV exports, and split least-privilege SHA-pinned GitHub Actions publishing ABI-split APKs with `SHA256SUMS.txt`.

---

## ✨ Key Capabilities

### ⚡ Offline-First Speed, Privacy & Security

- **Instantaneous 5-Second Logging:** Record income, expenses, and transfers in seconds with smart auto-categorization, quick templates, Android share-intent shortcuts, and a built-in mini calculator.
- **Guest Mode by Default:** Full access to all features 100% offline without an account or internet connection — with safe, persistent merge-or-cloud-only choice if you link an account later.
- **Zero-Telemetry Privacy Shield:** Zero analytics trackers, zero ads, `FLAG_SECURE` screen privacy option, privacy-redacted notifications, and Android 12+ device-transfer exclusion.
- **Receipt Share Intent & On-Device OCR:** Share payment screenshots or bank/e-wallet notifications directly into Wall o' Pay to auto-extract amounts, categories, and merchant notes offline via Google ML Kit.

### 💳 Multi-Account, Wallets & Global Currencies

- **Flexible Account Management:** Track cash, bank accounts, and e-wallets with cashflow vs. savings fund roles and SQL-aggregated balances.
- **Inter-Account Transfers:** Transfer funds between wallets with optional admin fee tracking and instant balance updates.
- **Multi-Currency Display (Offline):** Switch between `IDR`, `USD`, `EUR`, `GBP`, `SGD`, `MYR`, and `JPY` anytime offline.

### 📊 Smart Budgeting & 50/30/20 Rule

- **Period & Category Budgets:** Configure monthly or weekly budgets with custom payday cycle dates and one-tap copy from previous periods.
- **Needs vs. Wants Allocation:** Tag expenses to track your 50/30/20 (or custom) financial balance with optional monthly rollover.
- **Daily Financial Pulse:** Real-time daily safe spending allowance adjusted for remaining cycle days and upcoming recurring bills, with 80%/100% alert thresholds.

### 🎯 Dedicated Savings Goals & Installments

- **Target Tracking & Pace Projection:** Set goals for emergency funds, gadgets, travel, or investments with recommended weekly/monthly contribution pace, status badges (_On Track_, _Behind Schedule_, _Due Today_, _Overdue_), and one-tap pace quick-fill.
- **Linked Account Deposits:** Fund savings goals directly from designated wallets (or virtual allocations) with progress milestones.
- **Installments Tracker:** Manage fixed-tenor installment plans, payment schedules, due reminders, and automated transaction recording.

### 🤝 Debts & Custom Split Bills

- **Lend & Borrow Tracking:** Keep track of who owes whom with due dates, overdue alerts, and partial/full settlement history.
- **Equal & Custom Split Bills:** Split bills evenly or customize exact per-friend amounts (`CustomSplitResult`) with live user-share validation.

### 📈 Visual Insights, Vitality Score & Portable Exports

- **Net Worth & Financial Health Score:** Track unified net worth (`Liquid Assets + Receivables - Liabilities`) alongside a 0–100 four-pillar _Financial Health Score_ without double-counting goal allocations.
- **Weekly & Monthly Financial Recaps & Drill-Down:** Review completed period recaps, tap category rows or pie chart slices to inspect matching transactions, and explore 6-period trend charts powered by `fl_chart`.
- **Filtered PDF, Formula-Safe CSV & Atomic JSON Backup:** Export wallet-filtered PDF statements, formula-sanitized 8-column CSVs, and atomic pre-validated JSON backups with non-destructive merge.

### ⏰ Automation, Modules & Reminders

- **Recurring Transactions:** Automate subscriptions, bills, and salaries with due confirmation queues inside Home and Recurring Schedules.
- **Active Modules Manager:** Enable or disable optional feature pillars (`Goals`, `Debts & Splits`, `Recurring`, `Budget`, `Transfers`, `Installments`) dynamically via presets (**All Features** / **Minimalist**).
- **Smart Local Notifications:** Customizable daily reminders, 80%/100% budget warnings (privacy-redacted when PIN or Hide Balance is active), debt/installment due reminders, and contextual Financial Recap alerts scheduled on-device.

### 🌐 Bilingual Localization

- Complete native support for both **English** and **Bahasa Indonesia** with seamless in-app switching.

---

## 🛠️ Technology Stack

| Layer                   | Technology                                            | Details                                                                   |
| :---------------------- | :---------------------------------------------------- | :------------------------------------------------------------------------ |
| **Framework**           | Flutter 3.47+ (Stable Channel)                        | High-performance cross-platform UI                                        |
| **Language**            | Dart 3.13+                                            | Null-safe, modern reactive language                                       |
| **State Management**    | Flutter Riverpod (`flutter_riverpod` 3.x)             | Predictable, reactive dependency injection                                |
| **Local Database**      | Drift SQLite (`drift`, `drift_flutter`)               | Type-safe SQL engine with reactive streams                                |
| **Hardware Security**   | `flutter_secure_storage` & `local_auth`               | Android Keystore / iOS Keychain, monotonic lockout & Biometrics           |
| **Cloud & Auth**        | Firebase Core, Firebase Auth, Firestore               | Optional email-only Auth, owner-scoped Firestore rules & real-time sync   |
| **On-Device OCR**       | `google_mlkit_text_recognition`                       | Offline receipt scanning & ReDoS-safe transaction parsing                 |
| **Charts & Analytics**  | `fl_chart`                                            | Interactive, animated vector charts                                       |
| **Reporting & Export**  | `pdf` & `printing`                                    | Custom PDF statements, formula-safe CSV & atomic JSON backup              |
| **Local Notifications** | `flutter_local_notifications` & `timezone`            | Offline scheduled notifications with privacy redaction                    |
| **Typography & Icons**  | Outfit, Inter & JetBrains Mono (`google_fonts`)       | Material 3, tabular currency figures & Phosphor Duotone Misty Pine iconography |
| **CI / CD Pipeline**    | Hardened GitHub Actions (SHA-pinned, 2-job isolation) | Automated analyze/test gate, ABI-split signed APKs & `SHA256SUMS.txt`     |

---

## 📐 Architecture & Data Flow

Wall o' Pay follows a decoupled **Offline-First Reactive Architecture**:

```
┌────────────────────────────────────────────────────────────────────────┐
│                          UI LAYER (Flutter 3)                          │
│   HomeShell • Transactions • Budget • Insights • Accounts • Settings   │
└──────────────────┬─────────────────────────────────┬───────────────────┘
                   │ watch() / listen()              │ User Mutations
                   ▼                                 ▼
┌───────────────────────────────────┐  ┌─────────────────────────────────┐
│       RIVERPOD STATE LAYER        │  │     LOCAL DATABASE & STORAGE    │
│  providers.dart                   │  │  app_database.dart (Drift SQL)  │
│  feature_providers.dart           │◄─┤  flutter_secure_storage         │
│  budget_rule.dart                 │  │  shared_preferences            │
└───────────────────────────────────┘  └────────────────┬────────────────┘
                                                        │ Debounced 1.5s
                                                        ▼
                                       ┌─────────────────────────────────┐
                                       │        CLOUD SYNC LAYER         │
                                       │  cloud_sync.dart (Firestore)    │
                                       │  Conflict: Last-Write-Wins      │
                                       └─────────────────────────────────┘
```

> [!NOTE]
> For an in-depth breakdown of every folder, service, and core financial formula, refer to our comprehensive [Architecture Guide (`ARCHITECTURE.md`)](ARCHITECTURE.md).

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.47.0 or higher)
- [Dart SDK](https://dart.dev/get-dart) (version 3.13.0 or higher)
- Android Studio / VS Code with Flutter & Dart extensions
- Android device or emulator running Android 8.0+ (API 26+)

### Installation & Local Run

1. **Clone the repository:**

   ```bash
   git clone https://github.com/hyenavia/wall-o-pay.git
   cd wall_o_pay
   ```

2. **Install project dependencies:**

   ```bash
   flutter pub get
   ```

3. **Generate Drift Database code (Code Generation):**

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run code analysis and tests:**

   ```bash
   flutter analyze
   flutter test
   ```

5. **Launch the application:**
   ```bash
   flutter run
   ```

---

## 📦 Automated Release Pipeline

This repository is equipped with a hardened, two-job continuous delivery pipeline via GitHub Actions ([`.github/workflows/release.yml`](.github/workflows/release.yml)) with SHA-pinned actions and least-privilege permissions:

1. Bump the version in `pubspec.yaml` and document changes in `CHANGELOG.md`.
2. Pushing commits to the `main` branch automatically triggers:
   - **`build_and_verify`** (`contents: read`): extracts release notes from `CHANGELOG.md`, runs `flutter analyze` and `flutter test`, compiles production-signed ABI-split Android APKs (`arm64-v8a`, `armeabi-v7a`, `x86_64`), shreds signing credentials on `always()`, and generates `SHA256SUMS.txt`.
   - **`publish_release`** (`contents: write`, isolated from signing secrets): verifies APK SHA-256 checksums and publishes the **GitHub Release** with all ABI APKs and `SHA256SUMS.txt` attached.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) © 2026 Wall o' Pay.
