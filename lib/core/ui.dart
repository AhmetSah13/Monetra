import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../features/settings/domain/app_preferences.dart';
import '../features/settings/presentation/settings_cubit.dart';
import '../l10n/app_localizations.dart';
import 'finance_exception.dart';
import 'labels.dart';
import 'money.dart';

export 'labels.dart';

/// Formats values according to the user's preferences.
class Fmt {
  const Fmt(this._prefs);
  final AppPreferences _prefs;

  String plain(int minor) =>
      formatMinor(minor, locale: _prefs.numberStyle.locale);
  String money(int minor, Currency c) {
    final text = plain(minor);
    return minor < 0 ? '−${c.symbol}${text.substring(1)}' : '${c.symbol}$text';
  }

  String date(DateTime d) => DateFormat(_prefs.dateStyle.pattern).format(d);
  String month(DateTime d) => DateFormat('MMMM yyyy').format(d);

  /// Display only, for example 52% or %52.
  String percent(double ratio) => NumberFormat.percentPattern().format(ratio);

  /// Chart labels only, where rounding is acceptable.
  String compact(num minor) => NumberFormat.compact().format(minor / 100);
}

extension FmtContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Rebuilds on preference changes; call from build methods only.
  Fmt get fmt => Fmt(watch<SettingsCubit>().state);
}

const tabular = [FontFeature.tabularFigures()];

/// Scrolling page body, centred and width-limited on large screens.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: children,
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
    child: SizedBox(
      height: 36,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const [],
  });
  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBadge(icon, color: context.colors.primary, size: 64),
          const SizedBox(height: 16),
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          ...actions,
        ],
      ),
    ),
  );
}

class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, required this.color, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(size * .32),
    ),
    child: Icon(icon, color: color, size: size * .52),
  );
}

/// Money that counts to its new value when it changes.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney(this.minor, this.currency, {super.key, this.style});
  final int minor;
  final Currency currency;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: minor),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          fmt.money(value, currency),
          style: (style ?? const TextStyle()).copyWith(fontFeatures: tabular),
        ),
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.clamp(0, 1)),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => LinearProgressIndicator(
      value: v,
      minHeight: 8,
      color: color,
      backgroundColor: context.colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
    ),
  );
}

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    required this.currency,
    this.allowZero = false,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final String label;
  final Currency currency;
  final bool allowZero;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
    style: context.text.titleLarge?.copyWith(fontFeatures: tabular),
    decoration: InputDecoration(
      labelText: label,
      prefixText: '${currency.symbol} ',
    ),
    validator: (v) => parseMinor(v ?? '', allowZero: allowZero) == null
        ? context.l10n.invalidAmount
        : null,
  );
}

class NameField extends StatelessWidget {
  const NameField({super.key, required this.controller, required this.label});
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    maxLength: 40,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator: (v) => (v ?? '').trim().isEmpty ? context.l10n.enterName : null,
  );
}

class CurrencyField extends StatelessWidget {
  const CurrencyField({super.key, required this.value, this.onChanged});
  final Currency value;

  /// Null renders the field read-only.
  final ValueChanged<Currency>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<Currency>(
    initialValue: value,
    decoration: InputDecoration(labelText: context.l10n.currency),
    items: [
      for (final c in Currency.values)
        DropdownMenuItem(value: c, child: Text('${c.code}  ${c.symbol}')),
    ],
    onChanged: onChanged == null ? null : (c) => onChanged!(c!),
  );
}

Future<void> showSheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (_) => child,
    );

/// Validating form in a bottom sheet. Closes on success and shows
/// [FinanceException] messages inline.
class FormSheet extends StatefulWidget {
  const FormSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSubmit,
    this.submitLabel,
    this.onDelete,
  });
  final String title;
  final List<Widget> children;
  final Future<void> Function() onSubmit;
  final String? submitLabel;
  final VoidCallback? onDelete;

  @override
  State<FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<FormSheet> {
  final _form = GlobalKey<FormState>();
  String? _error;
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
      if (mounted) Navigator.pop(context);
    } on FinanceException catch (e) {
      if (mounted) setState(() => _error = e.text(context.l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.title, style: context.text.titleLarge),
              ),
              if (widget.onDelete case final onDelete?)
                IconButton(
                  tooltip: context.l10n.delete,
                  color: context.colors.error,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    Navigator.pop(context);
                    onDelete();
                  },
                ),
            ],
          ),
          ...widget.children,
          if (_error case final error?)
            Text(error, style: TextStyle(color: context.colors.error)),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(widget.submitLabel ?? context.l10n.save),
          ),
        ],
      ),
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.label,
    this.onClear,
    this.icon = Icons.calendar_today_outlined,
  });
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime first;
  final DateTime last;
  final String? label;
  final IconData icon;

  /// When set, a chosen date can be removed again.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: value ?? first,
        firstDate: first,
        lastDate: last,
      );
      if (picked != null) onChanged(picked);
    },
    child: InputDecorator(
      isEmpty: value == null,
      decoration: InputDecoration(
        labelText: label ?? context.l10n.date,
        suffixIcon: value != null && onClear != null
            ? IconButton(
                tooltip: context.l10n.clearDate,
                icon: const Icon(Icons.close_rounded),
                onPressed: onClear,
              )
            : Icon(icon),
      ),
      child: Text(value == null ? '' : context.fmt.date(value!)),
    ),
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
