import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';

/// Panier d'un utilisateur : sous-collection `users/<login>/cart`.
/// Chaque vêtement du panier est un document dont l'ID est celui du vêtement.
class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _cart(String login) =>
      _db.collection('users').doc(login).collection('cart');

  /// Flux en temps réel du panier.
  Stream<List<Clothing>> watchCart(String login) {
    return _cart(login).snapshots().map(
          (snap) => snap.docs
              .map((doc) => Clothing.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Ajoute un vêtement au panier. Retourne false s'il y était déjà.
  Future<bool> add(String login, Clothing clothing) async {
    final ref = _cart(login).doc(clothing.id);
    final snap = await ref.get();
    if (snap.exists) return false;
    await ref.set(clothing.toMap());
    return true;
  }

  /// Retire un vêtement du panier.
  Future<void> remove(String login, String clothingId) {
    return _cart(login).doc(clothingId).delete();
  }
}
