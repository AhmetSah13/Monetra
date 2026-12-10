import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/finance_exception.dart';
import '../domain/transaction_repository.dart';
import '../domain/txn.dart';

part 'transactions_bloc.freezed.dart';

enum TxnFilter { all, income, expense, transfer }

sealed class TransactionsEvent {
  const TransactionsEvent();
}

class TransactionsStarted extends TransactionsEvent {
  const TransactionsStarted();
}

class TransactionsSearchChanged extends TransactionsEvent {
  const TransactionsSearchChanged(this.query);
  final String query;
}

class TransactionsFilterChanged extends TransactionsEvent {
  const TransactionsFilterChanged(this.filter);
  final TxnFilter filter;
}

class TransactionSubmitted extends TransactionsEvent {
  const TransactionSubmitted(this.txn);
  final Txn txn;
}

class TransferSubmitted extends TransactionsEvent {
  const TransferSubmitted({
    required this.fromId,
    required this.toId,
    required this.amountMinor,
    required this.date,
    required this.note,
  });
  final int fromId;
  final int toId;
  final int amountMinor;
  final DateTime date;
  final String note;
}

class TransactionDeleted extends TransactionsEvent {
  const TransactionDeleted(this.txn);
  final Txn txn;
}

class TransactionRestored extends TransactionsEvent {
  const TransactionRestored(this.txns);
  final List<Txn> txns;
}

/// One-shot outcomes. Identity equality makes each instance a new signal.
sealed class TxnFeedback {}

class TxnSaved extends TxnFeedback {}

class TxnRemoved extends TxnFeedback {
  TxnRemoved(this.txns);
  final List<Txn> txns;
}

class TxnFailed extends TxnFeedback {
  TxnFailed(this.error);
  final FinanceException error;
}

@freezed
abstract class TransactionsState with _$TransactionsState {
  const TransactionsState._();
  const factory TransactionsState({
    @Default(true) bool loading,
    @Default(<Txn>[]) List<Txn> all,
    @Default('') String query,
    @Default(TxnFilter.all) TxnFilter filter,
    TxnFeedback? feedback,
  }) = _TransactionsState;

  /// Transfers appear once here, represented by their outgoing leg.
  ///
  /// [label] supplies the localized category name (null means a transfer) so
  /// that search matches what the user sees.
  List<Txn> visible(String Function(TxnCategory?) label) {
    final q = query.trim().toLowerCase();
    return all.where((t) {
      if (t.type == TxnType.transferIn) return false;
      final matches = switch (filter) {
        TxnFilter.all => true,
        TxnFilter.income => t.type == TxnType.income,
        TxnFilter.expense => t.type == TxnType.expense,
        TxnFilter.transfer => t.type.isTransfer,
      };
      return matches &&
          '${t.note} ${label(t.category)}'.toLowerCase().contains(q);
    }).toList();
  }
}

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc(this._repository) : super(const TransactionsState()) {
    on<TransactionsStarted>(
      (_, emit) => emit.forEach(
        _repository.watchAll(),
        onData: (txns) => state.copyWith(loading: false, all: txns),
      ),
    );
    on<TransactionsSearchChanged>(
      (e, emit) => emit(state.copyWith(query: e.query)),
    );
    on<TransactionsFilterChanged>(
      (e, emit) => emit(state.copyWith(filter: e.filter)),
    );
    on<TransactionSubmitted>(
      (e, emit) => _run(emit, () async {
        await _repository.save(e.txn);
        return TxnSaved();
      }),
    );
    on<TransferSubmitted>(
      (e, emit) => _run(emit, () async {
        await _repository.transfer(
          fromId: e.fromId,
          toId: e.toId,
          amountMinor: e.amountMinor,
          date: e.date,
          note: e.note,
        );
        return TxnSaved();
      }),
    );
    on<TransactionDeleted>(
      (e, emit) =>
          _run(emit, () async => TxnRemoved(await _repository.delete(e.txn))),
    );
    on<TransactionRestored>(
      (e, emit) => _run(emit, () async {
        await _repository.restore(e.txns);
        return TxnSaved();
      }),
    );
  }

  final TransactionRepository _repository;

  Future<void> _run(
    Emitter<TransactionsState> emit,
    Future<TxnFeedback> Function() action,
  ) async {
    try {
      final feedback = await action();
      emit(state.copyWith(feedback: feedback));
    } on FinanceException catch (e) {
      emit(state.copyWith(feedback: TxnFailed(e)));
    }
  }
}
