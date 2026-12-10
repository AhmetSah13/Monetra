import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/recurring.dart';

class RecurringCubit extends Cubit<List<RecurringRule>?> {
  RecurringCubit(this._repository) : super(null) {
    _subscription = _repository.watchAll().listen(emit);
  }
  final RecurringRepository _repository;
  late final StreamSubscription<List<RecurringRule>> _subscription;

  /// Saves and immediately records the rule if it is already due.
  Future<void> save(RecurringRule rule) async {
    await _repository.save(rule);
    await recordDue();
  }

  Future<void> delete(int id) => _repository.delete(id);
  Future<void> setActive(int id, {required bool active}) async {
    await _repository.setActive(id, DateTime.now(), active: active);
    await recordDue();
  }

  Future<int> recordDue() => _repository.recordDue(DateTime.now());

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
