import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/ui.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_cubit.dart';
import '../../budgets/domain/budget.dart';
import '../../budgets/presentation/budgets_cubit.dart';
import '../../rates/domain/rates.dart' show dayKey;
import '../../settings/presentation/settings_cubit.dart';
import '../../transactions/presentation/transactions_bloc.dart';
import '../domain/csv_report.dart';
import '../domain/monthly_pdf.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _month = DateUtils.dateOnly(DateTime.now()).copyWith(day: 1);
  bool _busy = false;

  Future<void> _share(String name, Future<List<int>> Function() build) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.exportFailed;
    setState(() => _busy = true);
    try {
      final bytes = await build();
      final XFile file;
      if (kIsWeb) {
        // Browsers have no file system; without a share sheet they download.
        file = XFile.fromData(Uint8List.fromList(bytes), name: name);
      } else {
        final dir = await getTemporaryDirectory();
        file = XFile('${dir.path}/$name');
        await File(file.path).writeAsBytes(bytes);
      }
      await SharePlus.instance.share(
        ShareParams(files: [file], fileNameOverrides: kIsWeb ? [name] : null),
      );
    } on Object catch (e) {
      debugPrint('Export failed: $e');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _csv() {
    final l10n = context.l10n;
    final txns = context.read<TransactionsBloc>().state.all;
    final accounts = context.read<AccountsCubit>().state ?? const <Account>[];
    return _share(
      'monetra-${dayKey(DateTime.now())}.csv',
      () async => utf8.encode(
        buildCsv(txns, {for (final a in accounts) a.id: a.name}, l10n),
      ),
    );
  }

  Future<void> _pdf(String monthLabel) {
    final l10n = context.l10n;
    final txns = context.read<TransactionsBloc>().state.all;
    final budgets = context.read<BudgetsCubit>().state ?? const <Budget>[];
    final locale = context.read<SettingsCubit>().state.numberStyle.locale;
    Future<pw.Font> font(String name) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/$name.ttf'));
    return _share(
      'monetra-${monthKey(_month)}.pdf',
      () async => buildMonthlyPdf(
        month: _month,
        monthLabel: monthLabel,
        txns: txns,
        budgets: budgets,
        l: l10n,
        numberLocale: locale,
        regular: await font('roboto-regular'),
        bold: await font('roboto-bold'),
      ),
    );
  }

  void _shift(int by) =>
      setState(() => _month = DateUtils.addMonthsToMonthDate(_month, by));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = context.fmt.month(_month);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reports)),
      body: PageBody(
        children: [
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              enabled: !_busy,
              leading: const Icon(Icons.table_chart_outlined),
              title: Text(l10n.exportCsv),
              subtitle: Text(l10n.exportCsvHint),
              trailing: const Icon(Icons.ios_share_rounded),
              onTap: _csv,
            ),
          ),
          SectionHeader(l10n.monthlyPdf),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.previousMonth,
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(child: Text(label, textAlign: TextAlign.center)),
                    IconButton(
                      tooltip: l10n.nextMonth,
                      onPressed: () => _shift(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(l10n.reportTitle),
                  subtitle: Text(l10n.monthlyPdfHint),
                  trailing: const Icon(Icons.ios_share_rounded),
                  onTap: () => _pdf(label),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
