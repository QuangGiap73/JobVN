import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTheme {
  static const primary = Color(0xFF6155F5);
  static const linkColor = Color(0xFF6155F5);
  static ThemeData get light {
    final interTextTheme = GoogleFonts.interTextTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: const Color(0xFFFAFAFC),
      ),
      scaffoldBackgroundColor: const Color(0xFFF8F8FB),
      textTheme: interTextTheme,
      primaryTextTheme: interTextTheme,
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: Colors.white.withValues(alpha: .72),
        hintStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 17 / 14,
          letterSpacing: 0,
          color: Color(0x801A1A1A),
        ),
        constraints: const BoxConstraints(minHeight: 45, maxHeight: 45),
        contentPadding: const EdgeInsets.fromLTRB(18, 14, 24, 14),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 45,
          maxWidth: 45,
          minHeight: 45,
          maxHeight: 45,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 45,
          maxWidth: 45,
          minHeight: 45,
          maxHeight: 45,
        ),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: Color(0x331A1A1A), width: 1),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: Color(0x331A1A1A), width: 1),
        ),
        disabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: Color(0x331A1A1A), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primary, width: 1.4),
        ),
        errorMaxLines: 2,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1,
            letterSpacing: 0,
            color: Colors.white,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: linkColor,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1,
            letterSpacing: 0,
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.solid,
            decorationColor: linkColor,
          ),
        ),
      ),
    );
  }
}
