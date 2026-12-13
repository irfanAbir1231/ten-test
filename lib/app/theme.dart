import 'package:material_ui/material_ui.dart';

@immutable
class BoardTokens extends ThemeExtension<BoardTokens> {
  const BoardTokens({
    this.gap = 16,
    this.small = 8,
    this.large = 24,
    this.radius = 20,
    this.motion = const Duration(milliseconds: 200),
  });
  final double gap, small, large, radius;
  final Duration motion;
  @override
  BoardTokens copyWith({
    double? gap,
    double? small,
    double? large,
    double? radius,
    Duration? motion,
  }) => BoardTokens(
    gap: gap ?? this.gap,
    small: small ?? this.small,
    large: large ?? this.large,
    radius: radius ?? this.radius,
    motion: motion ?? this.motion,
  );
  @override
  BoardTokens lerp(covariant BoardTokens? other, double t) => this;
}

extension BoardTheme on BuildContext {
  BoardTokens get tokens => Theme.of(this).extension<BoardTokens>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get type => Theme.of(this).textTheme;
  Duration get motion =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : tokens.motion;
}

ThemeData boardTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff0891b2),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xff6ed8ed) : const Color(0xff00758f),
        surface: dark ? const Color(0xff102329) : const Color(0xfff6f9f9),
        onSurface: dark ? const Color(0xffe4eff1) : const Color(0xff0f2530),
        surfaceContainerLowest: dark ? const Color(0xff162e35) : Colors.white,
        primaryContainer: dark
            ? const Color(0xff124651)
            : const Color(0xffe6f6fa),
        outlineVariant: dark
            ? const Color(0xff324b52)
            : const Color(0xffdce6e8),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['NotoSansBengali'],
    scaffoldBackgroundColor: scheme.surface,
    extensions: const [BoardTokens()],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.4,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -.6,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      bodyMedium: TextStyle(fontSize: 14, height: 1.6),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}
