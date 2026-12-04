import 'package:material_ui/material_ui.dart';

/// Affiche un message court (SnackBar) en bas de l'écran.
///
/// Utilisable dans n'importe quelle classe `State` : `showMessage('Texte')`.
/// Le message n'est affiché que si la page est toujours à l'écran, ce qui
/// évite les erreurs quand on l'appelle après une opération asynchrone.
extension ShowMessage on State {
  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}
