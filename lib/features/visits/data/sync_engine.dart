import 'dart:async';
import 'dart:math';

import '../../../core/result.dart';
import '../domain/visit.dart';
import '../domain/visit_api.dart';
import 'visit_repository.dart';

const kMaxSyncAttempts = 3;

/// Moves queued visits from SQLite to the server.
///
/// A *pass* uploads every pending visit, oldest first. If any hit a server
/// error, one follow-up pass is scheduled with exponential backoff. A visit
/// that fails [maxAttempts] times becomes `failed` until manually retried.
/// Being offline (or losing signal mid-pass) just stops the pass; nothing is
/// lost and no attempt is counted. Reconnecting starts a new pass.
class SyncEngine {
  SyncEngine({
    required this._repository,
    required this._api,
    required this._isOnline,
    this.maxAttempts = kMaxSyncAttempts,
    this.baseBackoff = const Duration(seconds: 2),
    this.maxBackoff = const Duration(seconds: 30),
  });

  final VisitRepository _repository;
  final VisitApi _api;
  final bool Function() _isOnline;
  final int maxAttempts;
  final Duration baseBackoff;
  final Duration maxBackoff;

  /// Runs once, before the first pass: re-queue rows a crash left `syncing`.
  late final Future<int> _recovery = _repository.recoverInterrupted();

  Future<void>? _running;
  bool _passRequested = false;
  int _failedPasses = 0;
  Timer? _retryTimer;
  bool _disposed = false;

  /// Uploads everything queued. Safe to call from anywhere at any time:
  /// calls during a pass are coalesced into one extra pass.
  Future<void> syncPending() {
    if (_running case final running?) {
      _passRequested = true;
      return running;
    }
    return _running = _runPasses().whenComplete(() => _running = null);
  }

  /// Manual retry of one failed visit ([visitId]) or of all of them.
  Future<void> retry([String? visitId]) async {
    await _repository.resetFailed(visitId);
    await syncPending();
  }

  Duration backoffFor(int failedPasses) {
    final delay = baseBackoff * pow(2, min(failedPasses - 1, 16));
    return delay < maxBackoff ? delay : maxBackoff;
  }

  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
  }

  Future<void> _runPasses() async {
    await _recovery;
    do {
      _passRequested = false;
      await _pass();
    } while (_passRequested && !_disposed);
  }

  Future<void> _pass() async {
    var willRetry = false;
    for (final visit in await _repository.queued()) {
      if (_disposed || !_isOnline()) return;
      await _repository.markSyncing(visit.id);

      switch (await _upload(visit)) {
        case Ok():
          await _repository.markSynced(visit.id);
        case Err(failure: NetworkFailure()):
          await _repository.requeue(visit.id);
          return; // Signal dropped: wait for reconnect, don't burn attempts.
        case Err(:final failure):
          final attempts = visit.attempts + 1;
          final giveUp = attempts >= maxAttempts;
          willRetry |= !giveUp;
          await _repository.recordFailure(
            visit.id,
            attempts: attempts,
            error: failure.message,
            giveUp: giveUp,
          );
      }
    }
    _scheduleRetry(willRetry);
  }

  Future<Result<void>> _upload(Visit visit) async {
    try {
      return await _api.upload(visit);
    } on Object catch (error) {
      return Err(UnexpectedFailure(error));
    }
  }

  void _scheduleRetry(bool needed) {
    _retryTimer?.cancel();
    if (!needed || _disposed) {
      _failedPasses = 0;
      return;
    }
    _failedPasses++;
    _retryTimer = Timer(backoffFor(_failedPasses), syncPending);
  }
}
