import 'dart:io';

import 'package:drift/native.dart';
import 'package:field_visit_logger/core/db/app_database.dart';
import 'package:field_visit_logger/features/visits/data/visit_repository.dart';
import 'package:field_visit_logger/features/visits/domain/visit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a visit survives an app restart and an interrupted upload is re-queued',
    () async {
      final dir = await Directory.systemTemp.createTemp('visits');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/visits.sqlite');
      DateTime clock() => DateTime(2026, 12, 19, 10);

      // First launch: save, start uploading, then the app is killed.
      final firstRun = AppDatabase(NativeDatabase(file));
      final saved = await VisitRepository(firstRun, clock: clock).add(
        shopName: '  Corner Store ',
        outcome: Outcome.order,
        note: 'Two crates of soda',
      );
      await VisitRepository(firstRun, clock: clock).markSyncing(saved.id);
      await firstRun.close();

      // Second launch on the same file.
      final secondRun = AppDatabase(NativeDatabase(file));
      addTearDown(secondRun.close);
      final repo = VisitRepository(secondRun, clock: clock);

      expect(await repo.recoverInterrupted(), 1);
      expect(await repo.queued(), [saved]);
      expect(saved.shopName, 'Corner Store');
      expect(saved.syncStatus, SyncStatus.pending);
    },
  );

  test(
    'today lists only visits from the local calendar day, newest first',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      late DateTime now;
      final repo = VisitRepository(db, clock: () => now);

      Future<void> logAt(DateTime at, String shop) {
        now = at;
        return repo.add(shopName: shop, outcome: Outcome.noSale);
      }

      await logAt(DateTime(2026, 12, 18, 23, 59, 59), 'Yesterday');
      await logAt(DateTime(2026, 12, 19), 'Midnight');
      await logAt(DateTime(2026, 12, 19, 18, 30), 'Evening');
      await logAt(DateTime(2026, 12, 20), 'Tomorrow');

      final today = await repo.watchDay(DateTime(2026, 12, 19, 12)).first;
      expect(today.map((v) => v.shopName), ['Evening', 'Midnight']);
    },
  );

  test('recent shops are distinct, most recently visited first', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var hour = 8;
    final repo = VisitRepository(
      db,
      clock: () => DateTime(2026, 12, 19, hour++),
    );
    for (final shop in ['Bakery', 'Corner Store', 'Bakery', 'Pharmacy']) {
      await repo.add(shopName: shop, outcome: Outcome.order);
    }

    expect(await repo.watchRecentShopNames().first, [
      'Pharmacy',
      'Bakery',
      'Corner Store',
    ]);
  });
}
