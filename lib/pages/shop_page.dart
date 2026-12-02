import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../widgets/clothing_image.dart';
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
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: clothes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = clothes[index];
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('Taille : ${item.taille}'),
                trailing: Text(
                  item.prixFormate,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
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
