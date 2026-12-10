import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../../transactions/domain/txn.dart';
import '../domain/rates.dart';
import 'rates_cubit.dart';

/// Approximate combined balance at current rates. Hidden for one currency.
class EstimateCard extends StatelessWidget {
  const EstimateCard(this.totals, {super.key});
  final Map<Currency, int> totals;

  @override
  Widget build(BuildContext context) {
    final target = context.watch<SettingsCubit>().state.currency;
    final rates = context.watch<RatesCubit>().state.table;
    if (!totals.keys.any((c) => c != target)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final fmt = context.fmt;
    final e = BalanceEstimate.of(totals, target, rates, DateTime.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        onTap: () => context.push('/settings/rates'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.estimatedTotal(target.code), style: muted),
            if (e.day == null)
              Text(l10n.rateUnavailable)
            else ...[
              Text(
                '≈ ${fmt.money(e.minor, target)}',
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabular,
                ),
              ),
              Text(
                l10n.estimateNote(fmt.date(e.day!)) +
                    (e.stale ? ' · ${l10n.staleSuffix}' : ''),
                style: e.stale ? _warning(context) : muted,
              ),
              if (e.missing.isNotEmpty)
                Text(
                  l10n.excludedNote(e.missing.map((c) => c.code).join(', ')),
                  style: _warning(context),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

TextStyle? _warning(BuildContext context) =>
    context.text.bodySmall?.copyWith(color: context.expenseColor);

/// Income and expenses of every currency at the rate of each transaction date.
class ConvertedFlowCard extends StatelessWidget {
  const ConvertedFlowCard(
    this.txns, {
    super.key,
    required this.from,
    required this.until,
  });
  final List<Txn> txns;
  final DateTime from;
  final DateTime until;

  @override
  Widget build(BuildContext context) {
    final target = context.watch<SettingsCubit>().state.currency;
    final flow = ConvertedFlow.of(
      txns,
      target,
      context.watch<RatesCubit>().state.table,
      from: from,
      until: until,
    );
    if (!flow.hasForeign) return const SizedBox.shrink();
    final l10n = context.l10n;
    final fmt = context.fmt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.convertedTitle(target.code)),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final (label, minor) in [
                (l10n.income, flow.incomeMinor),
                (l10n.expenses, flow.expenseMinor),
                (l10n.net, flow.incomeMinor - flow.expenseMinor),
              ])
                Row(
                  children: [
                    Expanded(child: Text(label)),
                    Text(
                      '≈ ${fmt.money(minor, target)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFeatures: tabular,
                      ),
                    ),
                  ],
                ),
              if (flow.excluded > 0)
                Text(
                  l10n.txnsExcluded('${flow.excluded}'),
                  style: _warning(context),
                ),
              Text(
                l10n.convertedNote,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RatesScreen extends StatelessWidget {
  const RatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final target = context.watch<SettingsCubit>().state.currency;
    final state = context.watch<RatesCubit>().state;
    final number = NumberFormat(
      '#,##0.0000',
      context.read<SettingsCubit>().state.numberStyle.locale,
    );
    final rates = {
      for (final c in Currency.values)
        if (c != target) c: state.table.latest(c, target),
    };
    final day = rates.values.nonNulls.map((r) => r.day).firstOrNull;
    final stale = rates.values.nonNulls.any((r) => r.isStale(DateTime.now()));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exchangeRates),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: state.loading
                ? null
                : () => context.read<RatesCubit>().refresh(target),
          ),
        ],
      ),
      body: PageBody(
        children: [
          if (state.loading) const LinearProgressIndicator(),
          if (state.failed)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l10n.ratesOffline, style: _warning(context)),
            ),
          if (stale)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l10n.ratesStale, style: _warning(context)),
            ),
          SectionHeader(
            day == null ? l10n.exchangeRates : l10n.rateDate(fmt.date(day)),
          ),
          if (day == null)
            AppCard(child: Text(l10n.rateUnavailable))
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final MapEntry(key: c, value: rate) in rates.entries)
                    ListTile(
                      leading: IconBadge(
                        Icons.currency_exchange_rounded,
                        color: context.colors.primary,
                      ),
                      title: Text('1 ${c.code}'),
                      trailing: Text(
                        rate == null
                            ? '—'
                            // Display only; conversion uses exact integers.
                            : '${number.format(rate.tenThousandths / 10000)} '
                                  '${target.code}',
                        style: context.text.titleMedium?.copyWith(
                          fontFeatures: tabular,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(
            l10n.ratesSource,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
