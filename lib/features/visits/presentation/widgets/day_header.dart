import 'package:material_ui/material_ui.dart';

import '../../../../core/theme.dart';
import '../../domain/visit.dart';
import 'outcome_style.dart';

/// Answers the agent's two questions at a glance:
/// "How is my day going?" and "Is my work safe?"
class DayHeader extends StatelessWidget {
  const DayHeader({
    super.key,
    required this.today,
    required this.visits,
    required this.online,
    required this.onRetryFailed,
  });

  final DateTime today;
  final List<Visit> visits;
  final bool online;
  final VoidCallback onRetryFailed;

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context).formatMediumDate(today);
    final tally = {
      for (final outcome in Outcome.values)
        outcome: visits.where((v) => v.outcome == outcome).length,
    }..removeWhere((_, n) => n == 0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TODAY · ${date.toUpperCase()}',
            style: text.labelSmall?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${visits.length}', style: text.displayMedium),
              const SizedBox(width: 10),
              Text(
                visits.length == 1 ? 'visit' : 'visits',
                style: text.titleLarge?.copyWith(color: c.muted),
              ),
            ],
          ),
          if (tally.isNotEmpty) ...[
            const SizedBox(height: 16),
            _OutcomeBar(tally: tally),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                for (final MapEntry(key: outcome, value: n) in tally.entries)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: c.outcome(outcome),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(outcome.count(n), style: text.bodySmall),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _SyncStatus(visits: visits, online: online, onRetry: onRetryFailed),
          ],
        ],
      ),
    );
  }
}

/// Proportional strip of the day's outcomes.
class _OutcomeBar extends StatelessWidget {
  const _OutcomeBar({required this.tally});

  final Map<Outcome, int> tally;

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            for (final MapEntry(key: outcome, value: n) in tally.entries)
              Expanded(
                flex: n,
                child: ColoredBox(color: c.outcome(outcome)),
              ),
          ],
        ),
      ),
    );
  }
}

/// One plain-language line about upload state, with the fix when needed.
class _SyncStatus extends StatelessWidget {
  const _SyncStatus({
    required this.visits,
    required this.online,
    required this.onRetry,
  });

  final List<Visit> visits;
  final bool online;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final failed = visits.where((v) => v.syncStatus == SyncStatus.failed);
    final waiting = visits.where(
      (v) =>
          v.syncStatus == SyncStatus.pending ||
          v.syncStatus == SyncStatus.syncing,
    );

    final retrying = waiting.where((v) => v.attempts > 0).length;

    final (IconData icon, String message, Color color) = switch ((
      waiting.length,
      failed.length,
    )) {
      (_, final f) when f > 0 => (Icons.error_rounded, '$f not sent', c.failed),
      (_, _) when retrying > 0 && online => (
        Icons.autorenew_rounded,
        '$retrying retrying',
        c.waiting,
      ),
      (final w, _) when w > 0 && !online => (
        Icons.done_rounded,
        '$w waiting for signal',
        c.waiting,
      ),
      (final w, _) when w > 0 => (Icons.sync_rounded, 'Sending $w…', c.muted),
      _ => (
        Icons.done_all_rounded,
        visits.length == 1 ? '1 sent' : 'All ${visits.length} sent',
        c.sent,
      ),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
          if (failed.isNotEmpty)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: c.failed),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
