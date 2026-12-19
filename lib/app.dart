import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/visits/presentation/providers.dart';
import 'features/visits/presentation/today_visits_screen.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Boot the sync engine: recover interrupted uploads, then flush the queue.
    ref.watch(syncEngineProvider);

    return MaterialApp(
      title: 'Field Visits',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const TodayVisitsScreen(),
    );
  }
}
