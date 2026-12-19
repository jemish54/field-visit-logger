import 'package:material_ui/material_ui.dart';

import '../../../../core/theme.dart';
import '../../domain/visit.dart';

/// Sync state in the language every phone user already reads in chat apps:
/// ✓ = safe on this phone, ✓✓ = sent. Always paired with a word.
class SyncTicks extends StatelessWidget {
  const SyncTicks({super.key, required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final (Widget icon, String label, Color color) = switch (visit) {
      Visit(syncStatus: SyncStatus.synced) => (
        const Icon(Icons.done_all_rounded),
        'Sent',
        c.sent,
      ),
      Visit(syncStatus: SyncStatus.syncing) => (
        SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(strokeWidth: 2, color: c.muted),
        ),
        'Sending',
        c.muted,
      ),
      Visit(syncStatus: SyncStatus.pending, attempts: 0) => (
        const Icon(Icons.done_rounded),
        'On phone',
        c.muted,
      ),
      Visit(syncStatus: SyncStatus.pending) => (
        const Icon(Icons.autorenew_rounded),
        'Retrying',
        c.followUp,
      ),
      Visit(syncStatus: SyncStatus.failed) => (
        const Icon(Icons.error_rounded),
        'Not sent',
        c.failed,
      ),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: Row(
        key: ValueKey(label),
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(color: color, size: 18),
            child: icon,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
