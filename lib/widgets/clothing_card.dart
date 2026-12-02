import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import 'clothing_image.dart';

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
      elevation: 1.5,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 112,
          child: Row(
            children: [
              ClothingImage(source: clothing.image, width: 96, height: 112),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clothing.titre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text('Taille : ${clothing.taille}',
                        style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 8),
                    Text(
                      clothing.prixFormate,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
