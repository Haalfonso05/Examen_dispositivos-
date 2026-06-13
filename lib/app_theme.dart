import 'package:flutter/material.dart';

class AppTheme {
  static const ivory = Color(0xFFFAF3E0);
  static const peach = Color(0xFFF4B183);
  static const caramel = Color(0xFFB07230);
  static const warmGray = Color(0xFF6B625A);
  static const softBlack = Color(0xFF2D2A26);

  static const olive = caramel;
  static const oliveDark = Color(0xFF8A5520);
  static const peachLight = Color(0xFFFBD4B4);
  static const ivoryDark = Color(0xFFEDE3CA);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: ivory,
        colorScheme: const ColorScheme.light(
          primary: caramel,
          secondary: peach,
          surface: ivory,
          onPrimary: Colors.white,
          onSecondary: softBlack,
          onSurface: softBlack,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: ivoryDark, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: ivoryDark, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: caramel, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD9534F), width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD9534F), width: 2),
          ),
          hintStyle: const TextStyle(color: warmGray, fontSize: 15),
          labelStyle: const TextStyle(color: warmGray, fontSize: 15),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: caramel,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 2,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: softBlack, fontSize: 16),
          bodyMedium: TextStyle(color: warmGray, fontSize: 14),
          titleLarge: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
          titleMedium: TextStyle(
            color: softBlack,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
