import 'package:material_ui/material_ui.dart';

import '../features/visits/domain/visit.dart';

/// "Ink on paper": a warm, high-contrast palette that stays legible in direct
/// sunlight (every text pairing meets WCAG AA, 4.5:1). Outcomes own the four
/// hues; sync states use neutrals plus blue (sent) and red (not sent), so a
/// stop's *result* never reads as its *upload state*.
@immutable
class FieldColors extends ThemeExtension<FieldColors> {
  const FieldColors({
    required this.paper,
    required this.card,
    required this.ink,
    required this.muted,
    required this.hairline,
    required this.order,
    required this.followUp,
    required this.noSale,
    required this.closed,
    required this.onOutcome,
    required this.waiting,
    required this.sent,
    required this.failed,
  });

  final Color paper, card, ink, muted, hairline;
  final Color order, followUp, noSale, closed, onOutcome;
  final Color waiting, sent, failed;

  static const light = FieldColors(
    paper: Color(0xFFF4F1EA),
    card: Color(0xFFFFFDF8),
    ink: Color(0xFF1C1B18),
    muted: Color(0xFF67635A),
    hairline: Color(0xFFDDD7CA),
    order: Color(0xFF1F7A4D),
    followUp: Color(0xFF9A5B00),
    noSale: Color(0xFF5B6675),
    closed: Color(0xFF8A4F7D),
    onOutcome: Color(0xFFFFFFFF),
    waiting: Color(0xFF3F3B33),
    sent: Color(0xFF2563A8),
    failed: Color(0xFFB42318),
  );

  static const dark = FieldColors(
    paper: Color(0xFF151412),
    card: Color(0xFF1F1E1B),
    ink: Color(0xFFF2EFE8),
    muted: Color(0xFFA39E93),
    hairline: Color(0xFF34322D),
    order: Color(0xFF5BC18C),
    followUp: Color(0xFFE6A23C),
    noSale: Color(0xFF9AA6B5),
    closed: Color(0xFFC98DBB),
    onOutcome: Color(0xFF151412),
    waiting: Color(0xFFD8D3C8),
    sent: Color(0xFF7FB2F0),
    failed: Color(0xFFFF7A6E),
  );

  Color outcome(Outcome outcome) => switch (outcome) {
    Outcome.order => order,
    Outcome.followUp => followUp,
    Outcome.noSale => noSale,
    Outcome.closed => closed,
  };

  @override
  FieldColors copyWith() => this;

  @override
  FieldColors lerp(FieldColors? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension FieldTheme on BuildContext {
  FieldColors get field => Theme.of(this).extension<FieldColors>()!;
}

/// Tabular figures keep times and counts from jittering as digits change.
const tabular = [FontFeature.tabularFigures()];

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light
      ? FieldColors.light
      : FieldColors.dark;
  final scheme =
      ColorScheme.fromSeed(seedColor: c.order, brightness: brightness).copyWith(
        primary: c.ink,
        onPrimary: c.paper,
        surface: c.paper,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        surfaceContainerHighest: c.card,
        outline: c.hairline,
        outlineVariant: c.hairline,
        error: c.failed,
      );
  final base = ThemeData(colorScheme: scheme, brightness: brightness);
  final text = base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink);

  return base.copyWith(
    scaffoldBackgroundColor: c.paper,
    extensions: [c],
    dividerTheme: DividerThemeData(color: c.hairline, space: 1, thickness: 1),
    textTheme: text.copyWith(
      displayMedium: text.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        height: 1,
        letterSpacing: -1.5,
        fontFeatures: tabular,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelSmall: text.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.paper,
      foregroundColor: c.ink,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.ink, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        minimumSize: const Size.fromHeight(60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: TextStyle(color: c.paper, fontSize: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
