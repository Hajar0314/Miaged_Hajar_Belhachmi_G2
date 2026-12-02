import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../widgets/clothing_image.dart';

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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    color: Colors.grey, fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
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
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ClothingImage(
                    source: c.image,
                    width: double.infinity,
                    height: 340,
                  ),
                ),
                const SizedBox(height: 16),
                Text(c.titre,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _infoRow('Catégorie', c.categorie),
                _infoRow('Taille', c.taille),
                _infoRow('Marque', c.marque),
                _infoRow('Prix', c.prixFormate),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Retour'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _adding ? null : _addToCart,
                        child: _adding
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Ajouter au panier'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
