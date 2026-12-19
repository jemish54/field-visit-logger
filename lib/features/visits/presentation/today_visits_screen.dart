import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/clock.dart';
import '../domain/visit.dart';
import 'log_visit_screen.dart';
import 'providers.dart';
import 'widgets/simulation_bar.dart';
import 'widgets/visit_tile.dart';

class TodayVisitsScreen extends ConsumerWidget {
  const TodayVisitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(clockProvider)();
    final visits = ref.watch(todayVisitsProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Today's visits"),
            Text(
              MaterialLocalizations.of(context).formatFullDate(today),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          const SimulationBar(),
          Expanded(
            child: switch (visits) {
              AsyncData(:final value) when value.isEmpty => const _EmptyState(),
              AsyncData(:final value) => _VisitList(visits: value),
              AsyncError(:final error) => Center(child: Text('$error')),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(LogVisitScreen.route()),
        icon: const Icon(Icons.add),
        label: const Text('Log visit'),
      ),
    );
  }
}

class _VisitList extends ConsumerWidget {
  const _VisitList({required this.visits});

  final List<Visit> visits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(syncEngineProvider);
    return ListView.separated(
      // Bottom padding keeps the last visit clear of the FAB.
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: visits.length + 1,
      separatorBuilder: (_, i) =>
          i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
      itemBuilder: (context, i) => i == 0
          ? _SyncSummary(visits: visits, onRetryFailed: engine.retry)
          : VisitTile(
              visit: visits[i - 1],
              onRetry: () => engine.retry(visits[i - 1].id),
            ),
    );
  }
}

/// One line answering the agent's real question: "is my day's work safe?"
class _SyncSummary extends ConsumerWidget {
  const _SyncSummary({required this.visits, required this.onRetryFailed});

  final List<Visit> visits;
  final VoidCallback onRetryFailed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(networkOnlineProvider);
    final failed = visits.where((v) => v.syncStatus == SyncStatus.failed);
    final waiting = visits.where(
      (v) =>
          v.syncStatus != SyncStatus.synced &&
          v.syncStatus != SyncStatus.failed,
    );
    final count = '${visits.length} visit${visits.length == 1 ? '' : 's'}';
    final status = switch ((waiting.length, failed.length)) {
      (0, 0) => 'all synced',
      (final w, 0) when !online => '$w saved on phone, will sync when online',
      (final w, 0) => '$w syncing',
      (_, final f) => '$f not synced',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count · $status',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (failed.isNotEmpty)
            TextButton.icon(
              onPressed: onRetryFailed,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry all'),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront_outlined, size: 56),
            const SizedBox(height: 16),
            Text('No visits yet today', style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Tap "Log visit" after each shop. Visits are saved on your '
              'phone first, so they are safe even with no signal.',
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
