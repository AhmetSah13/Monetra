# Project status

Version 1.0.0. All three development phases are complete (December 2026).

## Financial rules

- **Amounts** are integer minor units (1/100). Floating point appears only in
  chart, progress-bar and displayed-rate rendering.
- **Balance** = opening balance + income + transfers in − expenses − transfers
  out. It is computed by SQL and never stored.
- **Transfers** are two linked rows written in one database transaction, between
  active accounts of the same currency, up to the available balance. They never
  count as income or expenses. They cannot be edited; delete and re-create.
- **Expenses may overdraw** an account, because they record what already happened.
- **Archived accounts** keep their history, are read-only and leave totals until
  restored.
- **Account currency** cannot change after creation.
- **Savings goals** earmark money already held in accounts. Contributions change
  neither balances nor expenses, so nothing is deducted twice. Savings cannot go
  below zero. Monetra does not check that earmarked money exceeds balances.
- **Budgets** are unique per category, currency and month, and count only
  matching expenses.

### Currency conversion

- Rates come from the Frankfurter v1 API (ECB, euro-based) and are cached in
  Drift as text. Any pair is the ratio of two rates from the same day.
- Conversion uses exact integers scaled by 10^12 and rounds once per converted
  amount, half away from zero. Stored amounts are never changed.
- **Balance estimate** (Home) uses the latest rate, shows its date and is marked
  stale after four days.
- **Converted income and expenses** (Insights) use the last rate on or before
  each transaction's date, at most seven days earlier.
- A missing rate is never replaced by 1: the amount is left out and reported.

### Recurring transactions

- Occurrences are computed from the start date, so a rule on the 31st returns to
  the 31st after shorter months.
- Due occurrences are recorded when the app opens or resumes. The ledger rows
  and the rule's position commit together, so none is recorded twice. Deleting a
  recorded transaction does not bring it back.
- Rules on archived accounts wait and then catch up. Resuming a paused rule
  skips the dates missed while paused.

## Design decisions

- `TransactionsBloc` handles the event-driven workflow (stream, search, filter,
  submit, delete, undo). Everything simpler is a Cubit.
- Dashboard and analytics are pure functions over the ledger stream. All
  transactions are held in memory, which suits personal-scale data.
- GetIt is resolved only in the app layer; widgets receive state through context.
- `FinanceSync` is the single place that runs work after opening the app:
  recurring transactions, reminders and rate refresh.
- Business errors are codes (`FinanceError`) that the UI translates.
- App lock accepts biometrics or the device PIN. Its flag is in secure storage
  and an unreadable flag means locked. It re-locks after 30 s in the background.
- Backup is one JSON document of all financial tables, stored in Firestore in
  chunks and written in one batch. Versions, columns and value types are checked
  before the confirmation; constraints and business rules are checked inside the
  restoring database transaction, which rolls back on any failure.

## Phase 2 verification

28 automated tests pass and `flutter analyze` is clean. On the Pixel 7 API 36
emulator:

| Scenario | Result |
| --- | --- |
| Upgrade of a real Phase 1 database | data kept |
| Live rates, then airplane mode | cached rates shown with date and notice |
| Recurring rule started a month ago | 2 recorded, none added after restart |
| Reminder with the app process killed | delivered (clock moved to its date) |
| App lock | success, cancel, unknown finger, PIN, no credentials, timeout |
| Turkish and English | switched at runtime |
| CSV and PDF | generated, opened in the share sheet, contents checked |
| Firebase emulator | sign-up, backup, erase, restore; balances identical |
| Damaged cloud backup | rejected, local data unchanged |
| Firestore rules | other and anonymous users denied (403) |

## Phase 3 verification

36 automated tests (28 earlier, 8 new) and 2 integration tests pass;
`flutter analyze` is clean.

| Scenario | Result |
| --- | --- |
| New tests | transaction BLoC, transaction form, rate cache, recurring rollback |
| Integration: expense, then in-process restart | balances reloaded from disk |
| Integration: transfer | balances move; income and expenses unchanged |
| Release APK on the emulator | accounts, transfer, expense, process kill, rates, share sheet |
| Release guard | built with `FIREBASE_EMULATOR_HOST` set: no emulator or demo configuration in the binary, backup shown as unavailable |
| Release artifacts | APK 74.2 MB, AAB 74.1 MB, version 1.0.0 (1), debug-signed |
| Web release in Chrome | demo data, reload persistence, live rates, CSV and PDF download |

The integration test restarts the app inside one process by closing and
reopening the database; the real process kill was checked on the release APK.

Before publishing to a store: create a private upload key and replace the debug
signing configuration.

## Known limitations

- All supported currencies use two decimals; minor units assume this.
- Reminders are inexact: Android may deliver up to about an hour late, and only
  the next reminder of each rule is scheduled until the app is opened again.
- Reminders keep their language until the app is next opened.
- The database is **not encrypted**. App lock guards the screen only, and does
  not hide the preview in the recent-apps list.
- If the device screen lock is removed while app lock is on, one must be set up
  again to open Monetra.
- Firebase works only against the local emulators; release builds show it as
  unavailable. Backups are not end-to-end encrypted, and restoring requires the
  same database version.
- A backup that times out may still reach the server shortly afterwards.
- Demo data notes are in English. Only the transaction form has widget tests.
- Web has no reminders, app lock or cloud backup; only Chrome was checked.
- Not verified: iOS, physical devices, installing the AAB.
