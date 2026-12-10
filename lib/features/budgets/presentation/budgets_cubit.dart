import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/budget.dart';
import '../domain/budget_repository.dart';

class BudgetsCubit extends Cubit<List<Budget>?> {
  BudgetsCubit(this._repository) : super(null) {
    _subscription = _repository.watchAll().listen(emit);
  }
  final BudgetRepository _repository;
  late final StreamSubscription<List<Budget>> _subscription;

  Future<void> save(Budget budget) => _repository.save(budget);
  Future<void> delete(int id) => _repository.delete(id);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
