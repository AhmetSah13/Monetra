import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/finance_exception.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_cubit.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../domain/txn.dart';
import 'transactions_bloc.dart';
import 'txn_tile.dart';

enum _Mode { expense, income, transfer }

class TransactionForm extends StatefulWidget {
  const TransactionForm({super.key, this.txn, this.accountId});
  final Txn? txn;
  final int? accountId;

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late _Mode _mode;
  late DateTime _date;
  int? _accountId;
  int? _toId;
  TxnCategory? _category;

  @override
  void initState() {
    super.initState();
    final txn = widget.txn;
    final locale = context.read<SettingsCubit>().state.numberStyle.locale;
    _amount = TextEditingController(
      text: txn == null ? '' : formatMinor(txn.amountMinor, locale: locale),
    );
    _note = TextEditingController(text: txn?.note);
    _mode = txn?.type == TxnType.income ? _Mode.income : _Mode.expense;
    _date = txn?.date ?? DateTime.now();
    _category = txn?.category;
    final active = context.read<AccountsCubit>().state!.where(
      (a) => !a.archived,
    );
    _accountId = txn?.accountId ?? widget.accountId ?? active.firstOrNull?.id;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(Account account) async {
    final minor = parseMinor(_amount.text)!;
    final note = _note.text.trim();
    if (_mode != _Mode.transfer && _category == null) {
      throw const FinanceException(FinanceError.chooseCategory);
    }
    final bloc = context.read<TransactionsBloc>();
    final previous = bloc.state.feedback;
    final outcome = bloc.stream
        .map((s) => s.feedback)
        .firstWhere((f) => !identical(f, previous));
    if (_mode == _Mode.transfer) {
      bloc.add(
        TransferSubmitted(
          fromId: account.id,
          toId: _toId!,
          amountMinor: minor,
          date: _date,
          note: note,
        ),
      );
    } else {
      bloc.add(
        TransactionSubmitted(
          Txn(
            id: widget.txn?.id ?? 0,
            accountId: account.id,
            type: _mode == _Mode.income ? TxnType.income : TxnType.expense,
            amountMinor: minor,
            currency: account.currency,
            category: _category,
            note: note,
            date: _date,
          ),
        ),
      );
    }
    if (await outcome case TxnFailed(:final error)) {
      throw error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final accounts = context
        .watch<AccountsCubit>()
        .state!
        .where((a) => !a.archived || a.id == widget.txn?.accountId)
        .toList();
    final account = accounts.where((a) => a.id == _accountId).firstOrNull;
    if (account == null) {
      return EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: context.l10n.noActiveAccount,
        message: context.l10n.noActiveAccountBody,
      );
    }
    final targets = accounts
        .where((a) => a.id != account.id && a.currency == account.currency)
        .toList();
    if (!targets.any((a) => a.id == _toId)) _toId = null;

    DropdownButtonFormField<int> picker(
      String label,
      List<Account> options,
      int? value,
      ValueChanged<int?> onChanged,
    ) => DropdownButtonFormField<int>(
      key: ValueKey('$label-${account.currency}-${options.length}-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final a in options)
          DropdownMenuItem(
            value: a.id,
            child: Text(
              '${a.name} · ${fmt.money(a.balanceMinor, a.currency)}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) => setState(() => onChanged(v)),
      validator: (v) => v == null ? context.l10n.chooseAccount : null,
    );

    final editing = widget.txn != null;
    final now = DateTime.now();
    return FormSheet(
      title: editing
          ? context.l10n.editTransaction
          : context.l10n.newTransaction,
      onSubmit: () => _submit(account),
      onDelete: editing
          ? () => context.read<TransactionsBloc>().add(
              TransactionDeleted(widget.txn!),
            )
          : null,
      children: [
        SegmentedButton<_Mode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: _Mode.expense,
              label: Text(context.l10n.expense),
            ),
            ButtonSegment(
              value: _Mode.income,
              label: Text(context.l10n.income),
            ),
            if (!editing)
              ButtonSegment(
                value: _Mode.transfer,
                label: Text(context.l10n.transfer),
              ),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() {
            _mode = s.single;
            _category = null;
          }),
        ),
        AmountField(
          controller: _amount,
          label: context.l10n.amount,
          currency: account.currency,
          autofocus: !editing,
        ),
        picker(
          _mode == _Mode.transfer ? context.l10n.from : context.l10n.account,
          accounts,
          account.id,
          (v) => _accountId = v,
        ),
        if (_mode == _Mode.transfer) ...[
          picker(context.l10n.to, targets, _toId, (v) => _toId = v),
          if (targets.isEmpty)
            Text(context.l10n.noOtherAccount(account.currency.code)),
        ] else
          Wrap(
            spacing: 8,
            children: [
              for (final c in TxnCategory.forIncome(_mode == _Mode.income))
                ChoiceChip(
                  showCheckmark: false,
                  avatar: Icon(c.icon, size: 18, color: c.color),
                  label: Text(c.label(context.l10n)),
                  selected: c == _category,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
        DateField(
          value: _date,
          first: DateTime(now.year - 10),
          last: now,
          onChanged: (d) => setState(() => _date = d),
        ),
        TextFormField(
          controller: _note,
          maxLength: 80,
          decoration: InputDecoration(
            labelText: context.l10n.noteOptional,
            counterText: '',
          ),
        ),
      ],
    );
  }
}
