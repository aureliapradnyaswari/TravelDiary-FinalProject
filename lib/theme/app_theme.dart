import 'package:material_ui/material_ui.dart';

@immutable
class TravelColorTokens extends ThemeExtension<TravelColorTokens> {
  final Color pizazz;
  final Color trinidad;
  final Color thunderbird;
  final Color roseBudCherry;
  final Color jacarta;
  final Color victoria;
  final Color steelBlue;
  final Color neutralCard;
  final Color neutralElevated;
  final Color subtleBorder;

  const TravelColorTokens({
    required this.pizazz,
    required this.trinidad,
    required this.thunderbird,
    required this.roseBudCherry,
    required this.jacarta,
    required this.victoria,
    required this.steelBlue,
    required this.neutralCard,
    required this.neutralElevated,
    required this.subtleBorder,
  });

  List<Color> get palette => [
    pizazz,
    trinidad,
    thunderbird,
    roseBudCherry,
    jacarta,
    victoria,
    steelBlue,
  ];

  Color accentForIndex(int index) => palette[index % palette.length];

  Color accentForCategory(String category) {
    final hash = category.trim().toLowerCase().codeUnits.fold<int>(
      0,
      (sum, code) => sum + code,
    );
    return palette[hash % palette.length];
  }

  List<Color> gradientForCategory(String category) {
    final start = accentForCategory(category);
    final idx = palette.indexOf(start);
    final next = palette[(idx + 1) % palette.length];
    final end = palette[(idx + 2) % palette.length];
    return [start, next, end];
  }

  @override
  TravelColorTokens copyWith({
    Color? pizazz,
    Color? trinidad,
    Color? thunderbird,
    Color? roseBudCherry,
    Color? jacarta,
    Color? victoria,
    Color? steelBlue,
    Color? neutralCard,
    Color? neutralElevated,
    Color? subtleBorder,
  }) {
    return TravelColorTokens(
      pizazz: pizazz ?? this.pizazz,
      trinidad: trinidad ?? this.trinidad,
      thunderbird: thunderbird ?? this.thunderbird,
      roseBudCherry: roseBudCherry ?? this.roseBudCherry,
      jacarta: jacarta ?? this.jacarta,
      victoria: victoria ?? this.victoria,
      steelBlue: steelBlue ?? this.steelBlue,
      neutralCard: neutralCard ?? this.neutralCard,
      neutralElevated: neutralElevated ?? this.neutralElevated,
      subtleBorder: subtleBorder ?? this.subtleBorder,
    );
  }

  @override
  TravelColorTokens lerp(ThemeExtension<TravelColorTokens>? other, double t) {
    if (other is! TravelColorTokens) return this;
    return TravelColorTokens(
      pizazz: Color.lerp(pizazz, other.pizazz, t)!,
      trinidad: Color.lerp(trinidad, other.trinidad, t)!,
      thunderbird: Color.lerp(thunderbird, other.thunderbird, t)!,
      roseBudCherry: Color.lerp(roseBudCherry, other.roseBudCherry, t)!,
      jacarta: Color.lerp(jacarta, other.jacarta, t)!,
      victoria: Color.lerp(victoria, other.victoria, t)!,
      steelBlue: Color.lerp(steelBlue, other.steelBlue, t)!,
      neutralCard: Color.lerp(neutralCard, other.neutralCard, t)!,
      neutralElevated: Color.lerp(neutralElevated, other.neutralElevated, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
    );
  }
}

ThemeData travelTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  const tokens = TravelColorTokens(
    pizazz: Color(0xFFFA9203),
    trinidad: Color(0xFFE14F08),
    thunderbird: Color(0xFFB31A15),
    roseBudCherry: Color(0xFF6D0E4E),
    jacarta: Color(0xFF462969),
    victoria: Color(0xFF4A4F9E),
    steelBlue: Color(0xFF4F7ABB),
    neutralCard: Color(0xFFFFFFFF),
    neutralElevated: Color(0xFFF3F4F8),
    subtleBorder: Color(0x14141519),
  );

  const darkTokens = TravelColorTokens(
    pizazz: Color(0xFFFA9203),
    trinidad: Color(0xFFE14F08),
    thunderbird: Color(0xFFB31A15),
    roseBudCherry: Color(0xFF6D0E4E),
    jacarta: Color(0xFF462969),
    victoria: Color(0xFF4A4F9E),
    steelBlue: Color(0xFF4F7ABB),
    neutralCard: Color(0xFF1C1E24),
    neutralElevated: Color(0xFF252830),
    subtleBorder: Color(0x1FFFFFFF),
  );

  final activeTokens = isDark ? darkTokens : tokens;
  final scaffoldBg = isDark ? const Color(0xFF121316) : const Color(0xFFF8F9FB);
  final surfaceColor = isDark ? const Color(0xFF1C1E24) : const Color(0xFFFFFFFF);
  final onSurfaceColor = isDark ? const Color(0xFFF5F6F8) : const Color(0xFF141519);
  final mutedText = isDark ? const Color(0xFF9EA3B0) : const Color(0xFF5E6270);

  final baseScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF4A4F9E),
    brightness: brightness,
  );

  final scheme = baseScheme.copyWith(
    primary: const Color(0xFF4A4F9E),
    onPrimary: Colors.white,
    secondary: const Color(0xFFE14F08),
    onSecondary: Colors.white,
    tertiary: const Color(0xFFFA9203),
    surface: surfaceColor,
    onSurface: onSurfaceColor,
    onSurfaceVariant: mutedText,
    outlineVariant: activeTokens.subtleBorder,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBg,
    extensions: [activeTokens],
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: onSurfaceColor,
      titleTextStyle: TextStyle(
        color: onSurfaceColor,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: surfaceColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: activeTokens.subtleBorder),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceColor,
      hintStyle: TextStyle(color: mutedText, fontSize: 14),
      labelStyle: TextStyle(color: mutedText, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: activeTokens.subtleBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: activeTokens.subtleBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFF4A4F9E), width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4A4F9E),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ),
  );
}