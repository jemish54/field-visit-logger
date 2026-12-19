import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../data/photo_store.dart';
import '../domain/visit.dart';
import 'log_visit_screen.dart';
import 'providers.dart';
import 'widgets/day_header.dart';
import 'widgets/test_bench.dart';
import 'widgets/visit_stop.dart';

/// The day as a route: a header that sums it up, then each stop in order,
/// newest first. The primary action sits in the thumb zone.
class TodayVisitsScreen extends ConsumerWidget {
  const TodayVisitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visits = ref.watch(todayVisitsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const TestBench(),
            Expanded(
              child: switch (visits) {
                AsyncData(:final value) => _Route(visits: value),
                AsyncError() => const Center(
                  child: Text("Couldn't open today's visits. Restart the app."),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: FilledButton.icon(
          onPressed: () => Navigator.of(context).push(LogVisitScreen.route()),
          icon: const Icon(Icons.add_rounded, size: 26),
          label: const Text('Log a visit'),
        ),
      ),
    );
  }
}

class _Route extends ConsumerWidget {
  const _Route({required this.visits});

  final List<Visit> visits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(syncEngineProvider);
    final header = DayHeader(
      today: ref.watch(todayProvider),
      visits: visits,
      online: ref.watch(networkOnlineProvider),
      onRetryFailed: engine.retry,
    );
    if (visits.isEmpty) {
      return ListView(children: [header, const _RouteStart()]);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: visits.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return header;
        final visit = visits[i - 1];
        return VisitStop(
          key: ValueKey(visit.id),
          visit: visit,
          photo: switch (visit.photoFile) {
            final file? => ref.read(photoStoreProvider).resolve(file),
            null => null,
          },
          isFirst: i == 1,
          isLast: i == visits.length,
          onRetry: () => engine.retry(visit.id),
        );
      },
    );
  }
}

/// Empty state drawn as the beginning of the route line.
class _RouteStart extends StatelessWidget {
  const _RouteStart();

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.muted, width: 2),
            ),
            child: Icon(Icons.flag_outlined, size: 16, color: c.muted),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your route starts here', style: text.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Log each shop as you leave it. Visits save to this '
                  'phone first, so no signal is needed.',
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
