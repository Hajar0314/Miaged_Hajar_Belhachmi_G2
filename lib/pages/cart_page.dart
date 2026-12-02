import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../widgets/clothing_image.dart';

/// Onglet "Panier" (US#4) : liste, total général, suppression par une croix.
class CartPage extends StatefulWidget {
  final AppUser user;
  const CartPage({super.key, required this.user});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: StreamBuilder<List<Clothing>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('[CART] Erreur : ${snapshot.error}');
            return const Center(
                child: Text('Impossible de charger le panier.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          final total = items.fold<double>(0, (sum, c) => sum + c.prix);

          return Column(
            children: [
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('Votre panier est vide.'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: ClothingImage(
                                source: item.image,
                                width: 64,
                                height: 80,
                              ),
                            ),
                            title: Text(
                              item.titre,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                                'Taille : ${item.taille}  •  ${item.prixFormate}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              tooltip: 'Retirer',
                              onPressed: () => _remove(item),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('${total.toStringAsFixed(2)} €',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
