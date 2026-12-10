import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/goal.dart';
import '../domain/goal_repository.dart';

class GoalsCubit extends Cubit<List<Goal>?> {
  GoalsCubit(this._repository) : super(null) {
    _subscription = _repository.watchAll().listen(emit);
  }
  final GoalRepository _repository;
  late final StreamSubscription<List<Goal>> _subscription;

  Future<void> save(Goal goal) => _repository.save(goal);
  Future<void> contribute(int id, int deltaMinor) =>
      _repository.contribute(id, deltaMinor);
  Future<void> delete(int id) => _repository.delete(id);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
