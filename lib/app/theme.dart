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
        primary: const Color(0xff0891b2),
        onPrimary: Colors.white,
        surface: dark ? const Color(0xff111722) : Colors.white,
        onSurface: dark ? const Color(0xffedf0f6) : const Color(0xff222837),
        onSurfaceVariant: dark
            ? const Color(0xffa5aec1)
            : const Color(0xff7d889f),
        surfaceContainerLowest: dark ? const Color(0xff162e35) : Colors.white,
        primaryContainer: dark
            ? const Color(0xff124651)
            : const Color(0xffdfeff3),
        outlineVariant: dark
            ? const Color(0xff324b52)
            : const Color(0xffdde2ed),
        outline: dark ? const Color(0xffa5aec1) : const Color(0xff7d889f),
        inverseSurface: const Color(0xff252b3b),
        onInverseSurface: Colors.white,
        inversePrimary: const Color(0xffffb45c),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'Inter',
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
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: TextStyle(fontSize: 20, height: 1.25),
      bodyMedium: TextStyle(fontSize: 16, height: 1.5),
      labelLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
      labelMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
  );
}
