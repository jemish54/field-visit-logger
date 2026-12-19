import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/visit.dart';
import 'providers.dart';
import 'widgets/outcome_icon.dart';

class LogVisitScreen extends HookConsumerWidget {
  const LogVisitScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const LogVisitScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopName = useTextEditingController();
    final note = useTextEditingController();
    final outcome = useState<Outcome?>(null);
    final showErrors = useState(false);
    final saving = useState(false);
    useListenable(shopName); // Clear the error as soon as the agent types.

    String? shopError() =>
        shopName.text.trim().isEmpty ? 'Enter the shop name' : null;
    String? outcomeError() =>
        outcome.value == null ? 'Choose an outcome' : null;

    Future<void> save() async {
      // Read live values, not ones captured at the last build.
      if (shopError() != null || outcomeError() != null) {
        showErrors.value = true;
        return;
      }
      saving.value = true;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      // Local write only (milliseconds): the network never blocks saving.
      await ref
          .read(visitRepositoryProvider)
          .add(
            shopName: shopName.text,
            outcome: outcome.value!,
            note: note.text,
          );
      unawaited(ref.read(syncEngineProvider).syncPending());

      final online = ref.read(networkOnlineProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            online ? 'Visit saved' : 'Visit saved on your phone. It will sync when you are back online.',
          ),
        ),
      );
      navigator.pop();
    }

    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Log visit')),
      // The body shrinks above the keyboard, so Save stays reachable.
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  TextField(
                    controller: shopName,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Shop name',
                      prefixIcon: const Icon(Icons.storefront_outlined),
                      errorText: showErrors.value ? shopError() : null,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Outcome', style: text.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in Outcome.values)
                        ChoiceChip(
                          // Selected = check icon + strong fill, so the choice
                          // reads at a glance in bright sunlight.
                          avatar: Icon(
                            outcome.value == option
                                ? Icons.check_circle
                                : option.icon,
                          ),
                          label: Text(option.label),
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          selected: outcome.value == option,
                          selectedColor: colors.primaryContainer,
                          showCheckmark: false,
                          onSelected: (_) => outcome.value = option,
                        ),
                    ],
                  ),
                  if (showErrors.value && outcomeError() != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        outcomeError()!,
                        style: text.bodySmall?.copyWith(color: colors.error),
                      ),
                    ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: note,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: saving.value ? null : save,
                icon: const Icon(Icons.check),
                label: const Text('Save visit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
