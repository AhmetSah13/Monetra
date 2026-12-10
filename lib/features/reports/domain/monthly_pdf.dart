import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/labels.dart';
import '../../../core/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../analytics/domain/summary.dart';
import '../../budgets/domain/budget.dart';
import '../../transactions/domain/txn.dart';

/// One section per currency; amounts in different currencies are never summed.
Future<Uint8List> buildMonthlyPdf({
  required DateTime month,
  required String monthLabel,
  required List<Txn> txns,
  required List<Budget> budgets,
  required AppLocalizations l,
  required String? numberLocale,
  required pw.Font regular,
  required pw.Font bold,
}) {
  final from = DateTime(month.year, month.month);
  final until = DateTime(month.year, month.month + 1);
  final active = [
    for (final t in txns)
      if (!t.type.isTransfer && monthKey(t.date) == monthKey(month)) t,
  ];
  final monthBudgets = budgets.where((b) => b.month == monthKey(month));
  const navy = PdfColor.fromInt(0xFF0B1B33);
  const green = PdfColor.fromInt(0xFF047857);
  const grey = PdfColor.fromInt(0xFF5B6B82);

  pw.Widget title(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
        color: green,
      ),
    ),
  );
  pw.Widget table(List<String> headers, List<List<String>> rows) {
    final alignments = {
      0: pw.Alignment.centerLeft,
      for (var i = 1; i < headers.length; i++) i: pw.Alignment.centerRight,
    };
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      border: null,
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: navy),
      cellStyle: const pw.TextStyle(fontSize: 10),
      rowDecoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColors.grey300, width: .5),
        ),
      ),
      headerAlignments: alignments,
      cellAlignments: alignments,
    );
  }

  final doc = pw.Document(
    title: l.reportTitle,
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );
  final sections = <pw.Widget>[];
  for (final c in Currency.values) {
    final budgetsHere = monthBudgets.where((b) => b.currency == c);
    if (!active.any((t) => t.currency == c) && budgetsHere.isEmpty) continue;
    String money(int minor) =>
        '${formatMinor(minor, locale: numberLocale)} ${c.code}';
    final s = MonthSummary.of(active, c, month);
    final spending = spendingByCategory(active, c, from: from, until: until);
    sections.addAll([
      pw.SizedBox(height: 16),
      pw.Text(
        c.code,
        style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 6),
      table(
        [l.income, l.expenses, l.net],
        [
          [money(s.incomeMinor), money(s.expenseMinor), money(s.netMinor)],
        ],
      ),
      if (spending.isNotEmpty) ...[
        title(l.spendingByCategory),
        table(
          [l.category, l.amount],
          [
            for (final e in spending) [e.key.label(l), money(e.value)],
          ],
        ),
      ],
      if (budgetsHere.isNotEmpty) ...[
        title(l.budgetSummary),
        table(
          [l.category, l.limit, l.spent, l.remaining],
          [
            for (final p in budgetsHere.map(
              (b) => BudgetProgress.of(b, active),
            ))
              [
                p.budget.category.label(l),
                money(p.budget.limitMinor),
                money(p.spentMinor),
                money(p.remainingMinor),
              ],
          ],
        ),
      ],
    ]);
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      header: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Monetra',
            style: const pw.TextStyle(color: green, fontSize: 11),
          ),
          pw.Text(
            l.reportTitle,
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: navy,
            ),
          ),
          pw.Text(monthLabel, style: const pw.TextStyle(color: grey)),
        ],
      ),
      footer: (_) => pw.Text(
        l.reportFooter,
        style: const pw.TextStyle(color: grey, fontSize: 8),
      ),
      build: (_) => sections.isEmpty
          ? [
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 24),
                child: pw.Text(l.reportEmpty),
              ),
            ]
          : sections,
    ),
  );
  return doc.save();
}
