import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme.dart';
import '../providers.dart';

/// Reviewer tooling, styled as tooling: simulates signal and server health.
/// A production build would drop it and feed `networkOnlineProvider` from
/// the OS connectivity API.
class TestBench extends ConsumerWidget {
  const TestBench({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.field;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          Tooltip(
            message: 'Test bench: simulated signal and server',
            child: Row(
              children: [
                Icon(Icons.science_outlined, size: 16, color: c.muted),
                const SizedBox(width: 4),
                Text(
                  'TEST',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          Expanded(
            child: _BenchSwitch(
              label: 'Signal',
              value: ref.watch(networkOnlineProvider),
              onChanged: ref.read(networkOnlineProvider.notifier).set,
            ),
          ),
          Expanded(
            child: _BenchSwitch(
              label: 'Server errors',
              value: ref.watch(serverErrorsProvider),
              onChanged: ref.read(serverErrorsProvider.notifier).set,
            ),
          ),
        ],
      ),
    );
  }
}

class _BenchSwitch extends StatelessWidget {
  const _BenchSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            // Compact switch that also *occupies* compact space.
            SizedBox(
              width: 44,
              height: 32,
              child: FittedBox(
                child: Switch(value: value, onChanged: onChanged),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
