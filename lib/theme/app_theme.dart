import 'package:flutter/material.dart';

import '../models/app_settings.dart';

// ---------------------------------------------------------------------------
// AMANI Security Coach - Design Tokens
// Dark-first cybersecurity dashboard aesthetic
// ---------------------------------------------------------------------------

// Backgrounds
const Color kBackground = Color(0xFF020612);
const Color kSurface = Color(0xFF09111F);
const Color kCardBg = Color(0xFF101827);
const Color kElevated = Color(0xFF172033);
const Color kSurfaceGlow = Color(0xFF13243A);

// Glows
const Color kGlowPrimary = Color(0xFF2DD4BF);
const Color kGlowDanger = Color(0xFFF87171);
const Color kGlowWarning = Color(0xFFFBBF24);
const Color kGlowSuccess = Color(0xFF34D399);

// Text
const Color kTextPrimary = Color(0xFFF1F5F9);
const Color kTextSecondary = Color(0xFFCBD5E1);
const Color kTextMuted = Color(0xFF8492A6);

// Borders
const Color kBorder = Color(0xFF2C3B52);
const Color kBorderDim = Color(0xFF1E293B);

// Cyber accents
const Color kCyberTeal = Color(0xFF2DD4BF);
const Color kCyberRed = Color(0xFFF87171);
const Color kCyberOrange = Color(0xFFF97316);
const Color kCyberGold = Color(0xFFFBBF24);
const Color kCyberBlue = Color(0xFF60A5FA);
const Color kCyberPurple = Color(0xFFA78BFA);

// Spacing and sizing
const double kSpacingXs = 4;
const double kSpacingSm = 8;
const double kSpacingMd = 16;
const double kSpacingLg = 24;
const double kSpacingXl = 32;

const double kRadiusSm = 8;
const double kRadiusMd = 16;
const double kRadiusLg = 20;
const double kRadiusXl = 24;

const double kMinTapTarget = 48;
const double kControlCardMinHeight = 96;
const double kStatCardMinHeight = 100;
const double kListTileMinHeight = 56;

const double kIconSizeSm = 16;
const double kIconSizeMd = 20;
const double kIconSizeLg = 24;

const EdgeInsets kScreenPadding = EdgeInsets.all(kSpacingMd);
const EdgeInsets kCardPadding = EdgeInsets.all(kSpacingMd);
const EdgeInsets kSectionHeaderPadding = EdgeInsets.fromLTRB(
  kSpacingMd,
  kSpacingLg,
  kSpacingMd,
  12,
);

const LinearGradient kAppBackgroundGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0xFF07111F),
    kBackground,
    Color(0xFF050812),
  ],
);

const LinearGradient kPremiumCardGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF182235),
    Color(0xFF101827),
    Color(0xFF0B1220),
  ],
);

const LinearGradient kSubtlePanelGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF1A263A),
    Color(0xFF111827),
  ],
);

// ---------------------------------------------------------------------------
// Typography helpers
// ---------------------------------------------------------------------------
TextStyle kTitleLarge({Color? color}) => TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w900,
      height: 1.3,
      color: color ?? kTextPrimary,
    );

TextStyle kTitleMedium({Color? color}) => TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.4,
      color: color ?? kTextPrimary,
    );

TextStyle kBody({Color? color}) => TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: color ?? kTextSecondary,
    );

TextStyle kLabel({Color? color}) => TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.4,
      color: color ?? kTextMuted,
    );

// ---------------------------------------------------------------------------
// Glow box shadow helpers
// ---------------------------------------------------------------------------
List<BoxShadow> glowShadow(Color color,
        {double blur = 20, double spread = 1}) =>
    [
      BoxShadow(
        color: color.withValues(alpha: 0.25),
        blurRadius: blur,
        spreadRadius: spread,
      ),
    ];

List<BoxShadow> premiumShadow({Color? accent, bool lifted = true}) => [
      BoxShadow(
        color: Colors.black.withValues(alpha: lifted ? 0.42 : 0.28),
        blurRadius: lifted ? 24 : 14,
        offset: Offset(0, lifted ? 14 : 8),
      ),
      BoxShadow(
        color: Colors.white.withValues(alpha: 0.045),
        blurRadius: 1,
        offset: const Offset(-1, -1),
      ),
      if (accent != null)
        BoxShadow(
          color: accent.withValues(alpha: 0.18),
          blurRadius: 26,
          spreadRadius: -8,
          offset: const Offset(0, 10),
        ),
    ];

BoxDecoration premiumCardDecoration({
  Color? accent,
  double radius = kRadiusLg,
  bool lifted = true,
}) {
  final borderColor = accent == null
      ? Colors.white.withValues(alpha: 0.08)
      : accent.withValues(alpha: 0.36);
  return BoxDecoration(
    gradient: kPremiumCardGradient,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor),
    boxShadow: premiumShadow(accent: accent, lifted: lifted),
  );
}

BoxDecoration subtlePanelDecoration({
  Color? accent,
  double radius = kRadiusMd,
}) {
  return BoxDecoration(
    gradient: kSubtlePanelGradient,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color:
          (accent ?? kBorder).withValues(alpha: accent == null ? 0.75 : 0.32),
    ),
  );
}

Color colorFromHex(String value, Color fallback) {
  final normalized = value.replaceAll('#', '').trim();
  if (normalized.length != 6 && normalized.length != 8) return fallback;
  final parsed = int.tryParse(normalized, radix: 16);
  if (parsed == null) return fallback;
  return Color(normalized.length == 6 ? 0xFF000000 | parsed : parsed);
}

List<BoxShadow> raised3DShadow({Color? accent}) {
  return [
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.055),
      blurRadius: 1,
      offset: const Offset(-1, -1),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.36),
      blurRadius: 18,
      offset: const Offset(0, 10),
    ),
    if (accent != null)
      BoxShadow(
        color: accent.withValues(alpha: 0.16),
        blurRadius: 22,
        spreadRadius: -6,
        offset: const Offset(0, 8),
      ),
  ];
}

Border border3D({Color? accent}) {
  // Flutter cannot paint non-uniform Border colors together with borderRadius.
  // Keep depth in shadows, and use one border color so rounded cards are safe.
  return Border.all(
    color: (accent ?? kBorder).withValues(alpha: accent == null ? 0.75 : 0.38),
  );
}

// ---------------------------------------------------------------------------
// App Theme
// ---------------------------------------------------------------------------
ThemeData amaniDarkTheme([AppSettings settings = const AppSettings()]) {
  final accent = colorFromHex(settings.accentColor, kCyberTeal);
  final background = colorFromHex(settings.backgroundColor, kBackground);
  final scheme = ColorScheme.dark(
    primary: accent,
    onPrimary: background,
    secondary: kCyberBlue,
    surface: kCardBg,
    surfaceContainerHighest: kSurface,
    error: kCyberRed,
    onError: background,
    onSurface: kTextPrimary,
    outline: kBorder,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    cardTheme: CardThemeData(
      color: kCardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusLg)),
      shadowColor: Colors.black,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: kSurface.withValues(alpha: 0.96),
      foregroundColor: kTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: kTextPrimary,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kSurface.withValues(alpha: 0.98),
      indicatorColor: accent.withValues(alpha: 0.20),
      indicatorShape: const StadiumBorder(),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? accent : kTextMuted, size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected ? kTextPrimary : kTextMuted,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        );
      }),
    ),
    dividerTheme:
        DividerThemeData(color: kBorder.withValues(alpha: 0.7), thickness: 1),
    chipTheme: const ChipThemeData(
      backgroundColor: kElevated,
      side: BorderSide.none,
      shape: StadiumBorder(),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurfaceGlow.withValues(alpha: 0.52),
      hintStyle: kBody(color: kTextMuted),
      labelStyle: kLabel(color: kTextSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: kBorder.withValues(alpha: 0.8)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: kBorder.withValues(alpha: 0.8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accent.withValues(alpha: 0.85)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, kMinTapTarget),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(kElevated),
        shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    ),
    visualDensity: VisualDensity.standard,
    fontFamilyFallback: const [
      'Segoe UI',
      'Tahoma',
      'Arial',
      'Noto Sans Arabic',
      'sans-serif',
    ],
  );
}

ThemeData amaniLightTheme() {
  // Fallback light theme; the app is dark-first.
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusLg)),
    ),
    appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    visualDensity: VisualDensity.standard,
  );
}
