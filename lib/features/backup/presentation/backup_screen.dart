import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui.dart';
import '../data/backup_codec.dart';
import '../data/firebase_backup.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.backup)),
    body: FirebaseBackup.isConfigured
        ? const _Connected()
        : EmptyState(
            icon: Icons.cloud_off_outlined,
            title: context.l10n.backup,
            message: context.l10n.backupDisabled,
          ),
  );
}

class _Connected extends StatefulWidget {
  const _Connected();

  @override
  State<_Connected> createState() => _ConnectedState();
}

class _ConnectedState extends State<_Connected> {
  late final _service = context.read<FirebaseBackup>();
  late final _ready = _service.connect();
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _run(String failure, Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on BackupInvalid catch (e) {
      debugPrint('$e');
      if (mounted) _show(context.l10n.backupInvalid);
    } on Object catch (e) {
      debugPrint('Backup: $e');
      if (mounted) _show(failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _signIn({required bool create}) {
    if (!_form.currentState!.validate()) return;
    _run(context.l10n.signInFailed, () async {
      await _service.signIn(_email.text.trim(), _password.text, create: create);
      _password.clear();
    });
  }

  void _backUp() => _run(context.l10n.cloudFailed, () async {
    await _service.backUp();
    if (mounted) _show(context.l10n.backupDone);
  });

  void _restore() => _run(context.l10n.cloudFailed, () async {
    final found = await _service.fetch();
    if (!mounted) return;
    final l10n = context.l10n;
    if (found == null) return _show(l10n.noBackup);
    final (created, data) = found;
    final agreed = await confirm(
      context,
      title: l10n.restoreTitle,
      message: l10n.restoreBody(
        MaterialLocalizations.of(context).formatFullDate(created),
        '${data.accounts}',
        '${data.transactions}',
      ),
      action: l10n.replace,
    );
    if (!agreed) return;
    await _service.codec.restore(data);
    if (mounted) _show(l10n.restoreDone);
  });

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _ready,
    builder: (context, ready) {
      if (ready.hasError) {
        return Center(child: Text(context.l10n.cloudFailed));
      }
      if (ready.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      return StreamBuilder(
        stream: _service.email,
        builder: (context, email) => PageBody(
          children: [
            if (_busy) const LinearProgressIndicator(),
            const SizedBox(height: 8),
            if (email.data case final address?)
              _actions(address)
            else
              _signInForm(),
          ],
        ),
      );
    },
  );

  Widget _actions(String address) {
    final l10n = context.l10n;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (icon, title, hint, run) in [
            (
              Icons.cloud_upload_outlined,
              l10n.backUpNow,
              l10n.backUpNowHint,
              _backUp,
            ),
            (
              Icons.cloud_download_outlined,
              l10n.restoreBackup,
              l10n.restoreHint,
              _restore,
            ),
            (
              Icons.logout_rounded,
              l10n.signOut,
              l10n.signedInAs(address),
              () => _run(l10n.cloudFailed, _service.signOut),
            ),
          ])
            ListTile(
              enabled: !_busy,
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(hint),
              onTap: run,
            ),
        ],
      ),
    );
  }

  Widget _signInForm() {
    final l10n = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(l10n.backupHint),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.email),
            validator: (v) =>
                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
                ? null
                : l10n.invalidEmail,
          ),
          TextFormField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: l10n.password),
            validator: (v) =>
                (v ?? '').length < 6 ? l10n.invalidPassword : null,
          ),
          FilledButton(
            onPressed: _busy ? null : () => _signIn(create: false),
            child: Text(l10n.signIn),
          ),
          TextButton(
            onPressed: _busy ? null : () => _signIn(create: true),
            child: Text(l10n.signUp),
          ),
        ],
      ),
    );
  }
}
