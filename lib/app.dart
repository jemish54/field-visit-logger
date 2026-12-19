import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/visits/presentation/providers.dart';
import 'features/visits/presentation/today_visits_screen.dart';

class App extends HookConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Boot the sync engine: recover interrupted uploads, then flush the queue.
    ref.watch(syncEngineProvider);
    // Back from the background, possibly on a new day.
    useOnAppLifecycleStateChange((_, state) {
      if (state == AppLifecycleState.resumed) ref.invalidate(todayProvider);
    });

    return MaterialApp(
      title: 'Field Visits',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const TodayVisitsScreen(),
    );
  }
}
