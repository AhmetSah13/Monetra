import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/finance_exception.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_cubit.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../../transactions/domain/txn.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../data/reminder_service.dart';
import '../domain/recurring.dart';
import 'recurring_cubit.dart';

class RecurringView extends StatelessWidget {
  const RecurringView({super.key});

  @override
  Widget build(BuildContext context) {
    final rules = context.watch<RecurringCubit>().state;
    final accounts = context.watch<AccountsCubit>().state;
    final l10n = context.l10n;
    final fmt = context.fmt;
    if (rules == null || accounts == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (rules.isEmpty) {
      return EmptyState(
        icon: Icons.event_repeat_rounded,
        title: l10n.noRecurring,
        message: l10n.noRecurringBody,
        actions: [
          FilledButton(
            onPressed: () => showSheet(context, const RecurringForm()),
            child: Text(l10n.addRecurring),
          ),
        ],
      );
    }
    final byId = {for (final a in accounts) a.id: a};
    // Yearly totals are exact integers; a monthly average would need rounding.
    final yearly = <Currency, int>{};
    for (final r in rules) {
      final account = byId[r.accountId];
      if (!r.subscription || !r.active || account == null || account.archived) {
        continue;
      }
      yearly[account.currency] =
          (yearly[account.currency] ?? 0) + r.amountMinor * r.frequency.perYear;
    }
    return PageBody(
      children: [
        if (yearly.isNotEmpty) ...[
          SectionHeader(l10n.subscriptions),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in yearly.entries)
                  Text(
                    l10n.perYear(fmt.money(e.value, e.key)),
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: tabular,
                    ),
                  ),
              ],
            ),
          ),
        ],
        SectionHeader(l10n.recurring),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final r in rules)
                if (byId[r.accountId] case final account?)
                  _RuleTile(r, account),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: () => showSheet(context, const RecurringForm()),
          icon: const Icon(Icons.add),
          label: Text(l10n.addRecurring),
        ),
        Text(
          l10n.recurringHint,
          textAlign: TextAlign.center,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile(this.rule, this.account);
  final RecurringRule rule;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final income = rule.category.isIncome;
    final status = !rule.active
        ? l10n.paused
        : account.archived
        ? l10n.pausedArchived
        : l10n.nextOn(fmt.date(rule.nextDate));
    return ListTile(
      leading: IconBadge(rule.category.icon, color: rule.category.color),
      title: Text(
        rule.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [
          rule.frequency.label(l10n),
          if (rule.subscription) l10n.subscription,
          status,
        ].join(' · '),
      ),
      trailing: Text(
        '${income ? '+' : '−'}${fmt.money(rule.amountMinor, account.currency)}',
        style: context.text.titleSmall?.copyWith(
          fontFeatures: tabular,
          fontWeight: FontWeight.w700,
          color: income ? context.incomeColor : context.colors.onSurface,
        ),
      ),
      onTap: () => showSheet(context, RecurringForm(rule: rule)),
    );
  }
}

class RecurringForm extends StatefulWidget {
  const RecurringForm({super.key, this.rule});
  final RecurringRule? rule;

  @override
  State<RecurringForm> createState() => _RecurringFormState();
}

class _RecurringFormState extends State<RecurringForm> {
  late final _name = TextEditingController(text: widget.rule?.name);
  late final TextEditingController _amount;
  late int? _accountId;
  late TxnCategory? _category = widget.rule?.category;
  late bool _income = widget.rule?.category.isIncome ?? false;
  late Frequency _frequency = widget.rule?.frequency ?? Frequency.monthly;
  late DateTime _date =
      widget.rule?.nextDate ?? DateUtils.dateOnly(DateTime.now());
  late bool _subscription = widget.rule?.subscription ?? false;
  late bool _remind = widget.rule?.remind ?? false;
  late bool _active = widget.rule?.active ?? true;

  @override
  void initState() {
    super.initState();
    final locale = context.read<SettingsCubit>().state.numberStyle.locale;
    _amount = TextEditingController(
      text: widget.rule == null
          ? ''
          : formatMinor(widget.rule!.amountMinor, locale: locale),
    );
    _accountId =
        widget.rule?.accountId ??
        context
            .read<AccountsCubit>()
            .state
            ?.where((a) => !a.archived)
            .firstOrNull
            ?.id;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _setRemind(bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    final denied = context.l10n.notificationsDenied;
    if (on && !await context.read<ReminderService>().requestPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
      return;
    }
    if (mounted) setState(() => _remind = on);
  }

  Future<void> _submit() async {
    final category = _category;
    if (category == null) {
      throw const FinanceException(FinanceError.chooseCategory);
    }
    final cubit = context.read<RecurringCubit>();
    final old = widget.rule;
    final sameSchedule =
        old != null &&
        old.frequency == _frequency &&
        DateUtils.isSameDay(old.nextDate, _date);
    await cubit.save(
      RecurringRule(
        id: old?.id ?? 0,
        name: _name.text.trim(),
        accountId: _accountId!,
        amountMinor: parseMinor(_amount.text)!,
        category: category,
        frequency: _frequency,
        // Keep the original anchor unless the schedule itself was edited.
        startDate: sameSchedule ? old.startDate : _date,
        nextIndex: sameSchedule ? old.nextIndex : 0,
        subscription: _subscription && !_income,
        remind: _remind,
        // Pausing and resuming goes through setActive, which skips missed dates.
        active: old?.active ?? true,
      ),
    );
    if (old != null && old.active != _active) {
      await cubit.setActive(old.id, active: _active);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final old = widget.rule;
    final accounts = context
        .watch<AccountsCubit>()
        .state!
        .where((a) => !a.archived || a.id == old?.accountId)
        .toList();
    final account = accounts.where((a) => a.id == _accountId).firstOrNull;
    if (account == null) {
      return EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.noActiveAccount,
        message: l10n.noActiveAccountBody,
      );
    }
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    // Dates up to today may already be recorded, so an existing rule cannot be
    // moved back onto them.
    final first = old == null
        ? DateTime(now.year - 1, now.month, now.day)
        : old.nextDate.isBefore(tomorrow)
        ? old.nextDate
        : tomorrow;
    return FormSheet(
      title: old == null ? l10n.newRecurring : l10n.editRecurring,
      onDelete: old == null
          ? null
          : () => context.read<RecurringCubit>().delete(old.id),
      onSubmit: _submit,
      children: [
        NameField(controller: _name, label: l10n.name),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(l10n.expense)),
            ButtonSegment(value: true, label: Text(l10n.income)),
          ],
          selected: {_income},
          onSelectionChanged: (s) => setState(() {
            _income = s.single;
            _category = null;
          }),
        ),
        AmountField(
          controller: _amount,
          label: l10n.amount,
          currency: account.currency,
        ),
        DropdownButtonFormField<int>(
          initialValue: account.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.account),
          items: [
            for (final a in accounts)
              DropdownMenuItem(
                value: a.id,
                child: Text('${a.name} · ${a.currency.code}'),
              ),
          ],
          onChanged: (v) => setState(() => _accountId = v),
        ),
        DropdownButtonFormField<TxnCategory>(
          key: ValueKey(_income),
          initialValue: _category,
          decoration: InputDecoration(labelText: l10n.category),
          items: [
            for (final c in TxnCategory.forIncome(_income))
              DropdownMenuItem(value: c, child: Text(c.label(l10n))),
          ],
          onChanged: (c) => setState(() => _category = c),
        ),
        DropdownButtonFormField<Frequency>(
          initialValue: _frequency,
          decoration: InputDecoration(labelText: l10n.repeat),
          items: [
            for (final f in Frequency.values)
              DropdownMenuItem(value: f, child: Text(f.label(l10n))),
          ],
          onChanged: (f) => setState(() => _frequency = f!),
        ),
        DateField(
          label: l10n.nextDate,
          value: _date,
          first: first,
          last: DateTime(now.year + 5),
          onChanged: (d) => setState(() => _date = d),
        ),
        Column(
          children: [
            if (!_income)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.subscription),
                value: _subscription,
                onChanged: (v) => setState(() => _subscription = v),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.remindMe),
              subtitle: Text(l10n.remindHint),
              value: _remind,
              onChanged: _setRemind,
            ),
            if (old != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.activeRule),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
          ],
        ),
      ],
    );
  }
}
