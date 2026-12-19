import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/visits/data/visits_table.dart';
import '../../features/visits/domain/visit.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Visits])
class AppDatabase extends _$AppDatabase {
  /// Tests pass `NativeDatabase.memory()` or a temp file.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(visits, visits.photoFile);
    },
  );
}

/// One SQLite file for the app's lifetime, stored in the app documents folder.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase(driftDatabase(name: 'field_visits'));
  ref.onDispose(db.close);
  return db;
}
