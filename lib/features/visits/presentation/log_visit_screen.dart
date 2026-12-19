import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../data/photo_store.dart';
import '../domain/visit.dart';
import 'providers.dart';
import 'widgets/outcome_style.dart';
import 'widgets/photo_field.dart';

/// A short modal task: who, how it went, anything to remember. Save.
class LogVisitScreen extends HookConsumerWidget {
  const LogVisitScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const LogVisitScreen(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopName = useTextEditingController();
    final note = useTextEditingController();
    final outcome = useState<Outcome?>(null);
    final photo = useState<String?>(null);
    final showErrors = useState(false);
    final saving = useState(false);
    useListenable(shopName); // Live validation + recent-shop filtering.

    String? shopError() =>
        shopName.text.trim().isEmpty ? 'Enter the shop name' : null;
    String? outcomeError() =>
        outcome.value == null ? 'Choose how the visit went' : null;

    Future<void> save() async {
      // Read live values, not ones captured at the last build.
      if (shopError() != null || outcomeError() != null) {
        showErrors.value = true;
        unawaited(HapticFeedback.heavyImpact());
        return;
      }
      // Read everything up front: nothing after an await may depend on this
      // screen still being mounted.
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final visits = ref.read(visitRepositoryProvider);
      final engine = ref.read(syncEngineProvider);
      final online = ref.read(networkOnlineProvider);
      final (shop, chosen, memo, picked) = (
        shopName.text,
        outcome.value!,
        note.text,
        photo.value,
      );
      final photos = picked == null ? null : ref.read(photoStoreProvider);
      saving.value = true;

      // Local writes only: the network never blocks saving. The photo is
      // made durable first, so a saved visit never points at a purged file.
      try {
        final photoFile = await photos?.keep(picked!);
        await visits.add(
          shopName: shop,
          outcome: chosen,
          note: memo,
          photoFile: photoFile,
        );
      } on Object {
        if (context.mounted) saving.value = false;
        messenger.showSnackBar(
          const SnackBar(content: Text("Couldn't save. Try again.")),
        );
        return;
      }
      unawaited(engine.syncPending());
      unawaited(HapticFeedback.mediumImpact());
      messenger.showSnackBar(
        SnackBar(
          content: Text(online ? 'Saved · sending' : 'Saved on your phone'),
        ),
      );
      if (context.mounted) navigator.pop();
    }

    final c = context.field;
    final text = Theme.of(context).textTheme;
    final query = shopName.text.trim().toLowerCase();
    final suggestions = (ref.watch(recentShopsProvider).value ?? const [])
        .where((s) => s.toLowerCase().contains(query))
        .where((s) => s.toLowerCase() != query)
        .take(5)
        .toList();

    return PopScope(
      canPop: !saving.value, // Finish the write before leaving.
      child: Scaffold(
        appBar: AppBar(title: const Text('New visit')),
        // The body shrinks above the keyboard, so Save stays reachable.
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    const _Label('Shop'),
                    TextField(
                      controller: shopName,
                      autofocus: true,
                      style: text.titleLarge,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'Shop name',
                        prefixIcon: const Icon(Icons.storefront_outlined),
                        errorText: showErrors.value ? shopError() : null,
                      ),
                    ),
                    if (suggestions.isNotEmpty)
                      _RecentShops(
                        shops: suggestions,
                        onPick: (name) {
                          shopName.value = TextEditingValue(
                            text: name,
                            selection: TextSelection.collapsed(
                              offset: name.length,
                            ),
                          );
                          FocusScope.of(context).unfocus();
                          unawaited(HapticFeedback.selectionClick());
                        },
                      ),
                    const SizedBox(height: 24),
                    const _Label('How did it go?'),
                    GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 64,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                          ),
                      children: [
                        for (final option in Outcome.values)
                          _OutcomeTile(
                            outcome: option,
                            selected: outcome.value == option,
                            onTap: () {
                              outcome.value = option;
                              unawaited(HapticFeedback.selectionClick());
                            },
                          ),
                      ],
                    ),
                    if (showErrors.value && outcomeError() != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 4),
                        child: Text(
                          outcomeError()!,
                          style: text.bodySmall?.copyWith(color: c.failed),
                        ),
                      ),
                    const SizedBox(height: 24),
                    const _Label('Shop front', optional: true),
                    PhotoField(
                      path: photo.value,
                      onChanged: (path) => photo.value = path,
                    ),
                    const SizedBox(height: 24),
                    const _Label('Note', optional: true),
                    TextField(
                      controller: note,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Stock levels, next order, who you met…',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton.icon(
                  onPressed: saving.value ? null : save,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save visit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.optional = false});

  final String text;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (optional)
              TextSpan(
                text: '  optional',
                style: style?.copyWith(
                  color: context.field.muted,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// One-tap refill for shops visited before (agents repeat routes).
class _RecentShops extends StatelessWidget {
  const _RecentShops({required this.shops, required this.onPick});

  final List<String> shops;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        spacing: 8,
        children: [
          for (final shop in shops)
            ActionChip(
              avatar: const Icon(Icons.history_rounded, size: 18),
              label: Text(shop),
              onPressed: () => onPick(shop),
            ),
        ],
      ),
    );
  }
}

/// Big, thumb-sized choice. Selected fills with the outcome colour.
class _OutcomeTile extends StatelessWidget {
  const _OutcomeTile({
    required this.outcome,
    required this.selected,
    required this.onTap,
  });

  final Outcome outcome;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final tint = c.outcome(outcome);
    final foreground = selected ? c.onOutcome : c.ink;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? tint : c.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? tint : c.hairline,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_circle_rounded : outcome.icon,
                  color: selected ? c.onOutcome : tint,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    outcome.label,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
