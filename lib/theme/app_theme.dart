import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Product name and tagline live here so the open "product name" question
/// in the PRD can be settled in one place.
class AppInfo {
  static const name = 'StockCheck';
  static const tagline = 'Read the company before the price.';
  static const disclaimer = 'For education only. Not investment advice.';
}

class AppColors {
  static const brand = Color(0xFF0A7D4F);
  static const brandDeep = Color(0xFF04402A);
  static const mint = Color(0xFF3DD68C);

  // Report-card grades.
  static const good = Color(0xFF22A45D);
  static const warn = Color(0xFFE09A12);
  static const bad = Color(0xFFE5484D);

  // Event / filing kinds.
  static const results = Color(0xFF3B82F6);
  static const dividend = Color(0xFF22A45D);
  static const meeting = Color(0xFF8B5CF6);
  static const bonus = Color(0xFFE09A12);
  static const rights = Color(0xFFEC4899);
  static const macro = Color(0xFF64748B);
}

/// Surface colours that differ between light and dark mode.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.background,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.separator,
    required this.glassTint,
    required this.glassBorder,
    required this.selection,
    required this.accent,
  });

  final Color background;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color separator;
  final Color glassTint;
  final Color glassBorder;
  final Color selection;
  final Color accent;

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

  static const light = Palette(
    background: Color(0xFFF2F3F5),
    card: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0B1210),
    textSecondary: Color(0xFF6B7470),
    separator: Color(0x1F0B1210),
    glassTint: Color(0xB8FFFFFF),
    glassBorder: Color(0x99FFFFFF),
    selection: Color(0x140B1210),
    accent: AppColors.brand,
  );

  static const dark = Palette(
    background: Color(0xFF000000),
    card: Color(0xFF1A1C1B),
    textPrimary: Color(0xFFF4F7F5),
    textSecondary: Color(0xFF98A29D),
    separator: Color(0x26FFFFFF),
    glassTint: Color(0x8C26292A),
    glassBorder: Color(0x2EFFFFFF),
    selection: Color(0x24FFFFFF),
    accent: AppColors.mint,
  );

  @override
  Palette copyWith({
    Color? background,
    Color? card,
    Color? textPrimary,
    Color? textSecondary,
    Color? separator,
    Color? glassTint,
    Color? glassBorder,
    Color? selection,
    Color? accent,
  }) {
    return Palette(
      background: background ?? this.background,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      separator: separator ?? this.separator,
      glassTint: glassTint ?? this.glassTint,
      glassBorder: glassBorder ?? this.glassBorder,
      selection: selection ?? this.selection,
      accent: accent ?? this.accent,
    );
  }

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      background: l(background, other.background),
      card: l(card, other.card),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      separator: l(separator, other.separator),
      glassTint: l(glassTint, other.glassTint),
      glassBorder: l(glassBorder, other.glassBorder),
      selection: l(selection, other.selection),
      accent: l(accent, other.accent),
    );
  }
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light, Palette.light);
  static ThemeData dark() => _build(Brightness.dark, Palette.dark);

  static ThemeData _build(Brightness brightness, Palette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
    ).copyWith(primary: p.accent, surface: p.background);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: p.separator,
      extensions: [p],
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: p.accent,
        scaffoldBackgroundColor: p.background,
        barBackgroundColor: p.background.withValues(alpha: 0.8),
      ),
    );
  }
}
