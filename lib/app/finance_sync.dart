import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/money.dart';
import '../core/ui.dart';
import '../features/accounts/domain/account.dart';
import '../features/accounts/presentation/accounts_cubit.dart';
import '../features/rates/presentation/rates_cubit.dart';
import '../features/recurring/data/reminder_service.dart';
import '../features/recurring/domain/recurring.dart';
import '../features/recurring/presentation/recurring_cubit.dart';
import '../features/settings/domain/app_preferences.dart';
import '../features/settings/presentation/settings_cubit.dart';
import '../features/transactions/presentation/transactions_bloc.dart';

/// Runs the work that follows opening the app or changing data: recording due
/// transactions, scheduling reminders and refreshing exchange rates.
class FinanceSync extends StatefulWidget {
  const FinanceSync({super.key, required this.child});
  final Widget child;

  @override
  State<FinanceSync> createState() => _FinanceSyncState();
}

class _FinanceSyncState extends State<FinanceSync> {
  late final AppLifecycleListener _lifecycle;

  RatesCubit get _rates => context.read<RatesCubit>();
  Currency get _currency => context.read<SettingsCubit>().state.currency;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _opened);
    _opened();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _opened() async {
    final rates = _rates;
    final currency = _currency;
    final count = await context.read<RecurringCubit>().recordDue();
    if (count > 0 && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.recordedN('$count'))));
    }
    await rates.refresh(currency);
  }

  void _syncReminders(List<RecurringRule> rules) {
    final archived = {
      for (final a in context.read<AccountsCubit>().state ?? const <Account>[])
        if (a.archived) a.id,
    };
    context.read<ReminderService>().sync([
      for (final r in rules)
        if (!archived.contains(r.accountId)) r,
    ], context.l10n);
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<RecurringCubit, List<RecurringRule>?>(
        listener: (_, rules) => _syncReminders(rules ?? const []),
      ),
      BlocListener<TransactionsBloc, TransactionsState>(
        listenWhen: (a, b) => a.all.length != b.all.length,
        listener: (_, _) => _rates.fillHistory(_currency),
      ),
      BlocListener<SettingsCubit, AppPreferences>(
        listenWhen: (a, b) => a.currency != b.currency,
        listener: (_, prefs) => _rates.fillHistory(prefs.currency),
      ),
    ],
    child: widget.child,
  );
}
