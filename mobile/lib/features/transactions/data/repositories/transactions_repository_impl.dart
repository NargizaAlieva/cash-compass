import 'dart:math';

import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_local_data_source.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_remote_data_source.dart';
import 'package:cash_compass/features/transactions/data/models/transaction_model.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:fpdart/fpdart.dart';

class TransactionsRepositoryImpl implements TransactionsRepository {
  TransactionsRepositoryImpl(this._remote, this._local);

  final TransactionsRemoteDataSource _remote;
  final TransactionsLocalDataSource _local;

  Future<void> _queueTurn = Future.value();

  Future<Either<Failure, int>>? _sync;

  @override
  Future<Either<Failure, TransactionsSnapshot>> getTransactions({
    int limit = 200,
  }) => guardApiCall(() async {
    final pending = [
      for (final item in (await _local.readPending()).reversed) item.toEntity(),
    ];
    try {
      final models = await _remote.getTransactions(limit: limit);
      await _local.saveTransactions(models);
      return TransactionsSnapshot(transactions: _newestFirst(pending, models));
    } on NetworkException {
      final saved = await _local.readTransactions();
      if (saved == null && pending.isEmpty) {
        rethrow;
      }
      return TransactionsSnapshot(
        transactions: _newestFirst(pending, saved ?? const []),
        isOffline: true,
      );
    }
  });

  @override
  Future<Either<Failure, Unit>> addTransaction(TransactionDraft draft) =>
      guardApiCall(() async {
        try {
          await _remote.addTransaction(TransactionDraftModel(draft));
        } on NetworkException {
          await _changeQueue((pending) {
            final lowest = pending.fold(
              0,
              (low, item) => min(low, item.localId),
            );
            return [
              ...pending,
              PendingTransactionModel(
                localId: lowest - 1,
                draft: TransactionDraftModel(draft),
              ),
            ];
          });
        }
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> updateTransaction(
    int id,
    TransactionDraft draft,
  ) => guardApiCall(() async {
    if (id < 0) {
      await _changeQueue(
        (pending) => [
          for (final item in pending)
            item.localId == id
                ? PendingTransactionModel(
                    localId: id,
                    draft: TransactionDraftModel(draft),
                  )
                : item,
        ],
      );
    } else {
      await _remote.updateTransaction(id, TransactionDraftModel(draft));
    }
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> deleteTransaction(int id) =>
      guardApiCall(() async {
        if (id < 0) {
          await _changeQueue(
            (pending) => [
              for (final item in pending)
                if (item.localId != id) item,
            ],
          );
        } else {
          await _remote.deleteTransaction(id);
        }
        return unit;
      });

  @override
  Future<Either<Failure, int>> syncPending() =>
      _sync ??= guardApiCall(_sendPending).whenComplete(() => _sync = null);

  Future<int> _sendPending() async {
    var sent = 0;
    for (final queued in await _local.readPending()) {
      final item = (await _local.readPending())
          .where((p) => p.localId == queued.localId)
          .firstOrNull;
      if (item == null || item.error != null) {
        continue;
      }
      try {
        await _remote.addTransaction(item.draft);
      } on ServerException catch (error) {
        if ((error.statusCode ?? 500) >= 500) {
          rethrow;
        }
        await _changeQueue(
          (pending) => [
            for (final p in pending)
              p.localId == item.localId ? p.withError(error.message) : p,
          ],
        );
        continue;
      }
      await _changeQueue(
        (pending) => [
          for (final p in pending)
            if (p.localId != item.localId) p,
        ],
      );
      sent++;
    }
    return sent;
  }

  Future<void> _changeQueue(
    List<PendingTransactionModel> Function(List<PendingTransactionModel>)
    change,
  ) {
    final done = _queueTurn.then((_) async {
      final pending = await _local.readPending();
      await _local.savePending(change(pending));
    });
    _queueTurn = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  static List<Transaction> _newestFirst(
    List<Transaction> pending,
    List<TransactionModel> saved,
  ) {
    final all = [...pending, ...saved.map((model) => model.toEntity())];
    final ordered = all.indexed.toList()
      ..sort((a, b) {
        final byDate = b.$2.date.compareTo(a.$2.date);
        return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
      });
    return [for (final (_, transaction) in ordered) transaction];
  }
}
