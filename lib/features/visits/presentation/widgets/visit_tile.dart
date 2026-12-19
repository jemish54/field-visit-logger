import 'package:material_ui/material_ui.dart';

import '../../domain/visit.dart';
import 'outcome_icon.dart';

class VisitTile extends StatelessWidget {
  const VisitTile({super.key, required this.visit, required this.onRetry});

  final Visit visit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(visit.createdAt));
    final failed = visit.syncStatus == SyncStatus.failed;

    return ListTile(
      onTap: failed ? onRetry : null,
      leading: CircleAvatar(child: Icon(visit.outcome.icon)),
      title: Text(visit.shopName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          '$time · ${visit.outcome.label}',
          if (visit.note.isNotEmpty) visit.note,
        ].join('\n'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: visit.note.isNotEmpty,
      trailing: SyncBadge(visit: visit),
    );
  }
}

/// Icon + word for the visit's sync state. Text, not just colour, so it reads
/// in sunlight and for colour-blind users.
class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key, required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (Widget icon, String label, Color color) = switch (visit) {
      Visit(syncStatus: SyncStatus.synced) => (
        const Icon(Icons.cloud_done_outlined),
        'Synced',
        colors.primary,
      ),
      Visit(syncStatus: SyncStatus.syncing) => (
        const SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        'Syncing',
        colors.onSurfaceVariant,
      ),
      Visit(syncStatus: SyncStatus.pending, attempts: 0) => (
        const Icon(Icons.schedule),
        'Queued',
        colors.onSurfaceVariant,
      ),
      Visit(syncStatus: SyncStatus.pending) => (
        const Icon(Icons.autorenew),
        'Retrying',
        colors.tertiary,
      ),
      Visit(syncStatus: SyncStatus.failed) => (
        const Icon(Icons.error_outline),
        'Tap to retry',
        colors.error,
      ),
    };

    return Tooltip(
      message: visit.lastError ?? label,
      child: IconTheme(
        data: IconThemeData(color: color, size: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
