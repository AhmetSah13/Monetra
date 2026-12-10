import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../domain/goal.dart';
import 'goals_cubit.dart';

class GoalsView extends StatelessWidget {
  const GoalsView({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = context.watch<GoalsCubit>().state;
    if (goals == null) return const Center(child: CircularProgressIndicator());
    if (goals.isEmpty) {
      return EmptyState(
        icon: Icons.flag_outlined,
        title: context.l10n.noGoals,
        message: context.l10n.noGoalsBody,
        actions: [
          FilledButton(
            onPressed: () => showSheet(context, const GoalForm()),
            child: Text(context.l10n.addGoal),
          ),
        ],
      );
    }
    return PageBody(
      children: [
        const SizedBox(height: 12),
        for (final g in goals)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _GoalCard(g),
          ),
        TextButton.icon(
          onPressed: () => showSheet(context, const GoalForm()),
          icon: const Icon(Icons.add),
          label: Text(context.l10n.addGoal),
        ),
        Text(
          context.l10n.goalsHint,
          textAlign: TextAlign.center,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard(this.goal);
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
      fontFeatures: tabular,
    );
    return AppCard(
      onTap: () => showSheet(context, GoalForm(goal: goal)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              IconBadge(
                goal.isComplete ? Icons.check_rounded : Icons.flag_rounded,
                color: context.colors.primary,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      goal.isComplete
                          ? context.l10n.goalReached
                          : goal.targetDate == null
                          ? context.l10n.noTargetDate
                          : context.l10n.byDate(fmt.date(goal.targetDate!)),
                      style: muted,
                    ),
                  ],
                ),
              ),
              Text(
                fmt.percent((goal.ratio * 100).floor() / 100),
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          ProgressBar(goal.ratio, color: context.colors.primary),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.amountOf(
                    fmt.money(goal.savedMinor, goal.currency),
                    fmt.money(goal.targetMinor, goal.currency),
                  ),
                  style: muted,
                ),
              ),
              TextButton(
                onPressed: () => showSheet(context, _ContributionForm(goal)),
                child: Text(context.l10n.addMoney),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContributionForm extends StatefulWidget {
  const _ContributionForm(this.goal);
  final Goal goal;

  @override
  State<_ContributionForm> createState() => _ContributionFormState();
}

class _ContributionFormState extends State<_ContributionForm> {
  final _amount = TextEditingController();
  bool _withdraw = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormSheet(
    title: widget.goal.name,
    submitLabel: _withdraw ? context.l10n.withdraw : context.l10n.addToGoal,
    onSubmit: () {
      final minor = parseMinor(_amount.text)!;
      return context.read<GoalsCubit>().contribute(
        widget.goal.id,
        _withdraw ? -minor : minor,
      );
    },
    children: [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: false, label: Text(context.l10n.add)),
          ButtonSegment(value: true, label: Text(context.l10n.withdraw)),
        ],
        selected: {_withdraw},
        onSelectionChanged: (s) => setState(() => _withdraw = s.single),
      ),
      AmountField(
        controller: _amount,
        label: context.l10n.amount,
        currency: widget.goal.currency,
        autofocus: true,
      ),
    ],
  );
}

class GoalForm extends StatefulWidget {
  const GoalForm({super.key, this.goal});
  final Goal? goal;

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  late final _name = TextEditingController(text: widget.goal?.name);
  late final TextEditingController _target;
  late Currency _currency;
  late DateTime? _date = widget.goal?.targetDate;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<SettingsCubit>().state;
    final g = widget.goal;
    _currency = g?.currency ?? prefs.currency;
    _target = TextEditingController(
      text: g == null
          ? ''
          : formatMinor(g.targetMinor, locale: prefs.numberStyle.locale),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GoalsCubit>();
    final existing = widget.goal;
    final today = DateUtils.dateOnly(DateTime.now());
    final date = _date;
    return FormSheet(
      title: existing == null ? context.l10n.newGoal : context.l10n.editGoal,
      onDelete: existing == null ? null : () => cubit.delete(existing.id),
      onSubmit: () => cubit.save(
        Goal(
          id: existing?.id ?? 0,
          name: _name.text.trim(),
          currency: _currency,
          targetMinor: parseMinor(_target.text)!,
          targetDate: _date,
        ),
      ),
      children: [
        NameField(controller: _name, label: context.l10n.goalName),
        CurrencyField(
          value: _currency,
          onChanged: existing == null
              ? (c) => setState(() => _currency = c)
              : null,
        ),
        AmountField(
          controller: _target,
          label: context.l10n.targetAmount,
          currency: _currency,
        ),
        DateField(
          value: date,
          label: context.l10n.targetDateOptional,
          // A saved date may already be in the past.
          first: date != null && date.isBefore(today) ? date : today,
          last: DateTime(today.year + 30),
          onChanged: (d) => setState(() => _date = d),
          onClear: () => setState(() => _date = null),
        ),
      ],
    );
  }
}
