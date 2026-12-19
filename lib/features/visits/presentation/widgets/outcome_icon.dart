import 'package:material_ui/material_ui.dart';

import '../../domain/visit.dart';

extension OutcomeIcon on Outcome {
  IconData get icon => switch (this) {
    Outcome.order => Icons.shopping_bag_outlined,
    Outcome.followUp => Icons.event_repeat,
    Outcome.noSale => Icons.do_not_disturb_on_outlined,
    Outcome.closed => Icons.storefront_outlined,
  };
}
