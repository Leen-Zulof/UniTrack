import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;
  ThemeData get themeData => _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme;

  void toggleTheme(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }
}

class AppColors {
  // ================= LIGHT THEME =================
  static const Color lightBackground = Colors.white;
  static const Color lightCard = Color(0xFFF3F4F6);
  static const Color lightPrimary = Color(0xFF0D47A1);
  static const Color lightText = Colors.black87;

  // ================= DARK THEME =================
  static const Color darkBackground = Color(0xFF0B1A33);
  static const Color darkCard = Color(0xFF15294B);
  static const Color darkField = Color(0xFF1D3458);
  static const Color darkPrimary = Color(0xFF2196F3);
  static const Color darkText = Colors.white70;

  // ================= APP BAR =================
  static const Color lightAppBar = Color(0xFFFFFFFF);
  static const Color darkAppBar = Color(0xFF102544);

  // ================= ACCENT COLORS =================
  static const Color accentBlue = Color(0xFF42A5F5);
  static const Color accentPurple = Color(0xFF7E57C2);
  static const Color accentGreen = Color(0xFF66BB6A);
  static const Color accentOrange = Color(0xFFFFA726);

  static const Color info = Color(0xFF29B6F6);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color error = Color(0xFFE57373);
}

class AppTheme {
  // ================= LIGHT THEME =================
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,

    scaffoldBackgroundColor: AppColors.lightBackground,
    primaryColor: AppColors.lightPrimary,

    cardTheme: CardThemeData(
      color: AppColors.lightCard,
      elevation: 4,
      shadowColor:
          AppColors.lightPrimary.withAlpha((0.15 * 255).round()),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    iconTheme: const IconThemeData(
      color: Colors.black87,
    ),

    appBarTheme: AppBarTheme(
      // colorful AppBar for light mode with rounded bottom corners
      backgroundColor: AppColors.accentBlue,
      elevation: 4,
      centerTitle: true,
      iconTheme: const IconThemeData(
        color: Colors.white,
      ),
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      shadowColor: AppColors.accentOrange.withAlpha((0.18 * 255).round()),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
    ),

    textTheme: TextTheme(
      titleMedium: TextStyle(
        color: AppColors.lightText,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        color: AppColors.lightText,
        fontSize: 18,
      ),
      bodyMedium: TextStyle(
        color: AppColors.lightText,
        fontSize: 16,
      ),
      bodySmall: TextStyle(
        color: AppColors.lightText,
        fontSize: 14,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightCard,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.transparent,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.accentBlue,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.error,
        ),
      ),
      hintStyle: const TextStyle(
        color: Colors.black54,
      ),
      labelStyle: TextStyle(
        color: AppColors.lightPrimary,
      ),
    ),

    colorScheme: const ColorScheme.light(
      primary: AppColors.lightPrimary,
      secondary: AppColors.accentPurple,
      surface: AppColors.lightCard,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSurface: AppColors.lightText,
      onError: Colors.white,
    ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        // Soft, light teal for a fresh, light look
        backgroundColor: const Color.fromARGB(255, 239, 248, 252), // light teal
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        showUnselectedLabels: true,
        elevation: 8,
      ),

    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.accentPurple,
      unselectedLabelColor: Colors.grey,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          color: AppColors.accentPurple,
          width: 2,
        ),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.lightCard,
      selectedColor:
          AppColors.accentPurple.withAlpha((0.12 * 255).round()),
      labelStyle: TextStyle(
        color: AppColors.lightText,
      ),
      secondaryLabelStyle: const TextStyle(
        color: AppColors.accentPurple,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      brightness: Brightness.light,
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accentPurple,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(
          color: AppColors.accentPurple,
        ),
      ),
    ),

    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.accentBlue,
      contentTextStyle: TextStyle(
        color: Colors.white,
      ),
    ),

    dividerColor: Colors.grey,

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    switchTheme: SwitchThemeData(
      thumbColor:
          WidgetStateProperty.all(AppColors.accentBlue),
      trackColor: WidgetStateProperty.all(
        AppColors.accentBlue.withAlpha((0.3 * 255).round()),
      ),
    ),

    floatingActionButtonTheme:
        const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accentPurple,
    ),
    // Drawer styling for light theme: subtle blue background with black list tiles
    drawerTheme: DrawerThemeData(
      backgroundColor: AppColors.accentBlue.withAlpha((0.95 * 255).round()),
      scrimColor: Colors.black26,
      elevation: 8,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: Colors.black,
      textColor: Colors.black,
    ),
  );

  // ================= DARK THEME =================
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,

    scaffoldBackgroundColor: AppColors.darkBackground,
    primaryColor: AppColors.darkPrimary,
    cardColor: AppColors.darkCard,

    cardTheme: CardThemeData(
      color: AppColors.darkCard,
      elevation: 6,
      shadowColor:
          Colors.black.withAlpha((0.4 * 255).round()),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    iconTheme: const IconThemeData(
      color: Colors.white,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkAppBar,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(
        color: Colors.white,
      ),
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
    ),

    textTheme: TextTheme(
      titleMedium: TextStyle(
        color: AppColors.darkText,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        color: AppColors.darkText,
        fontSize: 18,
      ),
      bodyMedium: TextStyle(
        color: AppColors.darkText,
        fontSize: 16,
      ),
      bodySmall: TextStyle(
        color: AppColors.darkText,
        fontSize: 14,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    
      // Drawer styling for dark theme: subtle purple tint with white list tiles
      drawerTheme: DrawerThemeData(
        backgroundColor: AppColors.accentPurple.withAlpha((0.95 * 255).round()),
        scrimColor: Colors.black26,
        elevation: 8,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: Colors.white,
        textColor: Colors.white,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkCard,
      ),
    );
}
