import 'package:material_ui/material_ui.dart';

/// Palette de l'application MIAGED : source unique pour toutes les couleurs.
const Color kPrimary = Color(0xFF00BCD4); // turquoise de la barre du haut
const Color kPrimaryDark = Color(
  0xFF00838F,
); // textes et boutons (bon contraste)
const Color kPrimaryLight = Color(0xFFE0F7FA); // pastilles et zones teintées
const Color kAccent = Color(0xFFFF9800); // orange de l'onglet actif
const Color kTextDark = Color(0xFF263238); // titres et textes principaux

/// Thème global de l'application.

ThemeData buildAppTheme() {
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kPrimary, primary: kPrimary),
    scaffoldBackgroundColor: const Color(0xFFF5F7F8),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 2,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: buttonShape,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kPrimary,
        minimumSize: const Size(0, 48),
        shape: buttonShape,
        side: const BorderSide(color: kPrimary),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: UnderlineInputBorder(),
      floatingLabelStyle: TextStyle(color: kPrimary),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
