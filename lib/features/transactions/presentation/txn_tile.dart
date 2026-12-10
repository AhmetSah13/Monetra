import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/ui.dart';
import '../../accounts/presentation/accounts_cubit.dart';
import '../domain/txn.dart';
import 'transaction_form.dart';
import 'transactions_bloc.dart';

extension CategoryStyle on TxnCategory {
  IconData get icon => switch (this) {
    TxnCategory.salary => Icons.payments_outlined,
    TxnCategory.freelance => Icons.laptop_mac_rounded,
    TxnCategory.investment => Icons.trending_up_rounded,
    TxnCategory.otherIncome => Icons.add_card_rounded,
    TxnCategory.groceries => Icons.shopping_basket_outlined,
    TxnCategory.dining => Icons.restaurant_rounded,
    TxnCategory.transport => Icons.directions_bus_rounded,
    TxnCategory.housing => Icons.cottage_outlined,
    TxnCategory.utilities => Icons.bolt_rounded,
    TxnCategory.health => Icons.favorite_outline_rounded,
    TxnCategory.shopping => Icons.shopping_bag_outlined,
    TxnCategory.entertainment => Icons.theaters_rounded,
    TxnCategory.education => Icons.school_outlined,
    TxnCategory.otherExpense => Icons.category_outlined,
  };

  Color get color => switch (this) {
    TxnCategory.salary || TxnCategory.otherIncome => const Color(0xFF10A074),
    TxnCategory.freelance => const Color(0xFF0E9AA7),
    TxnCategory.investment => const Color(0xFF5B8C2A),
    TxnCategory.groceries => const Color(0xFF22A06B),
    TxnCategory.dining => const Color(0xFFE0782F),
    TxnCategory.transport => const Color(0xFF3B82F6),
    TxnCategory.housing => const Color(0xFF6C6FD8),
    TxnCategory.utilities => const Color(0xFFC99A13),
    TxnCategory.health => const Color(0xFFE05274),
    TxnCategory.shopping => const Color(0xFFB45BCF),
    TxnCategory.entertainment => const Color(0xFF14A3B8),
    TxnCategory.education => const Color(0xFF8B6B4E),
    TxnCategory.otherExpense => const Color(0xFF7A889C),
  };
}

class TxnTile extends StatelessWidget {
  const TxnTile(this.txn, {super.key, this.perAccount = false});
  final Txn txn;

  /// Shows transfers as signed movements of one account.
  final bool perAccount;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final accounts = context.watch<AccountsCubit>().state ?? const [];
    String nameOf(int? id) =>
        accounts.where((a) => a.id == id).firstOrNull?.name ?? '—';

    final transfer = txn.type.isTransfer;
    final category = txn.category;
    final color = category?.color ?? context.colors.onSurfaceVariant;
    final String subtitle;
    if (transfer) {
      final other = context
          .read<TransactionsBloc>()
          .state
          .all
          .where((t) => t.transferId == txn.transferId && t.type != txn.type)
          .firstOrNull;
      final (from, to) = txn.type == TxnType.transferOut
          ? (txn, other)
          : (other, txn);
      subtitle = '${nameOf(from?.accountId)} → ${nameOf(to?.accountId)}';
    } else {
      subtitle = '${category?.label(context.l10n)} · ${nameOf(txn.accountId)}';
    }
    final neutral = transfer && !perAccount;
    final sign = neutral ? '' : (txn.type.isInflow ? '+' : '−');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: IconBadge(
        category?.icon ?? Icons.swap_horiz_rounded,
        color: color,
      ),
      title: Text(
        txn.note.isNotEmpty
            ? txn.note
            : category?.label(context.l10n) ?? context.l10n.transfer,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        perAccount ? '${fmt.date(txn.date)} · $subtitle' : subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '$sign${fmt.money(txn.amountMinor, txn.currency)}',
        style: context.text.titleSmall?.copyWith(
          fontFeatures: tabular,
          fontWeight: FontWeight.w700,
          color: txn.type == TxnType.income
              ? context.incomeColor
              : context.colors.onSurface,
        ),
      ),
      onTap: () async {
        if (!transfer) return showSheet(context, TransactionForm(txn: txn));
        final bloc = context.read<TransactionsBloc>();
        if (await confirm(
          context,
          title: context.l10n.deleteTransferTitle,
          message: context.l10n.deleteTransferBody,
          action: context.l10n.delete,
        )) {
          bloc.add(TransactionDeleted(txn));
        }
      },
    );
  }
}
