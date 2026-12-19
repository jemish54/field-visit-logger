import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:field_visit_logger/app.dart';
import 'package:field_visit_logger/core/clock.dart';
import 'package:field_visit_logger/core/db/app_database.dart';
import 'package:field_visit_logger/features/visits/data/fake_visit_api.dart';
import 'package:field_visit_logger/features/visits/presentation/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// The real app on an in-memory database and an instant fake server.
  Future<void> pumpApp(WidgetTester tester) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10, 30)),
          visitApiProvider.overrideWith(
            (ref) => FakeVisitApi(
              isOnline: () => ref.read(networkOnlineProvider),
              failRequests: () => ref.read(serverErrorsProvider),
            ),
          ),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox()); // Dispose the engine first.
      await db.close();
    });
  }

  Future<void> logVisit(WidgetTester tester, String shop) async {
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Shop name'), shop);
    await tester.tap(find.text('Order placed'));
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();
  }

  testWidgets('a visit logged offline is queued, then syncs on reconnect', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('No visits yet today'), findsOneWidget);

    await tester.tap(find.text('Online'));
    await tester.pump();

    // Validation: nothing is saved without a shop name and outcome.
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.pump();
    expect(find.text('Enter the shop name'), findsOneWidget);
    expect(find.text('Choose an outcome'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await logVisit(tester, 'Corner Store');
    expect(find.text('Corner Store'), findsOneWidget);
    expect(find.text('Queued'), findsOneWidget);
    expect(find.textContaining('will sync when online'), findsOneWidget);

    await tester.tap(find.text('Offline')); // Back online.
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('1 visit · all synced'), findsOneWidget);
  });

  testWidgets('server errors retry with backoff, then fail until tapped', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Server errors'));
    await logVisit(tester, 'Bakery');
    expect(find.text('Retrying'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2)); // 1st backoff → attempt 2
    await tester.pumpAndSettle();
    expect(find.text('Retrying'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4)); // 2nd backoff → attempt 3
    await tester.pumpAndSettle();
    expect(find.text('Tap to retry'), findsOneWidget);
    expect(find.text('1 visit · 1 not synced'), findsOneWidget);

    await tester.tap(find.text('Server errors'));
    await tester.tap(find.text('Tap to retry'));
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
  });
}
