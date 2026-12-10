import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../data/app_lock_service.dart';

/// Short trips to another app, such as the share sheet, do not re-lock.
const _lockAfter = Duration(seconds: 30);

typedef AppLockState = ({bool enabled, bool locked, AuthOutcome? problem});

class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit(this._service, {required bool enabled})
    : super((enabled: enabled, locked: enabled, problem: null));
  final AppLockService _service;
  bool _busy = false;

  bool get busy => _busy;

  void lock() {
    if (state.enabled) emit((enabled: true, locked: true, problem: null));
  }

  Future<void> unlock(String reason) async {
    final outcome = await _authenticate(reason);
    if (outcome == null) return;
    final ok = outcome == AuthOutcome.success;
    emit((enabled: state.enabled, locked: !ok, problem: ok ? null : outcome));
  }

  /// Both directions require authentication. Returns null when already busy.
  Future<AuthOutcome?> setEnabled(bool on, String reason) async {
    final outcome = await _authenticate(reason);
    if (outcome == AuthOutcome.success) {
      await _service.setEnabled(on);
      emit((enabled: on, locked: false, problem: null));
    }
    return outcome;
  }

  Future<AuthOutcome?> _authenticate(String reason) async {
    if (_busy) return null;
    _busy = true;
    try {
      return await _service.authenticate(reason);
    } finally {
      _busy = false;
    }
  }
}

extension on AuthOutcome {
  String text(AppLocalizations l) => switch (this) {
    AuthOutcome.success => l.done,
    AuthOutcome.cancelled => l.authCancelled,
    AuthOutcome.unavailable => l.authUnavailable,
    AuthOutcome.lockedOut => l.authLockedOut,
    AuthOutcome.failed => l.authFailed,
  };
}

/// Covers the whole app, dialogs included, while locked.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (context.read<AppLockCubit>().state.locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _unlock() {
    if (mounted) context.read<AppLockCubit>().unlock(context.l10n.unlockReason);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<AppLockCubit>();
    // The system prompt itself can pause the app.
    if (cubit.busy) return;
    if (state == AppLifecycleState.paused) _hiddenAt = DateTime.now();
    if (state == AppLifecycleState.resumed) {
      final hiddenAt = _hiddenAt;
      _hiddenAt = null;
      if (hiddenAt == null || !cubit.state.enabled) return;
      if (cubit.state.locked ||
          DateTime.now().difference(hiddenAt) > _lockAfter) {
        cubit.lock();
        _unlock();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppLockCubit>().state;
    return Stack(
      children: [
        Offstage(
          offstage: state.locked,
          child: ExcludeFocus(excluding: state.locked, child: widget.child),
        ),
        if (state.locked)
          Scaffold(
            body: EmptyState(
              icon: Icons.lock_outline_rounded,
              title: context.l10n.locked,
              message: state.problem?.text(context.l10n) ?? '',
              actions: [
                FilledButton(
                  onPressed: _unlock,
                  child: Text(context.l10n.unlock),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class AppLockTile extends StatelessWidget {
  const AppLockTile({super.key});

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: const Icon(Icons.fingerprint_rounded),
    title: Text(context.l10n.appLock),
    subtitle: Text(context.l10n.appLockHint),
    value: context.watch<AppLockCubit>().state.enabled,
    onChanged: (on) async {
      final l10n = context.l10n;
      final messenger = ScaffoldMessenger.of(context);
      final outcome = await context.read<AppLockCubit>().setEnabled(
        on,
        l10n.unlockReason,
      );
      if (outcome != null && outcome != AuthOutcome.success) {
        messenger.showSnackBar(SnackBar(content: Text(outcome.text(l10n))));
      }
    },
  );
}
