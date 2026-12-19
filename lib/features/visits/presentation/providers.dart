import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/clock.dart';
import '../../../core/db/app_database.dart';
import '../data/fake_visit_api.dart';
import '../data/photo_store.dart';
import '../data/sync_engine.dart';
import '../data/visit_repository.dart';
import '../domain/visit.dart';
import '../domain/visit_api.dart';

part 'providers.g.dart';

// ── Reviewer controls (simulated network + server) ──────────────────────────

@Riverpod(keepAlive: true)
class NetworkOnline extends _$NetworkOnline {
  @override
  bool build() => true;

  void set(bool online) => state = online;
}

@Riverpod(keepAlive: true)
class ServerErrors extends _$ServerErrors {
  @override
  bool build() => false;

  void set(bool enabled) => state = enabled;
}

// ── Data graph ──────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
VisitApi visitApi(Ref ref) => FakeVisitApi(
  isOnline: () => ref.read(networkOnlineProvider),
  failRequests: () => ref.read(serverErrorsProvider),
  latency: const Duration(milliseconds: 800),
  photos: ref.watch(photoStoreProvider),
);

@Riverpod(keepAlive: true)
VisitRepository visitRepository(Ref ref) => VisitRepository(
  ref.watch(appDatabaseProvider),
  clock: ref.watch(clockProvider),
);

/// Created at app start (see `App`): recovers interrupted uploads, flushes the
/// queue, and flushes again whenever the network comes back.
@Riverpod(keepAlive: true)
SyncEngine syncEngine(Ref ref) {
  final engine = SyncEngine(
    repository: ref.watch(visitRepositoryProvider),
    api: ref.watch(visitApiProvider),
    isOnline: () => ref.read(networkOnlineProvider),
  );
  ref.onDispose(engine.dispose);
  ref.listen(networkOnlineProvider, (wasOnline, online) {
    if (online && wasOnline == false) unawaited(engine.syncPending());
  });
  unawaited(engine.syncPending());
  return engine;
}

// ── Screen state ────────────────────────────────────────────────────────────

/// The local day on screen. It moves on at midnight, and `App` re-checks it
/// on resume, since timers don't fire while the app is suspended.
@riverpod
DateTime today(Ref ref) {
  final now = ref.watch(clockProvider)();
  final day = localDayRange(now);
  final midnight = Timer(day.end.difference(now), ref.invalidateSelf);
  ref.onDispose(midnight.cancel);
  return day.start;
}

@riverpod
Stream<List<Visit>> todayVisits(Ref ref) =>
    ref.watch(visitRepositoryProvider).watchDay(ref.watch(todayProvider));

@riverpod
Stream<List<String>> recentShops(Ref ref) =>
    ref.watch(visitRepositoryProvider).watchRecentShopNames();
