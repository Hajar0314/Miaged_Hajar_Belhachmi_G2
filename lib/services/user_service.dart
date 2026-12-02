import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Lecture / mise à jour du profil dans la collection `users`.
class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<AppUser?> getUser(String login) async {
    final doc = await _db.collection('users').doc(login).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Future<void> updateUser(AppUser user) {
    return _db.collection('users').doc(user.login).update(user.toMap());
  }
}
