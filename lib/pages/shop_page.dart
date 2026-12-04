import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../theme.dart';
import '../widgets/clothing_card.dart';
import 'clothing_detail_page.dart';

/// Onglet "Acheter" : liste déroulante de tous les vêtements (US#2).
class ShopPage extends StatefulWidget {
  final AppUser user;
  const ShopPage({super.key, required this.user});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  /// Largeur maximale du contenu : sur grand écran (Chrome), les cartes
  /// restent lisibles au lieu de s'étirer sur toute la largeur.
  static const double _maxContentWidth = 720;

  late final Stream<List<Clothing>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = ClothingService().watchClothes();
  }

  Widget _message(IconData icon, String text) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(text, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acheter')),
      body: StreamBuilder<List<Clothing>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('[SHOP] Erreur : ${snapshot.error}');
            return _message(
              Icons.error_outline,
              'Impossible de charger les vêtements.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: kPrimary),
            );
          }
          final clothes = snapshot.data!;
          if (clothes.isEmpty) {
            return _message(Icons.checkroom, 'Aucun vêtement disponible.');
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              // Marges latérales qui centrent le contenu sur grand écran,
              // tout en gardant toute la largeur pour le défilement.
              final side = math.max(
                0.0,
                (constraints.maxWidth - _maxContentWidth) / 2,
              );

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(side, 10, side, 16),
                itemCount: clothes.length,
                itemBuilder: (context, index) {
                  final item = clothes[index];
                  return ClothingCard(
                    clothing: item,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ClothingDetailPage(
                            clothing: item,
                            user: widget.user,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
