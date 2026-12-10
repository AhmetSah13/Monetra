import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/ui.dart';
import '../../transactions/presentation/transaction_form.dart';
import '../../transactions/presentation/transactions_bloc.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../domain/account.dart';
import 'accounts_cubit.dart';
import 'accounts_screen.dart';

class AccountDetailScreen extends StatelessWidget {
  const AccountDetailScreen({super.key, required this.id});
  final int id;

  Future<void> _toggleArchive(BuildContext context, Account account) async {
    final cubit = context.read<AccountsCubit>();
    if (account.archived ||
        await confirm(
          context,
          title: context.l10n.archiveTitle(account.name),
          message: context.l10n.archiveBody,
          action: context.l10n.archive,
        )) {
      await cubit.setArchived(id, archived: !account.archived);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context
        .watch<AccountsCubit>()
        .state
        ?.where((a) => a.id == id)
        .firstOrNull;
    if (account == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.search_off_rounded,
          title: context.l10n.accountNotFound,
          message: context.l10n.mayBeRemoved,
        ),
      );
    }
    final txns = context
        .watch<TransactionsBloc>()
        .state
        .all
        .where((t) => t.accountId == id)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          if (!account.archived)
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  showSheet(context, AccountForm(account: account)),
            ),
          IconButton(
            tooltip: account.archived
                ? context.l10n.restore
                : context.l10n.archive,
            icon: Icon(
              account.archived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
            ),
            onPressed: () => _toggleArchive(context, account),
          ),
        ],
      ),
      floatingActionButton: account.archived
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: context.l10n.addTransaction,
              onPressed: () =>
                  showSheet(context, TransactionForm(accountId: id)),
              child: const Icon(Icons.add),
            ),
      body: PageBody(
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.archived
                      ? context.l10n.archivedReadOnly
                      : context.l10n.typeBalance(
                          account.type.label(context.l10n),
                        ),
                ),
                AnimatedMoney(
                  account.balanceMinor,
                  account.currency,
                  style: context.text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          SectionHeader(context.l10n.history),
          if (txns.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.l10n.noAccountTxns),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [for (final t in txns) TxnTile(t, perAccount: true)],
              ),
            ),
        ],
      ),
    );
  }
}
