import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../theme.dart';
import '../widgets/clothing_card.dart';

/// Turquoise foncé : bon contraste sur fond blanc.
const Color _kTotalColor = Color(0xFF00838F);

/// Onglet "Panier" (US#4) : liste, total général, suppression par une croix.
class CartPage extends StatefulWidget {
  final AppUser user;
  const CartPage({super.key, required this.user});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  /// Largeur maximale du contenu (même valeur que la page « Acheter »).
  static const double _maxContentWidth = 720;

  final _cartService = CartService();
  late final Stream<List<Clothing>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _cartService.watchCart(widget.user.login);
  }

  Future<void> _remove(Clothing item) async {
    try {
      await _cartService.remove(widget.user.login, item.id);
    } catch (e) {
      debugPrint('[CART] Erreur suppression : $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            const SnackBar(content: Text('Impossible de retirer ce produit.')));
    }
  }

  Widget _message(String text) {
    return Center(
      child: Text(
        text,
        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: StreamBuilder<List<Clothing>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('[CART] Erreur : ${snapshot.error}');
            return _message('Impossible de charger le panier.');
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: kPrimary),
            );
          }
          final items = snapshot.data!;
          final total = items.fold<double>(0, (sum, c) => sum + c.prix);

          return LayoutBuilder(
            builder: (context, constraints) {
              // Marges latérales qui centrent le contenu sur grand écran.
              final side =
                  math.max(0.0, (constraints.maxWidth - _maxContentWidth) / 2);

              return Column(
                children: [
                  Expanded(
                    child: items.isEmpty
                        ? _message('Votre panier est vide.')
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(side, 10, side, 16),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return ClothingCard(
                                clothing: item,
                                trailing: IconButton(
                                  icon: const Icon(Icons.close,
                                      color: Colors.red),
                                  tooltip: 'Retirer',
                                  onPressed: () => _remove(item),
                                ),
                              );
                            },
                          ),
                  ),

                  // --- Total général ---
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(side + 24, 18, side + 24, 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(25),
                          blurRadius: 12,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          '${total.toStringAsFixed(2)} €',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: _kTotalColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}