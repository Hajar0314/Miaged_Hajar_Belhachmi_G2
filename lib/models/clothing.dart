/// Vêtement (document de la collection `clothes`).
class Clothing {
  final String id;
  final String titre;
  final String categorie;
  final String taille;
  final String marque;
  final double prix;

  /// Chemin d'asset (assets/images/xxx.jpg), URL http, ou image en base64.
  final String image;

  const Clothing({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.taille,
    required this.marque,
    required this.prix,
    required this.image,
  });

  factory Clothing.fromMap(String id, Map<String, dynamic> data) {
    final rawPrix = data['prix'];
    double prix = 0;
    if (rawPrix is num) {
      prix = rawPrix.toDouble();
    } else if (rawPrix != null) {
      prix = double.tryParse(rawPrix.toString().replaceAll(',', '.')) ?? 0;
    }
    return Clothing(
      id: id,
      titre: (data['titre'] ?? '').toString(),
      categorie: (data['categorie'] ?? '').toString(),
      taille: (data['taille'] ?? '').toString(),
      marque: (data['marque'] ?? '').toString(),
      prix: prix,
      image: (data['image'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'titre': titre,
        'categorie': categorie,
        'taille': taille,
        'marque': marque,
        'prix': prix,
        'image': image,
      };

  /// Prix affiché, ex. "59.90 €".
  String get prixFormate => '${prix.toStringAsFixed(2)} €';
}
