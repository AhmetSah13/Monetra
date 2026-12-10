# Master plan

1. **Core application (done):** accounts, transactions, budgets, savings goals,
   analytics, settings, local persistence.
2. **Integrations (done):** Frankfurter exchange rates (Dio, offline cache), recurring
   transactions and reminders, local notifications, biometric lock and secure
   storage, CSV/PDF export, Turkish and English localization, optional Firebase
   backup against the local Emulator Suite.
3. **Testing and release (done):** Mocktail, Bloc Test, widget and integration tests,
   APK/AAB, web verification, GitHub Actions, publication.

Out of scope: custom backend, cloud sync engine, real banking or payments.
iOS cannot be built or verified on the Windows development machine.
