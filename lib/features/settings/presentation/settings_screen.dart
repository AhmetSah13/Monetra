import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database.dart';
import '../../../core/demo_data.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../security/presentation/app_lock.dart';
import '../domain/app_preferences.dart';
import 'settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _replaceData(
    BuildContext context, {
    required String title,
    required Future<void> Function() action,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.done;
    if (!await confirm(
      context,
      title: title,
      message: context.l10n.eraseWarning,
      action: context.l10n.continueLabel,
    )) {
      return;
    }
    await action();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final prefs = context.watch<SettingsCubit>().state;
    final now = DateTime.now();

    Widget picker<T>(
      String label,
      T value,
      Map<T, String> options,
      ValueChanged<T> onChanged,
    ) => ListTile(
      title: Text(label),
      trailing: DropdownButton<T>(
        value: value,
        underline: const SizedBox.shrink(),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) => onChanged(v as T),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).settings)),
      body: PageBody(
        children: [
          SectionHeader(context.l10n.appearance),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(Icons.brightness_auto_outlined),
                label: Text(context.l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode_outlined),
                label: Text(context.l10n.themeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode_outlined),
                label: Text(context.l10n.themeDark),
              ),
            ],
            selected: {prefs.themeMode},
            onSelectionChanged: (s) =>
                cubit.update(prefs.copyWith(themeMode: s.single)),
          ),
          SectionHeader(context.l10n.formats),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                picker(context.l10n.language, prefs.language, {
                  AppLanguage.system: context.l10n.languageSystem,
                  AppLanguage.english: 'English',
                  AppLanguage.turkish: 'Türkçe',
                }, (l) => cubit.update(prefs.copyWith(language: l))),
                picker(context.l10n.mainCurrency, prefs.currency, {
                  for (final c in Currency.values) c: '${c.code} ${c.symbol}',
                }, (c) => cubit.update(prefs.copyWith(currency: c))),
                picker(context.l10n.numbers, prefs.numberStyle, {
                  for (final n in NumberStyle.values)
                    n: n.locale == null ? context.l10n.automatic : n.sample,
                }, (n) => cubit.update(prefs.copyWith(numberStyle: n))),
                picker(context.l10n.dates, prefs.dateStyle, {
                  for (final d in DateStyle.values)
                    d: DateFormat(d.pattern).format(now),
                }, (d) => cubit.update(prefs.copyWith(dateStyle: d))),
              ],
            ),
          ),
          if (!kIsWeb) ...[
            SectionHeader(context.l10n.security),
            const AppCard(padding: EdgeInsets.zero, child: AppLockTile()),
          ],
          SectionHeader(context.l10n.data),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (path, icon, title, subtitle) in [
                  (
                    'rates',
                    Icons.currency_exchange_rounded,
                    context.l10n.exchangeRates,
                    null,
                  ),
                  (
                    'reports',
                    Icons.description_outlined,
                    context.l10n.reports,
                    null,
                  ),
                  (
                    'backup',
                    Icons.cloud_outlined,
                    context.l10n.backup,
                    context.l10n.backupHint,
                  ),
                ])
                  ListTile(
                    leading: Icon(icon),
                    title: Text(title),
                    subtitle: subtitle == null ? null : Text(subtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/settings/$path'),
                  ),
                ListTile(
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: Text(context.l10n.loadDemo),
                  subtitle: Text(context.l10n.demoSubtitle),
                  onTap: () => _replaceData(
                    context,
                    title: context.l10n.loadDemoTitle,
                    action: context.read<DemoData>().load,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: Text(context.l10n.eraseAll),
                  onTap: () => _replaceData(
                    context,
                    title: context.l10n.eraseAllTitle,
                    action: context.read<AppDatabase>().eraseAll,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
