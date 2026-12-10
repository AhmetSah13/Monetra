import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/demo_data.dart';
import '../core/database.dart';
import '../features/accounts/presentation/accounts_cubit.dart';
import '../features/analytics/presentation/analytics_cubit.dart';
import '../features/backup/data/firebase_backup.dart';
import '../features/budgets/presentation/budgets_cubit.dart';
import '../features/goals/presentation/goals_cubit.dart';
import '../features/rates/presentation/rates_cubit.dart';
import '../features/recurring/data/reminder_service.dart';
import '../features/recurring/presentation/recurring_cubit.dart';
import '../features/security/presentation/app_lock.dart';
import '../features/settings/domain/app_preferences.dart';
import '../features/settings/presentation/settings_cubit.dart';
import '../features/transactions/presentation/transactions_bloc.dart';
import '../l10n/app_localizations.dart';
import 'di.dart';
import 'finance_sync.dart';
import 'router.dart';
import 'theme.dart';

class MonetraApp extends StatefulWidget {
  const MonetraApp({super.key, required this.lockEnabled});
  final bool lockEnabled;

  @override
  State<MonetraApp> createState() => _MonetraAppState();
}

class _MonetraAppState extends State<MonetraApp> {
  final _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<DemoData>.value(value: getIt()),
      RepositoryProvider<AppDatabase>.value(value: getIt()),
      RepositoryProvider<ReminderService>.value(value: getIt()),
      RepositoryProvider<FirebaseBackup>.value(value: getIt()),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsCubit(getIt())),
        BlocProvider(create: (_) => AccountsCubit(getIt())),
        BlocProvider(
          create: (_) =>
              TransactionsBloc(getIt())..add(const TransactionsStarted()),
        ),
        BlocProvider(create: (_) => BudgetsCubit(getIt())),
        BlocProvider(create: (_) => GoalsCubit(getIt())),
        BlocProvider(create: (_) => AnalyticsCubit()),
        BlocProvider(create: (_) => RatesCubit(getIt())),
        BlocProvider(create: (_) => RecurringCubit(getIt())),
        BlocProvider(
          create: (_) => AppLockCubit(getIt(), enabled: widget.lockEnabled),
        ),
      ],
      child: BlocBuilder<SettingsCubit, AppPreferences>(
        builder: (context, prefs) => MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: prefs.themeMode,
          locale: switch (prefs.language.code) {
            null => null,
            final code => Locale(code),
          },
          builder: (context, child) {
            // Every intl formatter below follows the app language.
            Intl.defaultLocale = Localizations.localeOf(context).toString();
            return FinanceSync(child: AppLockGate(child: child!));
          },
          routerConfig: _router,
          // material_ui ships its own Material delegates; the generated list
          // targets the deprecated flutter/material.dart ones.
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
}
