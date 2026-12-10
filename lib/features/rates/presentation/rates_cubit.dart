import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/money.dart';
import '../data/rate_repository.dart';
import '../domain/rates.dart';

typedef RatesState = ({RateTable table, bool loading, bool failed});

class RatesCubit extends Cubit<RatesState> {
  RatesCubit(this._repository)
    : super((table: RateTable(const []), loading: false, failed: false)) {
    _subscription = _repository.watch().listen(
      (t) => emit((table: t, loading: state.loading, failed: state.failed)),
    );
  }
  final RateRepository _repository;
  late final StreamSubscription<RateTable> _subscription;

  Future<void> refresh(Currency reporting) => _run(() async {
    await _repository.refreshLatest();
    await _repository.fillHistory(reporting);
  });

  /// Call when transactions or the reporting currency change.
  Future<void> fillHistory(Currency reporting) =>
      _run(() => _repository.fillHistory(reporting));

  Future<void> _run(Future<void> Function() action) async {
    if (state.loading) return;
    emit((table: state.table, loading: true, failed: state.failed));
    var failed = false;
    try {
      await action();
    } on Object catch (e) {
      // Offline or an unexpected response: cached rates stay in use.
      debugPrint('Exchange rates not refreshed: $e');
      failed = true;
    }
    if (isClosed) return;
    emit((table: state.table, loading: false, failed: failed));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
