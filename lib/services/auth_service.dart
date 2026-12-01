import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

/// Vérifie les identifiants dans la collection Firestore `users`.
class AuthService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Retourne l'utilisateur si login + mot de passe sont corrects,
  /// sinon `null` (un message est alors écrit dans la console).
  Future<AppUser?> login(String login, String password) async {
    final id = login.trim();

    if (id.isEmpty || password.isEmpty) {
      debugPrint('[LOGIN] Champs vides : login et password sont obligatoires.');
      return null;
    }
    if (id.contains('/')) {
      debugPrint('[LOGIN] Login invalide : "$id".');
      return null;
    }

    try {
      final doc = await _db.collection('users').doc(id).get();

      if (!doc.exists) {
        debugPrint('[LOGIN] Utilisateur inexistant : "$id".');
        return null;
      }

      final data = doc.data() ?? <String, dynamic>{};
      if ((data['password'] ?? '').toString() != password) {
        debugPrint('[LOGIN] Mot de passe incorrect pour "$id".');
        return null;
      }

      debugPrint('[LOGIN] Connexion réussie : "$id".');
      return AppUser.fromMap(doc.id, data);
    } catch (e) {
      debugPrint('[LOGIN] Erreur Firestore : $e');
      return null;
    }
  }
}
