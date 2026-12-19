import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';

/// Reviewer controls for the fake network and server. A real build would
/// drop this widget and feed `networkOnlineProvider` from the OS.
class SimulationBar extends ConsumerWidget {
  const SimulationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(networkOnlineProvider);
    final serverErrors = ref.watch(serverErrorsProvider);

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Text('Demo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(width: 12),
            FilterChip(
              avatar: Icon(online ? Icons.wifi : Icons.wifi_off),
              label: Text(online ? 'Online' : 'Offline'),
              selected: online,
              showCheckmark: false,
              onSelected: ref.read(networkOnlineProvider.notifier).set,
            ),
            const SizedBox(width: 8),
            FilterChip(
              avatar: const Icon(Icons.dns_outlined),
              label: const Text('Server errors'),
              selected: serverErrors,
              showCheckmark: false,
              onSelected: ref.read(serverErrorsProvider.notifier).set,
            ),
          ],
        ),
      ),
    );
  }
}
