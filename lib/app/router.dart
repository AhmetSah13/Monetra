import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/labels.dart';
import '../features/accounts/presentation/account_detail_screen.dart';
import '../features/accounts/presentation/accounts_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/backup/presentation/backup_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/dashboard/presentation/plan_screen.dart';
import '../features/rates/presentation/rate_widgets.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/transactions/presentation/transactions_bloc.dart';
import '../features/transactions/presentation/transactions_screen.dart';
import '../l10n/app_localizations.dart';

GoRouter buildRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  StatefulShellBranch branch(
    String path,
    Widget screen, [
    List<RouteBase> routes = const [],
  ]) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen, routes: routes)],
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Shell(shell),
        branches: [
          branch('/home', const DashboardScreen()),
          branch('/activity', const TransactionsScreen()),
          branch('/plan', const PlanScreen()),
          branch('/insights', const AnalyticsScreen()),
          branch('/accounts', const AccountsScreen(), [
            GoRoute(
              path: ':id',
              builder: (_, state) => AccountDetailScreen(
                id: int.tryParse(state.pathParameters['id']!) ?? -1,
              ),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: rootKey,
        builder: (_, _) => const SettingsScreen(),
        routes: [
          for (final (path, screen) in const [
            ('rates', RatesScreen()),
            ('reports', ReportsScreen()),
            ('backup', BackupScreen()),
          ])
            GoRoute(
              path: path,
              parentNavigatorKey: rootKey,
              builder: (_, _) => screen,
            ),
        ],
      ),
    ],
  );
}

class _Shell extends StatelessWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<TransactionsBloc, TransactionsState>(
      listenWhen: (a, b) => !identical(a.feedback, b.feedback),
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        switch (state.feedback) {
          case TxnRemoved(:final txns):
            final bloc = context.read<TransactionsBloc>();
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(l10n.txnDeleted),
                  persist: false,
                  action: SnackBarAction(
                    label: l10n.undo,
                    onPressed: () => bloc.add(TransactionRestored(txns)),
                  ),
                ),
              );
          case TxnFailed(:final error):
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(error.text(l10n))));
          case TxnSaved() || null:
        }
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            for (final (icon, selected, label) in [
              (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
              (
                Icons.receipt_long_outlined,
                Icons.receipt_long_rounded,
                l10n.navActivity,
              ),
              (Icons.flag_outlined, Icons.flag_rounded, l10n.navPlan),
              (
                Icons.insights_outlined,
                Icons.insights_rounded,
                l10n.navInsights,
              ),
              (
                Icons.account_balance_wallet_outlined,
                Icons.account_balance_wallet_rounded,
                l10n.navAccounts,
              ),
            ])
              NavigationDestination(
                icon: Icon(icon),
                selectedIcon: Icon(selected),
                label: label,
              ),
          ],
        ),
      ),
    );
  }
}
