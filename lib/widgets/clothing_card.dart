import 'package:flutter/material.dart';

import '../models/clothing.dart';
import 'clothing_image.dart';

/// Turquoise foncé : meilleur contraste que le turquoise de la barre du haut
/// pour le texte sur fond blanc.
const Color _kPriceColor = Color(0xFF00838F);

/// Carte d'un vêtement (image, titre, taille, prix), utilisée dans la liste
/// des vêtements et dans le panier.
class ClothingCard extends StatelessWidget {
  final Clothing clothing;
  final VoidCallback? onTap;

  /// Widget affiché à droite (ex. la croix de suppression du panier).
  final Widget? trailing;

  const ClothingCard({
    super.key,
    required this.clothing,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withAlpha(40),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // Image arrondie
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ClothingImage(
                  source: clothing.image,
                  width: 92,
                  height: 112,
                ),
              ),
              const SizedBox(width: 14),

              // Titre, taille, prix
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clothing.titre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF263238),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Taille : ${clothing.taille}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _kPriceColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      clothing.prixFormate,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: _kPriceColor,
                      ),
                    ),
                  ],
                ),
              ),

              // À droite : action du panier, ou flèche indiquant un clic possible
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}