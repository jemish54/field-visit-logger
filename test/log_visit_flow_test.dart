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
    tester.view
      ..physicalSize =
          const Size(1170, 2532) // A typical phone, 390×844 pt.
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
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
    await tester.tap(find.text('Log a visit'));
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
    expect(find.text('Your route starts here'), findsOneWidget);

    await tester.tap(find.text('Signal')); // Lose signal.
    await tester.pump();

    // Validation: nothing is saved without a shop name and outcome.
    await tester.tap(find.text('Log a visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save visit'));
    await tester.pump();
    expect(find.text('Enter the shop name'), findsOneWidget);
    expect(find.text('Choose how the visit went'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await logVisit(tester, 'Corner Store');
    expect(find.text('Corner Store'), findsOneWidget);
    expect(find.text('On phone'), findsOneWidget);
    expect(find.text('1 waiting for signal'), findsOneWidget);
    expect(find.text('Saved on your phone'), findsOneWidget);

    await tester.tap(find.text('Signal')); // Signal returns.
    await tester.pumpAndSettle();
    expect(find.text('Sent'), findsOneWidget);
    expect(find.text('1 sent'), findsOneWidget);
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
    expect(find.text('1 not sent'), findsOneWidget);

    await tester.tap(find.text('Server errors'));
    await tester.tap(find.text('Tap to retry'));
    await tester.pumpAndSettle();
    expect(find.text('Sent'), findsOneWidget);
  });
}
