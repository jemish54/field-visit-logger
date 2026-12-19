import 'package:material_ui/material_ui.dart';

import '../../domain/visit.dart';

extension OutcomeStyle on Outcome {
  IconData get icon => switch (this) {
    Outcome.order => Icons.shopping_bag_rounded,
    Outcome.followUp => Icons.event_repeat_rounded,
    Outcome.noSale => Icons.remove_circle_outline_rounded,
    Outcome.closed => Icons.door_front_door_outlined,
  };

  /// Plural noun for day tallies: "3 orders", "1 follow-up".
  String count(int n) => switch (this) {
    Outcome.order => n == 1 ? '1 order' : '$n orders',
    Outcome.followUp => n == 1 ? '1 follow-up' : '$n follow-ups',
    Outcome.noSale => '$n no sale',
    Outcome.closed => '$n closed',
  };
}
