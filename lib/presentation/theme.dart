import 'package:flutter/material.dart';

import '../domain/seat.dart';

const bg = Color(0xFF1C1714);
const surface = Color(0xFF2A221D);
const ivory = Color(0xFFF3E9DC);
const muted = Color(0xFFBBAA99);
const soldColor = Color(0xFF4A3F37);
const amber = Color(0xFFE0B04A);

const tierColors = {
  PriceTier.platinum: Color(0xFFD4A5B8),
  PriceTier.gold: amber,
  PriceTier.silver: Color(0xFF97B3A4),
  PriceTier.bronze: Color(0xFFC07E62),
};

String taka(int value) =>
    '৳${value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',')}';

final appTheme = ThemeData(
  fontFamily: 'Figtree',
  brightness: Brightness.dark,
  scaffoldBackgroundColor: bg,
  colorScheme: const ColorScheme.dark(
    primary: ivory,
    onPrimary: bg,
    surface: surface,
    onSurface: ivory,
  ),
  appBarTheme: const AppBarTheme(backgroundColor: bg),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
);
