import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Alpha LPG design tokens. Brand colours are fixed; everything that must
/// change between light and dark mode lives in [AppPalette] and is read with
/// `context.pal`.
abstract final class Brand {
  // Brand
  static const blue = Color(0xFF33A4E3); // logo "A"
  static const blueDark = Color(0xFF1F7FC0); // primary actions
  static const blueDeep = Color(0xFF155E93); // header gradient end
  static const blueLight = Color(0xFFA9DDF5); // last chevron
  static const navy = Color(0xFF0F2A3F); // size badges, dark panels
  static const flame = Color(0xFFF6C23E); // flame in the logo
  static const cylinderRed = Color(0xFFE53424);

  // Status
  static const whatsapp = Color(0xFF25D366);
  static const success = Color(0xFF1E9E5A);
  static const danger = Color(0xFFC62828);
  static const warning = Color(0xFFD9480F);

  static const radius = 18.0;

  static const headerGradient = LinearGradient(
    colors: [blue, blueDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const darkStatusBar = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  static const lightStatusBar = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  static ThemeData theme(Brightness brightness) {
    final pal = brightness == Brightness.dark
        ? AppPalette.night
        : AppPalette.light;
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: blue,
      brightness: brightness,
      primary: dark ? const Color(0xFF3AA0E2) : blueDark,
      secondary: flame,
      surface: pal.card,
      error: danger,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
      // Urdu / Arabic letters: Inter has none, so the apps that bundle
      // this font use it (others ignore the name).
      fontFamilyFallback: const ['NotoNaskh'],
      brightness: brightness,
    );
    final text = base.textTheme
        .apply(bodyColor: pal.ink, displayColor: pal.ink)
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: pal.ink,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: pal.ink,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(color: pal.muted),
        );
    final roundedField = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: pal.line),
    );
    return base.copyWith(
      extensions: [pal],
      scaffoldBackgroundColor: pal.surface,
      canvasColor: pal.surface,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: pal.surface,
        foregroundColor: pal.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: dark ? lightStatusBar : darkStatusBar,
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 20),
      ),
      cardTheme: CardThemeData(
        color: pal.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: pal.line),
        ),
      ),
      dividerTheme: DividerThemeData(color: pal.line, space: 1),
      listTileTheme: ListTileThemeData(
        iconColor: dark ? const Color(0xFF4DB3F0) : blueDark,
        textColor: pal.ink,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      iconTheme: IconThemeData(color: pal.ink),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blueDark,
          foregroundColor: Colors.white,
          disabledBackgroundColor: dark
              ? const Color(0xFF2F3238)
              : const Color(0xFFC9D6E2),
          disabledForegroundColor: dark
              ? const Color(0xFF7C828B)
              : Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: pal.ink,
          minimumSize: const Size.fromHeight(50),
          side: BorderSide(color: pal.line, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? const Color(0xFF4DB3F0) : blueDark,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pal.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: roundedField,
        enabledBorder: roundedField,
        focusedBorder: roundedField.copyWith(
          borderSide: BorderSide(
            color: dark ? const Color(0xFF4DB3F0) : blueDark,
            width: 2,
          ),
        ),
        labelStyle: TextStyle(color: pal.muted),
        hintStyle: TextStyle(color: pal.muted),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: pal.card,
        selectedColor: dark ? blueDark : navy,
        side: BorderSide(color: pal.line),
        labelStyle: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          color: pal.ink,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: pal.card,
          selectedBackgroundColor: dark ? blueDark : navy,
          selectedForegroundColor: Colors.white,
          foregroundColor: pal.ink,
          side: BorderSide(color: pal.line),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pal.card,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black,
        elevation: dark ? 0 : 8,
        height: 68,
        indicatorColor: dark
            ? const Color(0xFF2F3238)
            : const Color(0xFFBFDDF5),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? pal.ink : pal.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? (dark ? const Color(0xFF4DB3F0) : blueDark)
                : pal.muted,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: pal.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: pal.card,
        surfaceTintColor: Colors.transparent,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: pal.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? blueDark : pal.line,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF2A2D33) : navy,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontFamily: 'Inter',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? blueDark : pal.muted,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: BrandPageTransitions(),
          TargetPlatform.iOS: BrandPageTransitions(),
        },
      ),
    );
  }
}

/// Colours that differ between light and dark mode.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.surface,
    required this.card,
    required this.line,
    required this.ink,
    required this.muted,
    required this.tint,
    required this.warn,
    required this.warnBg,
    required this.blue,
    required this.red,
    required this.green,
    required this.orange,
    required this.shadow,
  });

  final bool isDark;

  /// Screen background.
  final Color surface;

  /// Cards, sheets and fields.
  final Color card;
  final Color line;

  /// Primary text.
  final Color ink;

  /// Secondary text.
  final Color muted;

  /// Soft blue wash behind product images and icons.
  final Color tint;

  /// Strong amber for text, icons and borders on this theme's surfaces.
  final Color warn;

  /// Solid pale amber behind warnings (light) / deep amber (dark).
  final Color warnBg;

  /// Text and icon colours that stay readable on this theme's surfaces
  /// (the same as the brand colours in light mode, brighter in dark mode).
  final Color blue, red, green, orange;
  final List<BoxShadow> shadow;

  static final light = AppPalette(
    isDark: false,
    surface: const Color(0xFFE8F0F8),
    card: Colors.white,
    line: const Color(0xFFC6D5E4),
    ink: Brand.navy,
    muted: const Color(0xFF4B6074),
    tint: const Color(0xFFD9ECFA),
    warn: const Color(0xFFB45309),
    warnBg: const Color(0xFFFFE9B8),
    blue: Brand.blueDark,
    red: Brand.danger,
    green: Brand.success,
    orange: Brand.warning,
    shadow: [
      BoxShadow(
        color: Brand.navy.withValues(alpha: 0.28),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );

  static const night = AppPalette(
    isDark: true,
    surface: Color(0xFF0D0E10),
    card: Color(0xFF1A1C20),
    line: Color(0xFF2F3238),
    ink: Color(0xFFF6F7F8),
    muted: Color(0xFFA3A8B0),
    tint: Color(0xFF262A31),
    warn: Color(0xFFF6C23E),
    warnBg: Color(0xFF3A3220),
    blue: Color(0xFF4DB3F0),
    red: Color(0xFFFF6B6B),
    green: Color(0xFF3DD68C),
    orange: Color(0xFFFF8A4C),
    shadow: [],
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      t < 0.5 ? this : (other as AppPalette? ?? this);
}

extension PaletteContext on BuildContext {
  /// Light/dark colours for the current theme. Rebuilds when the theme changes.
  AppPalette get pal => Theme.of(this).extension<AppPalette>()!;
}

/// Solid (never see-through) colours for status chips and notices.
abstract final class Tone {
  /// A deep, fully opaque version of [hue] that white text can sit on.
  static Color fill(Color hue) {
    // Bright colours (amber) keep their colour and take navy text.
    if (_contrast(hue, Brand.navy) >= 6.5) return hue;
    var c = hue;
    for (var i = 0; i < 12 && _contrast(c, Colors.white) < 4.5; i++) {
      c = Color.lerp(c, Colors.black, 0.1)!;
    }
    return c;
  }

  /// Text colour for a chip filled with [fill]: white, or navy on light fills.
  static Color on(Color fill) =>
      _contrast(fill, Colors.white) >= 3.2 ? Colors.white : Brand.navy;

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }
}
