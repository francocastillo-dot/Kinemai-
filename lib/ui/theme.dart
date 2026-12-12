import 'package:flutter/material.dart';

const kBg = Color(0xFF0F0E0C);
const kCard = Color(0xFF191714);
const kCard2 = Color(0xFF231F1B);
const kMint = Color(0xFF4FE3B5);
const kInk = Color(0xFFF4F0E8);
const kBorder = Color(0x1AFFFFFF);

Color ink(int alpha) => kInk.withAlpha(alpha);

// Cuatro tamaños (32, 20, 15, 12) y dos pesos (400 y 700).
const tDisplay = TextStyle(
    fontFamily: 'Sora', fontSize: 32, fontWeight: FontWeight.w700, color: kInk, height: 1.1);
const tTitle = TextStyle(
    fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700, color: kInk, height: 1.2);
const tBody = TextStyle(
    fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w400, color: Color(0xCCF4F0E8), height: 1.4);
const tCaption = TextStyle(
    fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w400, color: Color(0x99F4F0E8), height: 1.3);
const tBodyBold = TextStyle(
    fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700, color: kInk, height: 1.4);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kMint,
    brightness: Brightness.dark,
  ).copyWith(
    primary: kMint,
    onPrimary: const Color(0xFF05241A),
    surface: kBg,
    onSurface: kInk,
    surfaceTint: Colors.transparent,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kBg,
    fontFamily: 'Inter',
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kCard,
      surfaceTintColor: Colors.transparent,
      indicatorColor: kMint.withAlpha(46),
      labelTextStyle: const WidgetStatePropertyAll(tCaption),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: kCard2,
      selectedColor: kMint.withAlpha(46),
      side: const BorderSide(color: kBorder),
      labelStyle: tBody,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    sliderTheme: const SliderThemeData(activeTrackColor: kMint, thumbColor: kMint),
  );
}

/// Campo de texto con el estilo de la app.
InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      labelStyle: tCaption,
      filled: true,
      fillColor: kCard2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
