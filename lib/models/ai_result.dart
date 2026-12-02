/// Résultat de l'analyse d'une image par le modèle d'IA.
class AiResult {
  /// Image réduite (400 px max) et compressée, sous forme "data:image/jpeg;base64,...".
  final String imageDataUrl;

  /// Catégorie prédite (ex. "Pantalon"), vide si l'analyse a échoué.
  final String category;

  /// Confiance du modèle entre 0 et 1.
  final double confidence;

  /// Message d'erreur éventuel.
  final String? error;

  const AiResult({
    required this.imageDataUrl,
    required this.category,
    required this.confidence,
    this.error,
  });
}
