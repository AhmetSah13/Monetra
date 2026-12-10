import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/ui.dart';
import '../../../l10n/app_localizations.dart';
import 'transaction_form.dart';
import 'transactions_bloc.dart';
import 'txn_tile.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final bloc = context.read<TransactionsBloc>();
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).navActivity)),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: context.l10n.addTransaction,
        onPressed: () => showSheet(context, const TransactionForm()),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (q) => bloc.add(TransactionsSearchChanged(q)),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              BlocBuilder<TransactionsBloc, TransactionsState>(
                buildWhen: (a, b) => a.filter != b.filter,
                builder: (_, state) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final (f, label) in [
                        (TxnFilter.all, context.l10n.all),
                        (TxnFilter.income, context.l10n.income),
                        (TxnFilter.expense, context.l10n.expenses),
                        (TxnFilter.transfer, context.l10n.transfers),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: state.filter == f,
                          onSelected: (_) =>
                              bloc.add(TransactionsFilterChanged(f)),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: BlocBuilder<TransactionsBloc, TransactionsState>(
                  builder: (context, state) {
                    if (state.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = state.visible(
                      (c) => c?.label(context.l10n) ?? context.l10n.transfer,
                    );
                    if (items.isEmpty) {
                      return state.all.isEmpty
                          ? EmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: context.l10n.noTxnsTitle,
                              message: context.l10n.noTxnsBody,
                            )
                          : EmptyState(
                              icon: Icons.search_off_rounded,
                              title: context.l10n.noMatch,
                              message: context.l10n.noMatchBody,
                            );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final t = items[i];
                        final newDay =
                            i == 0 ||
                            !DateUtils.isSameDay(items[i - 1].date, t.date);
                        return Column(
                          key: ValueKey(t.id),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (newDay)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  16,
                                  20,
                                  4,
                                ),
                                child: Text(
                                  fmt.date(t.date),
                                  style: context.text.labelLarge?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            Dismissible(
                              key: ValueKey(t.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: context.colors.errorContainer,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                child: Icon(
                                  Icons.delete_outline,
                                  color: context.colors.onErrorContainer,
                                ),
                              ),
                              // The database stream removes the row, so a
                              // rejected delete simply snaps back.
                              confirmDismiss: (_) async {
                                bloc.add(TransactionDeleted(t));
                                return false;
                              },
                              child: TxnTile(t),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
