import 'package:flutter/material.dart';

/// Semantic color tokens used across the Express Family-Friendly modern UI.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color cameraAccent;
  final Color cameraSurface;
  final Color cameraBorder;
  final Color galleryAccent;
  final Color gallerySurface;
  final Color galleryBorder;
  final Color shareAccent;
  final Color shareSurface;
  final Color zipAccent;
  final Color zipSurface;
  final Color dangerAccent;
  final Color dangerSurface;
  final Color cardBorder;
  final Color mutedText;
  final Color subtleSurface;

  const AppPalette({
    required this.cameraAccent,
    required this.cameraSurface,
    required this.cameraBorder,
    required this.galleryAccent,
    required this.gallerySurface,
    required this.galleryBorder,
    required this.shareAccent,
    required this.shareSurface,
    required this.zipAccent,
    required this.zipSurface,
    required this.dangerAccent,
    required this.dangerSurface,
    required this.cardBorder,
    required this.mutedText,
    required this.subtleSurface,
  });

  static const AppPalette light = AppPalette(
    cameraAccent: Color(0xFF00695C),
    cameraSurface: Color(0xFFE6F4F1),
    cameraBorder: Color(0xFF80CBC4),
    galleryAccent: Color(0xFFC62828),
    gallerySurface: Color(0xFFFDECEC),
    galleryBorder: Color(0xFFEF9A9A),
    shareAccent: Color(0xFF1565C0),
    shareSurface: Color(0xFFE8F1FC),
    zipAccent: Color(0xFFE65100),
    zipSurface: Color(0xFFFFF3E0),
    dangerAccent: Color(0xFFC62828),
    dangerSurface: Color(0xFFFDECEC),
    cardBorder: Color(0xFFD5DCE4),
    mutedText: Color(0xFF4B5563),
    subtleSurface: Color(0xFFEDF1F5),
  );

  static const AppPalette dark = AppPalette(
    cameraAccent: Color(0xFF4DB6AC),
    cameraSurface: Color(0xFF132D2A),
    cameraBorder: Color(0xFF26635C),
    galleryAccent: Color(0xFFEF5350),
    gallerySurface: Color(0xFF33191B),
    galleryBorder: Color(0xFF7B2B2E),
    shareAccent: Color(0xFF64B5F6),
    shareSurface: Color(0xFF16283D),
    zipAccent: Color(0xFFFFB74D),
    zipSurface: Color(0xFF362712),
    dangerAccent: Color(0xFFEF5350),
    dangerSurface: Color(0xFF35191C),
    cardBorder: Color(0xFF2F3A48),
    mutedText: Color(0xFFCBD5E1),
    subtleSurface: Color(0xFF232C38),
  );

  /// Safe lookup with fallback to light/dark defaults even under legacy themes.
  static AppPalette of(BuildContext context) {
    final ext = Theme.of(context).extension<AppPalette>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppPalette copyWith({
    Color? cameraAccent,
    Color? cameraSurface,
    Color? cameraBorder,
    Color? galleryAccent,
    Color? gallerySurface,
    Color? galleryBorder,
    Color? shareAccent,
    Color? shareSurface,
    Color? zipAccent,
    Color? zipSurface,
    Color? dangerAccent,
    Color? dangerSurface,
    Color? cardBorder,
    Color? mutedText,
    Color? subtleSurface,
  }) {
    return AppPalette(
      cameraAccent: cameraAccent ?? this.cameraAccent,
      cameraSurface: cameraSurface ?? this.cameraSurface,
      cameraBorder: cameraBorder ?? this.cameraBorder,
      galleryAccent: galleryAccent ?? this.galleryAccent,
      gallerySurface: gallerySurface ?? this.gallerySurface,
      galleryBorder: galleryBorder ?? this.galleryBorder,
      shareAccent: shareAccent ?? this.shareAccent,
      shareSurface: shareSurface ?? this.shareSurface,
      zipAccent: zipAccent ?? this.zipAccent,
      zipSurface: zipSurface ?? this.zipSurface,
      dangerAccent: dangerAccent ?? this.dangerAccent,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
      subtleSurface: subtleSurface ?? this.subtleSurface,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      cameraAccent: Color.lerp(cameraAccent, other.cameraAccent, t)!,
      cameraSurface: Color.lerp(cameraSurface, other.cameraSurface, t)!,
      cameraBorder: Color.lerp(cameraBorder, other.cameraBorder, t)!,
      galleryAccent: Color.lerp(galleryAccent, other.galleryAccent, t)!,
      gallerySurface: Color.lerp(gallerySurface, other.gallerySurface, t)!,
      galleryBorder: Color.lerp(galleryBorder, other.galleryBorder, t)!,
      shareAccent: Color.lerp(shareAccent, other.shareAccent, t)!,
      shareSurface: Color.lerp(shareSurface, other.shareSurface, t)!,
      zipAccent: Color.lerp(zipAccent, other.zipAccent, t)!,
      zipSurface: Color.lerp(zipSurface, other.zipSurface, t)!,
      dangerAccent: Color.lerp(dangerAccent, other.dangerAccent, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
    );
  }
}

/// High-contrast light theme tailored for clear readability and large touch targets.
ThemeData buildModernLightTheme() {
  const primary = Color(0xFFD32F2F);
  const surface = Color(0xFFFFFFFF);
  const background = Color(0xFFF4F6F9);
  const onSurface = Color(0xFF111827);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFFDECEC),
    onPrimaryContainer: const Color(0xFF7F1D1D),
    surface: surface,
    onSurface: onSurface,
    surfaceContainerHighest: const Color(0xFFE8EDF3),
    outlineVariant: AppPalette.light.cardBorder,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    extensions: const [AppPalette.light],
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: surface,
      foregroundColor: onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFD5DCE4), width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: onSurface,
        side: const BorderSide(color: Color(0xFFBFC8D4), width: 1.5),
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFBFC8D4), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFBFC8D4), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
    ),
  );
}

/// High-contrast dark theme with distinct card borders and legible slate surfaces.
ThemeData buildModernDarkTheme() {
  const primary = Color(0xFFEF5350);
  const surface = Color(0xFF1A222C);
  const background = Color(0xFF0F1419);
  const onSurface = Color(0xFFF9FAFB);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.dark,
  ).copyWith(
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFF421C1E),
    onPrimaryContainer: const Color(0xFFFFCDD2),
    surface: surface,
    onSurface: onSurface,
    surfaceContainerHighest: const Color(0xFF26303D),
    outlineVariant: AppPalette.dark.cardBorder,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    extensions: const [AppPalette.dark],
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: surface,
      foregroundColor: onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2F3A48), width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD32F2F),
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: onSurface,
        side: const BorderSide(color: Color(0xFF3E4C5E), width: 1.5),
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3E4C5E), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3E4C5E), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
    ),
  );
}

/// Preserves the exact v1.4.0 light theme for Legacy UI mode.
ThemeData buildLegacyLightTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.redAccent,
      brightness: Brightness.light,
    ),
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

/// Preserves the exact v1.4.0 dark theme for Legacy UI mode.
ThemeData buildLegacyDarkTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.redAccent,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF141218),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Color(0xFF141218),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF211F26),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
