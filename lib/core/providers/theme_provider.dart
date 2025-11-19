import 'package:flutter/material.dart';

/// Tema renk seçenekleri
enum AppTheme { blue, purple, green, orange, pink, teal }

/// Tema yönetimi için Provider
class ThemeProvider extends ChangeNotifier {
  AppTheme _currentTheme = AppTheme.blue;
  bool _isDarkMode = false;

  AppTheme get currentTheme => _currentTheme;
  bool get isDarkMode => _isDarkMode;

  /// Tema değiştir
  void changeTheme(AppTheme theme) {
    _currentTheme = theme;
    notifyListeners();
  }

  /// Dark mode aç/kapat
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  /// Seçili temaya göre ThemeData döndür
  ThemeData getThemeData() {
    final colorScheme = _getColorScheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      // Zedge-Style: Yuvarlatılmış köşeler ve modern görünüm
      cardTheme: CardThemeData(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),

      // Modern buton stilleri - daha belirgin yuvarlatılmış köşeler
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      // Input dekorasyonları - yuvarlatılmış
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),

      // Chip stilleri
      chipTheme: ChipThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      // Navigation bar yuvarlatılmış
      navigationBarTheme: NavigationBarThemeData(
        elevation: 3,
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.all(const IconThemeData(size: 24)),
      ),

      // App bar yuvarlatılmış
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),

      // Dialog yuvarlatılmış
      dialogTheme: DialogThemeData(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),

      // Bottom sheet yuvarlatılmış
      bottomSheetTheme: const BottomSheetThemeData(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  /// Temaya göre ColorScheme oluştur
  ColorScheme _getColorScheme() {
    Color seedColor;

    switch (_currentTheme) {
      case AppTheme.blue:
        seedColor = const Color(0xFF6366F1); // İndigo/Mavi
        break;
      case AppTheme.purple:
        seedColor = const Color(0xFF9333EA); // Mor
        break;
      case AppTheme.green:
        seedColor = const Color(0xFF10B981); // Yeşil
        break;
      case AppTheme.orange:
        seedColor = const Color(0xFFF59E0B); // Turuncu
        break;
      case AppTheme.pink:
        seedColor = const Color(0xFFEC4899); // Pembe
        break;
      case AppTheme.teal:
        seedColor = const Color(0xFF14B8A6); // Teal/Turkuaz
        break;
    }

    return ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
    );
  }

  /// Tema adı al
  String getThemeName(AppTheme theme) {
    switch (theme) {
      case AppTheme.blue:
        return 'Mavi';
      case AppTheme.purple:
        return 'Mor';
      case AppTheme.green:
        return 'Yeşil';
      case AppTheme.orange:
        return 'Turuncu';
      case AppTheme.pink:
        return 'Pembe';
      case AppTheme.teal:
        return 'Turkuaz';
    }
  }

  /// Tema önizleme rengi
  Color getThemePreviewColor(AppTheme theme) {
    switch (theme) {
      case AppTheme.blue:
        return const Color(0xFF6366F1);
      case AppTheme.purple:
        return const Color(0xFF9333EA);
      case AppTheme.green:
        return const Color(0xFF10B981);
      case AppTheme.orange:
        return const Color(0xFFF59E0B);
      case AppTheme.pink:
        return const Color(0xFFEC4899);
      case AppTheme.teal:
        return const Color(0xFF14B8A6);
    }
  }
}
