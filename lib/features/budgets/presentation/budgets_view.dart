import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../../transactions/domain/txn.dart';
import '../../transactions/presentation/transactions_bloc.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../domain/budget.dart';
import 'budgets_cubit.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard(this.progress, {super.key, this.onTap});
  final BudgetProgress progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final b = progress.budget;
    final over = progress.isOver;
    final color = over ? context.expenseColor : b.category.color;
    return AppCard(
      onTap: onTap,
      child: Column(
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              IconBadge(b.category.icon, color: b.category.color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.category.label(context.l10n),
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      context.l10n.amountOf(
                        fmt.money(progress.spentMinor, b.currency),
                        fmt.money(b.limitMinor, b.currency),
                      ),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        fontFeatures: tabular,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fmt.money(progress.remainingMinor.abs(), b.currency),
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: tabular,
                      color: over ? context.expenseColor : null,
                    ),
                  ),
                  Text(
                    over ? context.l10n.overBudget : context.l10n.left,
                    style: context.text.bodySmall?.copyWith(
                      color: over
                          ? context.expenseColor
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          ProgressBar(progress.ratio, color: color),
        ],
      ),
    );
  }
}

class BudgetsView extends StatefulWidget {
  const BudgetsView({super.key});

  @override
  State<BudgetsView> createState() => _BudgetsViewState();
}

class _BudgetsViewState extends State<BudgetsView> {
  DateTime _month = DateUtils.dateOnly(DateTime.now()).copyWith(day: 1);

  void _shift(int by) =>
      setState(() => _month = DateUtils.addMonthsToMonthDate(_month, by));

  @override
  Widget build(BuildContext context) {
    final budgets = context.watch<BudgetsCubit>().state;
    final txns = context.watch<TransactionsBloc>().state.all;
    if (budgets == null) {
      return const Center(child: CircularProgressIndicator());
    }
    List<Budget> inMonth(DateTime m) =>
        budgets.where((b) => b.month == monthKey(m)).toList();
    final current = inMonth(_month);
    final previous = inMonth(DateUtils.addMonthsToMonthDate(_month, -1));
    return PageBody(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: context.l10n.previousMonth,
              onPressed: () => _shift(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                context.fmt.month(_month),
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
            ),
            IconButton(
              tooltip: context.l10n.nextMonth,
              onPressed: () => _shift(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (current.isEmpty)
          EmptyState(
            icon: Icons.donut_large_rounded,
            title: context.l10n.noBudgets,
            message: context.l10n.noBudgetsBody,
            actions: [
              FilledButton(
                onPressed: () => showSheet(context, BudgetForm(month: _month)),
                child: Text(context.l10n.addBudget),
              ),
              if (previous.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    final cubit = context.read<BudgetsCubit>();
                    final month = monthKey(_month);
                    for (final b in previous) {
                      await cubit.save(b.copyWith(month: month));
                    }
                  },
                  child: Text(context.l10n.copyLastMonth),
                ),
            ],
          )
        else ...[
          for (final b in current)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BudgetCard(
                BudgetProgress.of(b, txns),
                onTap: () =>
                    showSheet(context, BudgetForm(month: _month, budget: b)),
              ),
            ),
          TextButton.icon(
            onPressed: () => showSheet(context, BudgetForm(month: _month)),
            icon: const Icon(Icons.add),
            label: Text(context.l10n.addBudget),
          ),
        ],
      ],
    );
  }
}

class BudgetForm extends StatefulWidget {
  const BudgetForm({super.key, required this.month, this.budget});
  final DateTime month;
  final Budget? budget;

  @override
  State<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<BudgetForm> {
  late final TextEditingController _limit;
  late Currency _currency;
  late TxnCategory _category = widget.budget?.category ?? TxnCategory.groceries;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<SettingsCubit>().state;
    final b = widget.budget;
    _currency = b?.currency ?? prefs.currency;
    _limit = TextEditingController(
      text: b == null
          ? ''
          : formatMinor(b.limitMinor, locale: prefs.numberStyle.locale),
    );
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BudgetsCubit>();
    final existing = widget.budget;
    return FormSheet(
      title: existing == null
          ? context.l10n.newBudget
          : context.l10n.editBudget,
      onDelete: existing == null ? null : () => cubit.delete(existing.id),
      onSubmit: () => cubit.save(
        Budget(
          category: _category,
          currency: _currency,
          month: monthKey(widget.month),
          limitMinor: parseMinor(_limit.text)!,
        ),
      ),
      children: [
        DropdownButtonFormField<TxnCategory>(
          initialValue: _category,
          decoration: InputDecoration(labelText: context.l10n.category),
          items: [
            for (final c in TxnCategory.forIncome(false))
              DropdownMenuItem(value: c, child: Text(c.label(context.l10n))),
          ],
          onChanged: existing == null
              ? (c) => setState(() => _category = c!)
              : null,
        ),
        CurrencyField(
          value: _currency,
          onChanged: existing == null
              ? (c) => setState(() => _currency = c)
              : null,
        ),
        AmountField(
          controller: _limit,
          label: context.l10n.monthlyLimit,
          currency: _currency,
        ),
      ],
    );
  }
}
