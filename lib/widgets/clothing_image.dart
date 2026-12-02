import 'dart:convert';

import 'package:flutter/material.dart';

/// Affiche l'image d'un vêtement quelle que soit sa source :
///  - "assets/images/jean.jpg" ou "jean.jpg"  -> image du projet (asset)
///  - "https://..."                            -> image réseau
///  - texte base64                             -> image ajoutée depuis l'app
class ClothingImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ClothingImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  static final RegExp _fileName =
      RegExp(r'\.(png|jpe?g|webp|gif)$', caseSensitive: false);

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = source.trim();
    if (s.isEmpty) return _placeholder();

    Widget error(BuildContext c, Object e, StackTrace? st) => _placeholder();

    if (s.startsWith('http')) {
      return Image.network(s,
          width: width, height: height, fit: fit, errorBuilder: error);
    }
    if (s.startsWith('assets/')) {
      return Image.asset(s,
          width: width, height: height, fit: fit, errorBuilder: error);
    }
    if (_fileName.hasMatch(s)) {
      return Image.asset('assets/images/$s',
          width: width, height: height, fit: fit, errorBuilder: error);
    }

    // Sinon : image encodée en base64 (éventuellement préfixée "data:image/...;base64,")
    try {
      final data = s.contains(',') ? s.split(',').last : s;
      final bytes = base64Decode(data);
      return Image.memory(bytes,
          width: width,
          height: height,
          fit: fit,
          gaplessPlayback: true,
          errorBuilder: error);
    } catch (_) {
      return _placeholder();
    }
  }
}
