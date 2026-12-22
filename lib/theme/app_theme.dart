import 'package:flutter/material.dart';

class LamasatColors {
  static const Color navy = Color(0xFF0D1B3E);
  static const Color navyMid = Color(0xFF162A5E);
  static const Color navyDark = Color(0xFF060E24);
  static const Color gold = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFE8C96A);
  static const Color goldSoft = Color(0x33C9A84C);

  static const Color bgLight = Color(0xFFF2F4F9);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF0D1B3E);
  static const Color mutedLight = Color(0xFF6B7B99);

  static const Color bgDark = Color(0xFF080F21);
  static const Color cardDark = Color(0xFF111D3A);
  static const Color textDark = Color(0xFFF1F5F9);
  static const Color mutedDark = Color(0xFF94A3B8);

  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFE11D48);
  static const Color warning = Color(0xFFF59E0B);
}

class LamasatFX {
  static const LinearGradient navyHeader = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [LamasatColors.navyMid, LamasatColors.navy, LamasatColors.navyDark],
  );

  static const LinearGradient goldAccent = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [LamasatColors.goldLight, LamasatColors.gold],
  );

  static const LinearGradient vipCard = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF1B336B), Color(0xFF0D1B3E), Color(0xFF071029)],
  );

  static List<BoxShadow> softShadow(bool isDark) => [
        BoxShadow(
          color: isDark
              ? Colors.black.withOpacity(0.35)
              : LamasatColors.navy.withOpacity(0.08),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> goldGlow() => [
        BoxShadow(
          color: LamasatColors.gold.withOpacity(0.28),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}

class AppTheme {
  static ThemeData build(bool isDark) {
    final bg = isDark ? LamasatColors.bgDark : LamasatColors.bgLight;
    final card = isDark ? LamasatColors.cardDark : LamasatColors.cardLight;
    final text = isDark ? LamasatColors.textDark : LamasatColors.textLight;
    final muted = isDark ? LamasatColors.mutedDark : LamasatColors.mutedLight;

    final scheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: isDark ? LamasatColors.gold : LamasatColors.navy,
      onPrimary: isDark ? LamasatColors.navyDark : Colors.white,
      secondary: LamasatColors.gold,
      onSecondary: LamasatColors.navyDark,
      error: LamasatColors.danger,
      onError: Colors.white,
      surface: card,
      onSurface: text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: 'Tajawal',
      appBarTheme: AppBarTheme(
        backgroundColor: LamasatColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          fontFamily: 'Tajawal',
        ),
      ),
      cardTheme: CardTheme(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark
                ? LamasatColors.gold.withOpacity(0.18)
                : LamasatColors.gold.withOpacity(0.22),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LamasatColors.navy,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            fontFamily: 'Tajawal',
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: LamasatColors.gold,
        labelStyle: TextStyle(
          color: text,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: const TextStyle(
          color: LamasatColors.navyDark,
          fontWeight: FontWeight.w800,
          fontSize: 12.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: LamasatColors.gold.withOpacity(0.3)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: TextStyle(color: muted, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: LamasatColors.gold.withOpacity(0.28)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: LamasatColors.gold.withOpacity(0.28)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LamasatColors.gold, width: 1.8),
        ),
      ),
    );
  }
}
