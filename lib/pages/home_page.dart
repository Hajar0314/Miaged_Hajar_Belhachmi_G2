import 'package:flutter/material.dart';

import '../models/app_user.dart';

/// Page provisoire : elle sera remplacée à l'étape 2
/// (liste des vêtements + BottomNavigationBar).
class HomePage extends StatelessWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MIAGED')),
      body: Center(
        child: Text(
          'Connecté en tant que ${user.login}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
