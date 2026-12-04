import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';

/// Accès à la collection Firestore `clothes`.
class ClothingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Flux en temps réel de tous les vêtements.
  Stream<List<Clothing>> watchClothes() {
    return _db
        .collection('clothes')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Clothing.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Ajoute un nouveau vêtement dans la collection `clothes`.
  Future<void> addClothing(Clothing clothing) {
    return _db.collection('clothes').add(clothing.toMap());
  }
}
