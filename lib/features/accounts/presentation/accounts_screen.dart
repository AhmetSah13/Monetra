import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../domain/account.dart';
import 'accounts_cubit.dart';

extension AccountTypeStyle on AccountType {
  IconData get icon => switch (this) {
    AccountType.cash => Icons.wallet_rounded,
    AccountType.bank => Icons.account_balance_rounded,
    AccountType.savings => Icons.savings_outlined,
  };
}

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<AccountsCubit>().state;
    final fmt = context.fmt;
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).navAccounts)),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: context.l10n.addAccount,
        onPressed: () => showSheet(context, const AccountForm()),
        child: const Icon(Icons.add),
      ),
      body: switch (accounts) {
        null => const Center(child: CircularProgressIndicator()),
        [] => EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: context.l10n.noAccounts,
          message: context.l10n.noAccountsBody,
        ),
        _ => PageBody(
          children: [
            AppCard(
              child: Column(
                spacing: 8,
                children: [
                  for (final MapEntry(:key, :value) in totalsByCurrency(
                    accounts,
                  ).entries)
                    Row(
                      children: [
                        Expanded(child: Text(context.l10n.totalIn(key.code))),
                        Text(
                          fmt.money(value, key),
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: tabular,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            for (final (title, archived) in [
              (context.l10n.active, false),
              (context.l10n.archived, true),
            ])
              if (accounts.any((a) => a.archived == archived)) ...[
                SectionHeader(title),
                for (final a in accounts.where((a) => a.archived == archived))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Opacity(
                      opacity: archived ? .65 : 1,
                      child: _AccountCard(a),
                    ),
                  ),
              ],
          ],
        ),
      },
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard(this.account);
  final Account account;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.go('/accounts/${account.id}'),
    child: Row(
      spacing: 14,
      children: [
        IconBadge(account.type.icon, color: context.colors.primary, size: 48),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${account.type.label(context.l10n)} · ${account.currency.code}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(
          context.fmt.money(account.balanceMinor, account.currency),
          style: context.text.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: tabular,
            color: account.balanceMinor < 0 ? context.expenseColor : null,
          ),
        ),
      ],
    ),
  );
}

class AccountForm extends StatefulWidget {
  const AccountForm({super.key, this.account});
  final Account? account;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  late final _name = TextEditingController(text: widget.account?.name);
  late final TextEditingController _opening;
  late AccountType _type = widget.account?.type ?? AccountType.bank;
  late Currency _currency;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<SettingsCubit>().state;
    _currency = widget.account?.currency ?? prefs.currency;
    _opening = TextEditingController(
      text: formatMinor(
        widget.account?.openingMinor ?? 0,
        locale: prefs.numberStyle.locale,
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.account;
    return FormSheet(
      title: existing == null
          ? context.l10n.newAccount
          : context.l10n.editAccount,
      onSubmit: () => context.read<AccountsCubit>().save(
        Account(
          id: existing?.id ?? 0,
          name: _name.text.trim(),
          type: _type,
          currency: _currency,
          openingMinor: parseMinor(_opening.text, allowZero: true)!,
        ),
      ),
      children: [
        NameField(controller: _name, label: context.l10n.accountName),
        SegmentedButton<AccountType>(
          showSelectedIcon: false,
          segments: [
            for (final t in AccountType.values)
              ButtonSegment(
                value: t,
                label: Text(t.label(context.l10n)),
                icon: Icon(t.icon),
              ),
          ],
          selected: {_type},
          onSelectionChanged: (s) => setState(() => _type = s.single),
        ),
        // Changing the currency would silently redefine existing amounts.
        CurrencyField(
          value: _currency,
          onChanged: existing == null
              ? (c) => setState(() => _currency = c)
              : null,
        ),
        AmountField(
          controller: _opening,
          label: context.l10n.openingBalance,
          currency: _currency,
          allowZero: true,
        ),
      ],
    );
  }
}
