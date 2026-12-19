import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/clock.dart';
import '../../../core/db/app_database.dart';
import '../domain/visit.dart';

/// The single source of truth for visits. The UI only ever reads from here;
/// the network is a side channel that updates `syncStatus`.
class VisitRepository {
  VisitRepository(this._db, {required this._clock, String Function()? newId})
    : _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final Clock _clock;
  final String Function() _newId;

  $VisitsTable get _visits => _db.visits;

  /// Live list of visits created on [day]'s local calendar day, newest first.
  Stream<List<Visit>> watchDay(DateTime day) {
    final range = localDayRange(day);
    final query = _db.select(_visits)
      ..where(
        (v) =>
            v.createdAt.isBiggerOrEqualValue(range.start) &
            v.createdAt.isSmallerThanValue(range.end),
      )
      ..orderBy([
        (v) => OrderingTerm.desc(v.createdAt),
        (v) => OrderingTerm.desc(v.rowId),
      ]);
    return query.watch();
  }

  /// Distinct shop names, most recently visited first, for one-tap reuse.
  Stream<List<String>> watchRecentShopNames({int limit = 8}) {
    final lastVisit = _visits.createdAt.max();
    final query = _db.selectOnly(_visits)
      ..addColumns([_visits.shopName, lastVisit])
      ..groupBy([_visits.shopName])
      ..orderBy([OrderingTerm.desc(lastVisit)])
      ..limit(limit);
    return query.map((row) => row.read(_visits.shopName)!).watch();
  }

  /// Durably saves a new visit as `pending`. Returns once SQLite has it, so a
  /// crash or signal drop afterwards can't lose it.
  Future<Visit> add({
    required String shopName,
    required Outcome outcome,
    String note = '',
    String? photoFile,
  }) async {
    final visit = Visit(
      id: _newId(),
      shopName: shopName.trim(),
      outcome: outcome,
      note: note.trim(),
      createdAt: _clock(),
      photoFile: photoFile,
    );
    await _db.into(_visits).insert(visit.toInsertable());
    return visit;
  }

  /// Visits waiting for upload, oldest first (from any day).
  Future<List<Visit>> queued() {
    final query = _db.select(_visits)
      ..where((v) => v.syncStatus.equalsValue(SyncStatus.pending))
      ..orderBy([
        (v) => OrderingTerm.asc(v.createdAt),
        (v) => OrderingTerm.asc(v.rowId),
      ]);
    return query.get();
  }

  /// Startup crash recovery: a row left `syncing` means the app died
  /// mid-request. Re-queue it; the idempotent API makes resending safe.
  Future<int> recoverInterrupted() => _update(
    (v) => v.syncStatus.equalsValue(SyncStatus.syncing),
    const VisitsCompanion(syncStatus: Value(SyncStatus.pending)),
  );

  Future<void> markSyncing(String id) => _updateOne(
    id,
    const VisitsCompanion(syncStatus: Value(SyncStatus.syncing)),
  );

  Future<void> markSynced(String id) => _updateOne(
    id,
    const VisitsCompanion(
      syncStatus: Value(SyncStatus.synced),
      lastError: Value(null),
    ),
  );

  /// Puts a visit back in the queue without counting an attempt
  /// (the request never reached the server).
  Future<void> requeue(String id) => _updateOne(
    id,
    const VisitsCompanion(syncStatus: Value(SyncStatus.pending)),
  );

  /// Records a failed server attempt. With [giveUp] the visit stops retrying
  /// automatically and waits for a manual retry.
  Future<void> recordFailure(
    String id, {
    required int attempts,
    required String error,
    required bool giveUp,
  }) => _updateOne(
    id,
    VisitsCompanion(
      syncStatus: Value(giveUp ? SyncStatus.failed : SyncStatus.pending),
      attempts: Value(attempts),
      lastError: Value(error),
    ),
  );

  /// Manual retry: re-queues one failed visit, or all of them when [id] is
  /// null, with a fresh attempt budget.
  Future<int> resetFailed([String? id]) => _update(
    (v) =>
        v.syncStatus.equalsValue(SyncStatus.failed) &
        (id == null ? const Constant(true) : v.id.equals(id)),
    const VisitsCompanion(
      syncStatus: Value(SyncStatus.pending),
      attempts: Value(0),
    ),
  );

  Future<void> _updateOne(String id, VisitsCompanion changes) =>
      _update((v) => v.id.equals(id), changes);

  Future<int> _update(
    Expression<bool> Function($VisitsTable v) where,
    VisitsCompanion changes,
  ) => (_db.update(_visits)..where(where)).write(changes);
}
