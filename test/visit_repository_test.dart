import 'dart:io';

import 'package:drift/native.dart';
import 'package:field_visit_logger/core/clock.dart';
import 'package:field_visit_logger/core/db/app_database.dart';
import 'package:field_visit_logger/features/visits/data/visit_repository.dart';
import 'package:field_visit_logger/features/visits/domain/visit.dart';
import 'package:field_visit_logger/features/visits/presentation/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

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

  test('the list moves on to the new day at midnight', () async {
    var now = DateTime(2026, 12, 19, 23, 59, 59, 950);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(todayVisitsProvider, (_, _) {});
    addTearDown(sub.close);
    final repo = container.read(visitRepositoryProvider);

    Future<List<String>> shown() async {
      await pumpEventQueue(); // Let drift's query stream catch up.
      final visits = await container.read(todayVisitsProvider.future);
      return [for (final v in visits) v.shopName];
    }

    await repo.add(shopName: 'Late call', outcome: Outcome.order);
    expect(await shown(), ['Late call']);

    now = DateTime(2026, 12, 20, 0, 0, 1);
    await Future<void>.delayed(const Duration(milliseconds: 100)); // Midnight.
    await repo.add(shopName: 'Early call', outcome: Outcome.order);

    expect(container.read(todayProvider), DateTime(2026, 12, 20));
    expect(await shown(), ['Early call']);
  });

  test('upgrading from schema v1 keeps visits and adds photos', () async {
    final at = DateTime(2026, 12, 19, 9);
    final db = AppDatabase(
      NativeDatabase.memory(
        // A database as the v1 app left it: no photo column.
        setup: (raw) => raw
          ..execute('''
            CREATE TABLE visits (id TEXT NOT NULL PRIMARY KEY,
              shop_name TEXT NOT NULL, outcome TEXT NOT NULL,
              note TEXT NOT NULL, created_at INTEGER NOT NULL,
              sync_status TEXT NOT NULL,
              attempts INTEGER NOT NULL DEFAULT 0, last_error TEXT)''')
          ..execute(
            "INSERT INTO visits VALUES ('v1', 'Corner Store', 'order', '', "
            "${at.millisecondsSinceEpoch ~/ 1000}, 'synced', 0, NULL)",
          )
          ..userVersion = 1,
      ),
    );
    addTearDown(db.close);
    final repo = VisitRepository(db, clock: () => at);

    final kept = await repo.add(
      shopName: 'Bakery',
      outcome: Outcome.order,
      photoFile: 'photos/a.jpg',
    );
    final visits = await repo.watchDay(at).first;

    expect(visits.map((v) => (v.shopName, v.syncStatus, v.photoFile)), [
      ('Bakery', SyncStatus.pending, kept.photoFile),
      ('Corner Store', SyncStatus.synced, null),
    ]);
  });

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
