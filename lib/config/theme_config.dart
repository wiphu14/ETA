import 'package:flutter/material.dart';

class AppTheme {
  // สีหลักระบบ - โทนสีฟ้าทันสมัย
  static const Color primaryBlue = Color(0xFF0EA5E9); // Sky Blue
  static const Color secondaryBlue = Color(0xFF06B6D4); // Cyan
  static const Color darkBlue = Color(0xFF0284C7);
  static const Color lightBlue = Color(0xFFE0F2FE);
  static const Color paleBlue = Color(0xFFF0F9FF);
  
  // สีเสริม
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // สีพื้นฐาน
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1F2937);
  static const Color grey = Color(0xFF6B7280);
  static const Color lightGrey = Color(0xFFF3F4F6);
  static const Color borderGrey = Color(0xFFE5E7EB);

  // Gradient สวยๆ
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, secondaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [lightBlue, paleBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Text Styles (ใช้ฟอนต์ Thai Prompt จาก pubspec.yaml)
  static TextTheme textTheme = const TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: black,
      height: 1.2,
    ),
    displayMedium: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 28,
      fontWeight: FontWeight.bold,
      color: black,
      height: 1.2,
    ),
    displaySmall: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: black,
      height: 1.3,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: black,
      height: 1.3,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: black,
      height: 1.3,
    ),
    titleLarge: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: black,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: black,
      height: 1.4,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 16,
      fontWeight: FontWeight.normal,
      color: black,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 14,
      fontWeight: FontWeight.normal,
      color: black,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 12,
      fontWeight: FontWeight.normal,
      color: grey,
      height: 1.5,
    ),
    labelLarge: TextStyle(
      fontFamily: 'ThaiPrompt',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: white,
      height: 1.4,
    ),
  );

  // Theme Data
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'ThaiPrompt',
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: lightGrey,
    colorScheme: const ColorScheme.light(
      primary: primaryBlue,
      secondary: secondaryBlue,
      surface: white,
      error: error,
      onPrimary: white,
      onSecondary: white,
      onSurface: black,
      onError: white,
    ),
    
    // App Bar Theme
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: white,
      foregroundColor: black,
      titleTextStyle: TextStyle(
        fontFamily: 'ThaiPrompt',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: black,
      ),
      iconTheme: IconThemeData(color: black),
    ),

    // Card Theme
    cardTheme: const CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      color: white,
      margin: EdgeInsets.all(0),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderGrey, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderGrey, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: error, width: 2),
      ),
      labelStyle: const TextStyle(
        fontFamily: 'ThaiPrompt',
        fontSize: 14,
        color: grey,
      ),
      hintStyle: const TextStyle(
        fontFamily: 'ThaiPrompt',
        fontSize: 14,
        color: grey,
      ),
    ),

    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: 'ThaiPrompt',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Text Button Theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontFamily: 'ThaiPrompt',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // Floating Action Button Theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 4,
      backgroundColor: primaryBlue,
      foregroundColor: white,
    ),

    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: white,
      selectedItemColor: primaryBlue,
      unselectedItemColor: grey,
      selectedLabelStyle: TextStyle(
        fontFamily: 'ThaiPrompt',
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: 'ThaiPrompt',
        fontSize: 12,
        fontWeight: FontWeight.normal,
      ),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    textTheme: textTheme,
  );

  // Shadows
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: primaryBlue.withAlpha(20), // แทน withOpacity(0.08)
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: primaryBlue.withAlpha(76), // แทน withOpacity(0.3)
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}

// Extension สำหรับ Responsive Design
extension ResponsiveSize on BuildContext {
  double get width => MediaQuery.of(this).size.width;
  double get height => MediaQuery.of(this).size.height;
  
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 900;
  bool get isDesktop => width >= 900;
  
  double responsiveValue({
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }
}