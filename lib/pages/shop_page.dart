import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/clothing_service.dart';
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
  late final Stream<List<Clothing>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = ClothingService().watchClothes();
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
            return const Center(
              child: Text('Impossible de charger les vêtements.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final clothes = snapshot.data!;
          if (clothes.isEmpty) {
            return const Center(child: Text('Aucun vêtement disponible.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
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
      ),
    );
  }
}
