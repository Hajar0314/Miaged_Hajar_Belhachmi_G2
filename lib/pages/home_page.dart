import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/cart_service.dart';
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

  /// Nombre d'articles du panier, pour le badge de l'onglet « Panier ».
  late final Stream<int> _cartCount;

  @override
  void initState() {
    super.initState();
    _pages = [
      ShopPage(user: widget.user),
      CartPage(user: widget.user),
      ProfilePage(user: widget.user),
    ];
    _cartCount = CartService()
        .watchCart(widget.user.login)
        .map((items) => items.length);
  }

  /// Icône du panier avec une pastille rouge indiquant le nombre d'articles.
  Widget _cartIcon(IconData icon, int count) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: Colors.red,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(20));

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: StreamBuilder<int>(
        stream: _cartCount,
        initialData: 0,
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 14,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: BottomNavigationBar(
                currentIndex: _index,
                onTap: (i) => setState(() => _index = i),
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                elevation: 0,
                // Critère #2 : l'onglet actif (icône + texte) change de couleur.
                selectedItemColor: kAccent,
                unselectedItemColor: Colors.grey.shade500,
                selectedFontSize: 13,
                unselectedFontSize: 12,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                showUnselectedLabels: true,
                items: [
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.storefront_outlined),
                    activeIcon: Icon(Icons.storefront),
                    label: 'Acheter',
                  ),
                  BottomNavigationBarItem(
                    icon: _cartIcon(Icons.shopping_basket_outlined, count),
                    activeIcon: _cartIcon(Icons.shopping_basket, count),
                    label: 'Panier',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
