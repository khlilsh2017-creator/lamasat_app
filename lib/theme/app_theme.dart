import 'package:flutter/material.dart';

class LamasatColors {
  // ألوان الشعار الحقيقية (أزرق ملكي + برتقالي دافئ + أبيض ناصع)
  static const Color blue = Color(0xFF104080);
  static const Color blueLight = Color(0xFF1D5BB0);
  static const Color blueDark = Color(0xFF0A2A56);
  static const Color orange = Color(0xFFF08010);
  static const Color orangeLight = Color(0xFFFF9F38);
  static const Color orangeSoft = Color(0xFFFFF3E4);

  static const Color bgLight = Color(0xFFF4F6FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF0F1E36);
  static const Color mutedLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  static const Color bgDark = Color(0xFF0B1324);
  static const Color cardDark = Color(0xFF13203B);
  static const Color textDark = Color(0xFFF1F5F9);
  static const Color mutedDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF233559);

  static const Color success = Color(0xFF16A34A);
  static const Color danger = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);
}

class LamasatFX {
  static const LinearGradient blueHeader = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [LamasatColors.blueLight, LamasatColors.blue, LamasatColors.blueDark],
  );

  static const LinearGradient orangeAccent = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [LamasatColors.orangeLight, LamasatColors.orange],
  );

  static const LinearGradient vipCard = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [LamasatColors.blueLight, LamasatColors.blue, LamasatColors.blueDark],
  );

  static List<BoxShadow> softShadow(bool isDark) => [
        BoxShadow(
          color: isDark
              ? Colors.black.withOpacity(0.35)
              : LamasatColors.blue.withOpacity(0.08),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> orangeGlow() => [
        BoxShadow(
          color: LamasatColors.orange.withOpacity(0.3),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];
}

class AppTheme {
  static ThemeData build(bool isDark) {
    final bg = isDark ? LamasatColors.bgDark : LamasatColors.bgLight;
    final card = isDark ? LamasatColors.cardDark : LamasatColors.cardLight;
    final text = isDark ? LamasatColors.textDark : LamasatColors.textLight;
    final muted = isDark ? LamasatColors.mutedDark : LamasatColors.mutedLight;
    final border = isDark ? LamasatColors.borderDark : LamasatColors.borderLight;

    final scheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: isDark ? LamasatColors.orangeLight : LamasatColors.blue,
      onPrimary: Colors.white,
      secondary: LamasatColors.orange,
      onSecondary: Colors.white,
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
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: LamasatPageTransitionsBuilder(),
          TargetPlatform.iOS: LamasatPageTransitionsBuilder(),
          TargetPlatform.linux: LamasatPageTransitionsBuilder(),
          TargetPlatform.macOS: LamasatPageTransitionsBuilder(),
          TargetPlatform.windows: LamasatPageTransitionsBuilder(),
        },
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LamasatColors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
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
          side: BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LamasatColors.blue,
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
        selectedColor: LamasatColors.orange,
        labelStyle: TextStyle(
          color: text,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 12.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        hintStyle: TextStyle(color: muted, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LamasatColors.orange, width: 1.8),
        ),
      ),
    );
  }
}

/// دخول ناعم بطريقة Material الأصلية، ورجوع سلس بالانزلاق بدون تشوه أو تكبير مزعج
class LamasatPageTransitionsBuilder extends PageTransitionsBuilder {
  const LamasatPageTransitionsBuilder();

  static const ZoomPageTransitionsBuilder _forwardBuilder =
      ZoomPageTransitionsBuilder();
  static const CupertinoPageTransitionsBuilder _reverseBuilder =
      CupertinoPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (animation.status == AnimationStatus.reverse) {
      return _reverseBuilder.buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return _forwardBuilder.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
