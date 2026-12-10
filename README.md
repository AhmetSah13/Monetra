# Monetra

[![CI](https://github.com/AhmetSah13/Monetra/actions/workflows/ci.yml/badge.svg)](https://github.com/AhmetSah13/Monetra/actions/workflows/ci.yml)
[![Flutter 3.50.2](https://img.shields.io/badge/Flutter-3.50.2-02569B?logo=flutter)](https://flutter.dev)
![Version 1.0.0](https://img.shields.io/badge/version-1.0.0-047857)

A personal finance and budget manager built with Flutter. Track accounts,
transactions, monthly budgets and savings goals on-device, in English and
Turkish. It works offline and needs no account.

Monetra is a record-keeping app: it has **no banking or payment integration**
and never moves real money.

| Home | Insights | Plan | Dark |
| --- | --- | --- | --- |
| ![Home](docs/screenshots/01-home-light.png) | ![Insights](docs/screenshots/02-insights-light.png) | ![Plan](docs/screenshots/03-plan-light.png) | ![Dark](docs/screenshots/05-home-dark.png) |

| Rates, offline | Converted totals | Recurring | App lock |
| --- | --- | --- | --- |
| ![Rates](docs/screenshots/09-rates-offline-tr.png) | ![Converted](docs/screenshots/10-converted-tr.png) | ![Recurring](docs/screenshots/11-recurring-tr.png) | ![App lock](docs/screenshots/17-locked-tr.png) |

All data shown is synthetic.

## Features

- Accounts, income, expenses and transfers in TRY, USD, EUR and GBP
- Monthly budgets, savings goals and spending analytics
- Exchange rates from [Frankfurter](https://frankfurter.dev) (ECB), cached for
  offline use, with their date always shown
- Recurring transactions and subscriptions with local reminders
- Optional app lock with biometrics or the device PIN
- CSV export and a monthly PDF report
- Light and dark Material 3 themes, English and Turkish

## Technology

| Area | Packages |
| --- | --- |
| State | flutter_bloc (BLoC and Cubit) |
| Composition, navigation | GetIt, GoRouter |
| Storage | Drift (SQLite), Shared Preferences, Flutter Secure Storage |
| Models | Freezed, JSON Serializable |
| Network | Dio |
| Device | Flutter Local Notifications, Local Auth, Share Plus |
| Presentation | FL Chart, pdf, intl |
| Optional backup | Firebase Auth, Cloud Firestore (local emulators only) |
| Tests | flutter_test, bloc_test, Mocktail, integration_test |

## Architecture

Feature-first, with `domain`, `data` and `presentation` inside each feature
where they apply. Widgets receive state through the widget tree; only the app
layer touches GetIt.

```mermaid
flowchart TD
  subgraph App["app: composition root"]
    DI[GetIt] ~~~ Router[GoRouter] ~~~ Sync[FinanceSync]
  end
  subgraph Presentation
    Widgets --> State["BLoC / Cubits"]
  end
  subgraph Domain
    Contracts["Entities, repository interfaces,<br/>pure calculations"]
  end
  subgraph Data
    Repos[Drift repositories]
    Rates[Rate repository]
    Services[Reminder, app-lock and backup services]
  end
  App --> Presentation
  State --> Contracts
  Repos -. implements .-> Contracts
  Repos --> DB[(SQLite)]
  Rates --> DB
  Rates --> API[Frankfurter API]
  Services --> OS[Device APIs]
  Services -. debug only .-> FB[Firebase emulators]
```

```
lib/
  app/       composition root, router, theme, app-open tasks
  core/      money, database, shared UI, localized labels
  l10n/      English and Turkish ARB files
  features/  accounts, transactions, budgets, goals, analytics, dashboard,
             settings, rates, recurring, reports, security, backup
```

## Financial integrity

- Amounts are **integer minor units**; calculations never use floating point.
- Balances are **derived from the ledger** by SQL and never stored.
- A transfer is two linked rows written in **one database transaction**. It
  requires the same currency and sufficient funds, and never counts as income
  or an expense.
- Currencies are **never silently mixed**. Conversions use exact integer
  arithmetic, round once, show their date, and report a missing rate instead of
  assuming one.
- A recurring occurrence and its rule's position commit together, so an
  occurrence **cannot be recorded twice**.

The complete rules are in [PROJECT_STATUS](docs/PROJECT_STATUS.md).

## Setup

Requires Flutter 3.50.2, JDK 17 and the Android SDK (API 37).

```sh
flutter pub get
flutter run
```

Generated code is included. After changing a model, a table or an ARB file:

```sh
dart run build_runner build
flutter gen-l10n
```

### Tests

```sh
flutter analyze
flutter test
```

Integration tests run on a local emulator and **not in CI**. They erase
Monetra's data and uninstall the app afterwards, so use a disposable emulator:

```sh
flutter test integration_test/app_test.dart -d emulator-5554
```

### Release builds

```sh
flutter build apk --release
flutter build appbundle --release
flutter build web --release --no-web-resources-cdn
```

Android release builds are signed with the local **debug key** for verification.
Distribution needs a private upload key, which must stay out of the repository.

`web/sqlite3.wasm` and `web/drift_worker.js` are the official
[Drift 2.36.0 release](https://github.com/simolus3/drift/releases/tag/drift-2.36.0)
files. Update them together with Drift.

### Optional Firebase backup

Available in debug builds with a local emulator only. From `firebase/`, with the
Firebase CLI and Java 21 or later:

```sh
firebase emulators:start --project demo-monetra --only auth,firestore
flutter run --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2   # from the project root
```

Release builds ignore this setting and show cloud backup as unavailable.

## Verification

Checked locally on 10 December 2026 with Flutter 3.50.2:

| Check | Result |
| --- | --- |
| `flutter analyze` | no issues |
| `flutter test` | 36 passed |
| Integration tests, Pixel 7 API 36 emulator | 2 passed |
| Android release APK, all ABIs | built, 74.2 MB, debug-signed; expense, transfer and restart verified on the emulator |
| Android release AAB | built, 74.1 MB; not installed |
| Web release | built; demo data, persistence after reload, live rates, CSV and PDF download verified in Chrome |
| Physical devices | **not verified** |
| iOS | **not built or verified**; the project has no iOS target |

## Known limitations

- **The database is not encrypted.** App lock guards the screen only: it does
  not protect files on a compromised device or hide the recent-apps preview,
  and it opens with the device PIN as well as biometrics.
- **Reminders are approximate.** Android may deliver them up to about an hour
  late, and only the next one of each rule is scheduled until the app is opened.
- **Firebase was verified against local emulators only.** There is no cloud
  project, and backups are not end-to-end encrypted.
- **Web** has no reminders, app lock or cloud backup. Without cross-origin
  isolation headers it stores data in IndexedDB, and only Chrome was checked.
- All supported currencies use two decimals.

## Continuous integration

[CI](.github/workflows/ci.yml) resolves dependencies against the lockfile,
analyzes, runs the unit and widget tests, and compiles the Android and web
releases. It does not run device tests or publish artifacts.

## License

[MIT](LICENSE). Bundled third-party files keep their own licenses; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES.md).
