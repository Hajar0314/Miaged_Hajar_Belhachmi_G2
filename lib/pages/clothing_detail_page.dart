import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../widgets/clothing_image.dart';

/// Turquoise foncé : bon contraste sur fond blanc.
const Color _kPriceColor = Color(0xFF00838F);

/// Détail d'un vêtement (US#3).
class ClothingDetailPage extends StatefulWidget {
  final Clothing clothing;
  final AppUser user;
  const ClothingDetailPage({
    super.key,
    required this.clothing,
    required this.user,
  });

  @override
  State<ClothingDetailPage> createState() => _ClothingDetailPageState();
}

class _ClothingDetailPageState extends State<ClothingDetailPage> {
  static const double _maxWidth = 520;

  final _cartService = CartService();
  bool _adding = false;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addToCart() async {
    if (_adding) return;
    setState(() => _adding = true);
    try {
      final added =
          await _cartService.add(widget.user.login, widget.clothing);
      _showMessage(
          added ? 'Ajouté au panier.' : 'Ce vêtement est déjà dans votre panier.');
    } catch (e) {
      debugPrint('[CART] Erreur ajout : $e');
      _showMessage('Impossible d\'ajouter au panier.');
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  /// Une ligne d'information : icône dans une pastille, libellé et valeur.
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F7FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: _kPriceColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF263238))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.clothing;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Image avec ombre douce ---
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ClothingImage(
                      source: c.image,
                      width: double.infinity,
                      height: 360,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // --- Carte d'informations ---
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              c.titre,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF263238),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            c.prixFormate,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: _kPriceColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Divider(color: Colors.grey.shade200),
                      _infoRow(Icons.category_outlined, 'Catégorie', c.categorie),
                      _infoRow(Icons.straighten, 'Taille', c.taille),
                      _infoRow(Icons.sell_outlined, 'Marque', c.marque),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // --- Boutons toujours visibles en bas de l'écran ---
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              heightFactor: 1, // la barre prend uniquement la hauteur des boutons
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Retour'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _adding ? null : _addToCart,
                        child: _adding
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Ajouter au panier'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}