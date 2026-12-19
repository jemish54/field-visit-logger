import 'package:drift/drift.dart';

import '../domain/visit.dart';

/// SQLite table for visits. Rows map straight onto the domain [Visit]
/// (no hand-written mapper), and `generateInsertable` lets us insert one.
@UseRowClass(Visit, generateInsertable: true)
class Visits extends Table {
  TextColumn get id => text()();
  TextColumn get shopName => text()();
  TextColumn get outcome => textEnum<Outcome>()();
  TextColumn get note => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get photoFile => text().nullable()(); // Added in schema v2.

  @override
  Set<Column> get primaryKey => {id};
}
