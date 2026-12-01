import 'package:flutter/material.dart';

/// Couleurs et thème global de l'application MIAGED.
const Color kPrimary = Color(0xFF00BCD4); // turquoise de la barre du haut
const Color kAccent = Color(0xFFFF9800); // orange de l'onglet actif

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kPrimary, primary: kPrimary),
    scaffoldBackgroundColor: const Color(0xFFFAFAFA),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 2,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: UnderlineInputBorder(),
    ),
  );
}
