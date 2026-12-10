import 'package:dio/dio.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/database.dart';
import '../core/demo_data.dart';
import '../features/accounts/data/drift_account_repository.dart';
import '../features/accounts/domain/account_repository.dart';
import '../features/backup/data/backup_codec.dart';
import '../features/backup/data/firebase_backup.dart';
import '../features/budgets/data/drift_budget_repository.dart';
import '../features/budgets/domain/budget_repository.dart';
import '../features/goals/data/drift_goal_repository.dart';
import '../features/goals/domain/goal_repository.dart';
import '../features/rates/data/frankfurter_api.dart';
import '../features/rates/data/rate_repository.dart';
import '../features/recurring/data/drift_recurring_repository.dart';
import '../features/recurring/data/reminder_service.dart';
import '../features/recurring/domain/recurring.dart';
import '../features/security/data/app_lock_service.dart';
import '../features/settings/data/shared_preferences_repository.dart';
import '../features/settings/domain/app_preferences.dart';
import '../features/transactions/data/drift_transaction_repository.dart';
import '../features/transactions/domain/transaction_repository.dart';

final getIt = GetIt.instance;

/// Composition root. Only the app layer resolves dependencies from here.
Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  getIt
    ..registerSingleton<PreferencesRepository>(
      SharedPreferencesRepository(prefs),
    )
    ..registerSingleton(
      AppDatabase(
        driftDatabase(
          name: 'monetra',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      ),
    )
    ..registerLazySingleton<AccountRepository>(
      () => DriftAccountRepository(getIt()),
    )
    ..registerLazySingleton<TransactionRepository>(
      () => DriftTransactionRepository(getIt()),
    )
    ..registerLazySingleton<BudgetRepository>(
      () => DriftBudgetRepository(getIt()),
    )
    ..registerLazySingleton<GoalRepository>(() => DriftGoalRepository(getIt()))
    ..registerLazySingleton<RecurringRepository>(
      () => DriftRecurringRepository(getIt(), getIt()),
    )
    ..registerLazySingleton(
      () => RateRepository(
        getIt(),
        FrankfurterApi(
          Dio(
            BaseOptions(
              baseUrl: 'https://api.frankfurter.dev',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
            ),
          ),
        ),
      ),
    )
    ..registerLazySingleton(ReminderService.new)
    ..registerLazySingleton(AppLockService.new)
    ..registerLazySingleton(() => FirebaseBackup(getIt(), BackupCodec(getIt())))
    ..registerLazySingleton(
      () => DemoData(getIt(), getIt(), getIt(), getIt(), getIt()),
    );
}
