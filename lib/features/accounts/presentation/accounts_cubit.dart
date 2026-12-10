import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/account.dart';
import '../domain/account_repository.dart';

/// State is null until the first database snapshot arrives.
class AccountsCubit extends Cubit<List<Account>?> {
  AccountsCubit(this._repository) : super(null) {
    _subscription = _repository.watchAll().listen(emit);
  }
  final AccountRepository _repository;
  late final StreamSubscription<List<Account>> _subscription;

  Future<void> save(Account account) => _repository.save(account);
  Future<void> setArchived(int id, {required bool archived}) =>
      _repository.setArchived(id, archived: archived);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
