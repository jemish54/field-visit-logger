import 'dart:io';

import 'package:drift/native.dart';
import 'package:field_visit_logger/core/db/app_database.dart';
import 'package:field_visit_logger/core/result.dart';
import 'package:field_visit_logger/features/visits/data/fake_visit_api.dart';
import 'package:field_visit_logger/features/visits/data/photo_store.dart';
import 'package:field_visit_logger/features/visits/data/sync_engine.dart';
import 'package:field_visit_logger/features/visits/data/visit_repository.dart';
import 'package:field_visit_logger/features/visits/domain/visit.dart';
import 'package:field_visit_logger/features/visits/domain/visit_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late VisitRepository repo;
  late FakeVisitApi api;
  late bool online;
  late bool serverErrors;

  SyncEngine engineWith({bool Function()? isOnline}) {
    final engine = SyncEngine(
      repository: repo,
      api: api,
      isOnline: isOnline ?? () => online,
      // Long enough that the automatic retry timer never fires in a test;
      // each test drives passes explicitly.
      baseBackoff: const Duration(hours: 1),
      maxBackoff: const Duration(hours: 1),
    );
    addTearDown(engine.dispose);
    return engine;
  }

  Future<Visit> reload(Visit visit) async =>
      (await repo.watchDay(visit.createdAt).first).singleWhere(
        (v) => v.id == visit.id,
      );

  Future<Visit> logVisit(String shop) =>
      repo.add(shopName: shop, outcome: Outcome.order);

  setUp(() {
    online = true;
    serverErrors = false;
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    repo = VisitRepository(db, clock: () => DateTime(2026, 12, 19, 9));
    api = FakeVisitApi(
      isOnline: () => online,
      failRequests: () => serverErrors,
    );
  });

  test(
    'offline visits stay queued and sync when the network returns',
    () async {
      final engine = engineWith();
      online = false;
      final a = await logVisit('Corner Store');
      final b = await logVisit('Bakery');

      await engine.syncPending();
      expect(api.requestCount, 0);
      expect((await reload(a)).syncStatus, SyncStatus.pending);

      online = true;
      await engine.syncPending();
      expect(api.stored.keys, unorderedEquals([a.id, b.id]));
      expect((await reload(a)).syncStatus, SyncStatus.synced);
      expect((await reload(b)).syncStatus, SyncStatus.synced);
    },
  );

  test(
    'resending after a crash mid-upload stores the visit only once',
    () async {
      final visit = await logVisit('Corner Store');
      // The server received it, but the app died before recording success.
      await repo.markSyncing(visit.id);
      expect(await api.upload(visit), isA<Ok<void>>());

      // Next launch: recovery re-queues it and the engine resends it.
      await engineWith().syncPending();

      expect(api.requestCount, 2);
      expect(api.stored, hasLength(1));
      expect(Visit.fromJson(api.stored[visit.id]!).shopName, 'Corner Store');
      expect((await reload(visit)).syncStatus, SyncStatus.synced);
    },
  );

  test(
    'server errors are retried up to 3 times, then wait for a manual retry',
    () async {
      final engine = engineWith();
      serverErrors = true;
      final visit = await logVisit('Corner Store');

      for (var attempt = 1; attempt <= kMaxSyncAttempts; attempt++) {
        await engine.syncPending();
        expect((await reload(visit)).attempts, attempt);
      }
      final failed = await reload(visit);
      expect(failed.syncStatus, SyncStatus.failed);
      expect(failed.lastError, 'Server error 503');

      await engine.syncPending();
      expect(
        api.requestCount,
        kMaxSyncAttempts,
        reason: 'no automatic 4th try',
      );

      serverErrors = false;
      await engine.retry(visit.id);
      expect((await reload(visit)).syncStatus, SyncStatus.synced);
    },
  );

  test(
    'losing signal mid-request re-queues without using an attempt',
    () async {
      api = FakeVisitApi(
        isOnline: () => online,
        failRequests: () => serverErrors,
        latency: const Duration(milliseconds: 50),
      );
      final visit = await logVisit('Corner Store');

      final pass = engineWith().syncPending();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      online = false; // The signal drops while the request is in flight.
      await pass;

      final queued = await reload(visit);
      expect(api.requestCount, 1);
      expect(queued.syncStatus, SyncStatus.pending);
      expect(queued.attempts, 0);
    },
  );

  test('a client that throws counts as a failed attempt, not a hang', () async {
    final engine = SyncEngine(
      repository: repo,
      api: _ThrowingApi(),
      isOnline: () => true,
      baseBackoff: const Duration(hours: 1),
    );
    addTearDown(engine.dispose);
    final visit = await logVisit('Corner Store');

    await engine.syncPending();

    final retried = await reload(visit);
    expect(retried.syncStatus, SyncStatus.pending, reason: 'not stuck sending');
    expect(retried.attempts, 1);
    expect(retried.lastError, contains('Connection timed out'));
  });

  test('overlapping sync calls never upload a visit twice', () async {
    api = FakeVisitApi(
      isOnline: () => true,
      failRequests: () => false,
      latency: const Duration(milliseconds: 20),
    );
    final engine = engineWith();
    await logVisit('Corner Store');

    await Future.wait([
      engine.syncPending(),
      engine.syncPending(),
      engine.syncPending(),
    ]);

    expect(api.requestCount, 1);
  });

  test(
    'a shop-front photo is kept durably and uploaded with its visit',
    () async {
      final dir = await Directory.systemTemp.createTemp('photos');
      addTearDown(() => dir.delete(recursive: true));
      final photos = PhotoStore(dir);
      final picked = File('${dir.path}/picker-temp.jpg')
        ..writeAsBytesSync(List.filled(2048, 7));
      api = FakeVisitApi(
        isOnline: () => true,
        failRequests: () => false,
        photos: photos,
      );

      final photoFile = await photos.keep(picked.path);
      await picked.delete(); // The OS purges the picker's temp file.
      final visit = await repo.add(
        shopName: 'Corner Store',
        outcome: Outcome.order,
        photoFile: photoFile,
      );
      await engineWith().syncPending();

      expect(photoFile, startsWith('photos/'), reason: 'stored relative');
      expect((await reload(visit)).photoFile, photoFile);
      expect(api.stored[visit.id]!['photoBytes'], 2048);
    },
  );

  test('backoff doubles per failed pass and is capped', () {
    final engine = SyncEngine(repository: repo, api: api, isOnline: () => true);
    expect([1, 2, 3, 10, 100].map(engine.backoffFor), const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 30),
      Duration(seconds: 30),
    ]);
  });
}

class _ThrowingApi implements VisitApi {
  @override
  Future<Result<void>> upload(Visit visit) =>
      throw const SocketException('Connection timed out');
}
