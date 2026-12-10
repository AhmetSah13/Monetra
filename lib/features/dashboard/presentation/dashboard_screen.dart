import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/demo_data.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_cubit.dart';
import '../../accounts/presentation/accounts_screen.dart';
import '../../analytics/domain/summary.dart';
import '../../budgets/domain/budget.dart';
import '../../budgets/presentation/budgets_cubit.dart';
import '../../budgets/presentation/budgets_view.dart';
import '../../rates/presentation/rate_widgets.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../../transactions/domain/txn.dart';
import '../../transactions/presentation/transaction_form.dart';
import '../../transactions/presentation/transactions_bloc.dart';
import '../../transactions/presentation/txn_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accounts = context.watch<AccountsCubit>().state;
    final txns = context.watch<TransactionsBloc>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: accounts == null || accounts.isEmpty
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.addTransaction,
              onPressed: () => showSheet(context, const TransactionForm()),
              child: const Icon(Icons.add),
            ),
      body: accounts == null || txns.loading
          ? const Center(child: CircularProgressIndicator())
          : accounts.isEmpty
          ? EmptyState(
              icon: Icons.spa_outlined,
              title: l10n.welcomeTitle,
              message: l10n.welcomeBody,
              actions: [
                FilledButton(
                  onPressed: () => showSheet(context, const AccountForm()),
                  child: Text(context.l10n.createAccount),
                ),
                TextButton(
                  onPressed: () => context.read<DemoData>().load(),
                  child: Text(context.l10n.loadDemo),
                ),
              ],
            )
          : _Content(accounts, txns.all),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content(this.accounts, this.txns);
  final List<Account> accounts;
  final List<Txn> txns;

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<SettingsCubit>().state.currency;
    final now = DateTime.now();
    final totals = totalsByCurrency(accounts);
    final summary = MonthSummary.of(txns, currency, now);
    final spending = spendingByCategory(
      txns,
      currency,
      from: DateTime(now.year, now.month),
      until: DateTime(now.year, now.month + 1),
    );
    final budgets = [
      for (final b in context.watch<BudgetsCubit>().state ?? const <Budget>[])
        if (b.month == monthKey(now)) BudgetProgress.of(b, txns),
    ]..sort((a, b) => b.ratio.compareTo(a.ratio));
    final recent = txns
        .where((t) => t.type != TxnType.transferIn)
        .take(5)
        .toList();

    Widget seeAll(String path) => TextButton(
      onPressed: () => context.go(path),
      child: Text(context.l10n.seeAll),
    );
    return PageBody(
      children: [
        _Hero(totals: totals, currency: currency, summary: summary),
        EstimateCard(totals),
        SectionHeader(
          context.l10n.spendingThisMonth,
          trailing: seeAll('/insights'),
        ),
        AppCard(
          child: spending.isEmpty
              ? Text(context.l10n.noSpendingMonth)
              : Column(
                  spacing: 14,
                  children: [
                    for (final e in spending.take(4))
                      _SpendingRow(
                        e.key,
                        e.value,
                        e.value / summary.expenseMinor,
                        currency,
                      ),
                  ],
                ),
        ),
        SectionHeader(context.l10n.budgets, trailing: seeAll('/plan')),
        if (budgets.isEmpty)
          AppCard(child: Text(context.l10n.noBudgetsMonth))
        else
          for (final p in budgets.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BudgetCard(p, onTap: () => context.go('/plan')),
            ),
        SectionHeader(
          context.l10n.recentActivity,
          trailing: seeAll('/activity'),
        ),
        AppCard(
          padding: recent.isEmpty
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(vertical: 4),
          child: recent.isEmpty
              ? Text(context.l10n.noTxnsYet)
              : Column(children: [for (final t in recent) TxnTile(t)]),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.totals,
    required this.currency,
    required this.summary,
  });
  final Map<Currency, int> totals;
  final Currency currency;
  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    const muted = Color(0xFFB4C3D9);
    final fmt = context.fmt;
    final others = totals.entries.where((e) => e.key != currency);

    Widget flow(String label, int minor, IconData icon, Color color) =>
        Expanded(
          child: Row(
            spacing: 10,
            children: [
              IconBadge(icon, color: color, size: 36),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                    AnimatedMoney(
                      minor,
                      currency,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(
        painter: const _RingsPainter(),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.totalBalance(currency.code),
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 4),
              AnimatedMoney(
                totals[currency] ?? 0,
                currency,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
              if (others.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in others)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '+ ${fmt.money(e.value, e.key)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              Row(
                spacing: 12,
                children: [
                  flow(
                    context.l10n.income,
                    summary.incomeMinor,
                    Icons.south_west_rounded,
                    Brand.emerald,
                  ),
                  flow(
                    context.l10n.expenses,
                    summary.expenseMinor,
                    Icons.north_east_rounded,
                    const Color(0xFFFB8A8A),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flat navy surface with two quiet emerald rings.
class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF10284B),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..color = Brand.emerald.withValues(alpha: .10);
    final center = Offset(size.width * .95, size.height * .1);
    canvas
      ..drawCircle(center, 62, ring)
      ..drawCircle(
        center,
        122,
        ring..color = Brand.emerald.withValues(alpha: .06),
      );
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) => false;
}

class _SpendingRow extends StatelessWidget {
  const _SpendingRow(this.category, this.minor, this.share, this.currency);
  final TxnCategory category;
  final int minor;
  final double share;
  final Currency currency;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      IconBadge(category.icon, color: category.color, size: 36),
      Expanded(
        child: Column(
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(child: Text(category.label(context.l10n))),
                Text(
                  context.fmt.money(minor, currency),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontFeatures: tabular,
                  ),
                ),
              ],
            ),
            ProgressBar(share, color: category.color),
          ],
        ),
      ),
    ],
  );
}
