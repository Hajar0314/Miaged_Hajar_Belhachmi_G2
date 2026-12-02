import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../theme.dart';
import 'cart_page.dart';
import 'profile_page.dart';
import 'shop_page.dart';

/// Page principale : contenu de l'onglet + BottomNavigationBar (US#2).
class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0; // 0 = Acheter (page actuelle par défaut)
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ShopPage(user: widget.user),
      CartPage(user: widget.user),
      ProfilePage(user: widget.user),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: kAccent, // onglet actif : couleur différente
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_basket),
            label: 'Panier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
