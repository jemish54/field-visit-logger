import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme.dart';
import '../../domain/visit.dart';
import 'outcome_style.dart';
import 'sync_ticks.dart';

/// One stop on the day's route: time · marker on the route line · shop.
class VisitStop extends StatelessWidget {
  const VisitStop({
    super.key,
    required this.visit,
    required this.photo,
    required this.isFirst,
    required this.isLast,
    required this.onRetry,
  });

  final Visit visit;

  /// Resolved shop-front photo, if the visit has one.
  final File? photo;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final text = Theme.of(context).textTheme;
    final failed = visit.syncStatus == SyncStatus.failed;
    final tint = c.outcome(visit.outcome);
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(visit.createdAt));

    return InkWell(
      onTap: failed ? onRetry : null,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 88,
              child: Padding(
                padding: const EdgeInsets.only(top: 20, left: 12, right: 10),
                child: Text(
                  time,
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: text.labelMedium?.copyWith(
                    color: c.muted,
                    fontFeatures: tabular,
                  ),
                ),
              ),
            ),
            _RouteMarker(
              color: tint,
              icon: visit.outcome.icon,
              isFirst: isFirst,
              isLast: isLast,
              line: c.hairline,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            visit.shopName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: SyncTicks(visit: visit),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      visit.outcome.label,
                      style: text.bodyMedium?.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (visit.note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        visit.note,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(color: c.muted),
                      ),
                    ],
                    if (photo case final photo?) ...[
                      const SizedBox(height: 10),
                      _PhotoThumb(photo: photo),
                    ],
                    if (failed) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Tap to retry',
                        style: text.labelLarge?.copyWith(color: c.failed),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small shop-front preview; tap for full screen.
class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.photo});

  final File photo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open shop-front photo',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          barrierColor: Colors.black87,
          builder: (context) => Semantics(
            button: true,
            label: 'Close photo',
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: InteractiveViewer(child: Image.file(photo)),
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            photo,
            width: 128,
            height: 84,
            fit: BoxFit.cover,
            cacheWidth: 384,
            semanticLabel: 'Shop-front photo',
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// Outcome-coloured stop on a continuous vertical route line.
class _RouteMarker extends StatelessWidget {
  const _RouteMarker({
    required this.color,
    required this.icon,
    required this.isFirst,
    required this.isLast,
    required this.line,
  });

  final Color color;
  final IconData icon;
  final bool isFirst;
  final bool isLast;
  final Color line;

  @override
  Widget build(BuildContext context) {
    const size = 32.0;
    return SizedBox(
      width: size,
      child: Column(
        children: [
          Container(
            width: 2,
            height: 12,
            color: isFirst ? Colors.transparent : line,
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: context.field.onOutcome),
          ),
          Expanded(
            child: Container(
              width: 2,
              color: isLast ? Colors.transparent : line,
            ),
          ),
        ],
      ),
    );
  }
}
