import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Affiche l'image d'un vêtement quelle que soit sa source :
///  - "assets/images/jean.jpg" ou "jean.jpg"  -> image du projet (asset)
///  - "https://..."                            -> image réseau
///  - texte base64                             -> image ajoutée depuis l'app
///
/// Une image base64 n'est décodée qu'une seule fois (et non à chaque
/// reconstruction du widget), ce qui garde les listes fluides.
class ClothingImage extends StatefulWidget {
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

  @override
  State<ClothingImage> createState() => _ClothingImageState();
}

class _ClothingImageState extends State<ClothingImage> {
  static final RegExp _fileName = RegExp(
    r'\.(png|jpe?g|webp|gif)$',
    caseSensitive: false,
  );

  /// Image décodée (uniquement pour une source base64).
  MemoryImage? _memoryImage;

  @override
  void initState() {
    super.initState();
    _memoryImage = _decode(widget.source);
  }

  @override
  void didUpdateWidget(ClothingImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _memoryImage = _decode(widget.source);
    }
  }

  static bool _isAsset(String s) => s.startsWith('assets/');
  static bool _isNetwork(String s) => s.startsWith('http');
  static bool _isFileName(String s) => _fileName.hasMatch(s);

  /// Décode une source base64 (éventuellement préfixée "data:image/...;base64,").
  /// Retourne null si la source n'est pas du base64 valide.
  static MemoryImage? _decode(String source) {
    final s = source.trim();
    if (s.isEmpty || _isNetwork(s) || _isAsset(s) || _isFileName(s)) {
      return null;
    }
    try {
      final data = s.contains(',') ? s.split(',').last : s;
      return MemoryImage(base64Decode(data));
    } catch (_) {
      return null;
    }
  }

  Widget _placeholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom, color: Colors.grey),
    );
  }

  Widget _error(BuildContext context, Object error, StackTrace? stackTrace) {
    return _placeholder();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.source.trim();
    if (s.isEmpty) return _placeholder();

    if (_isNetwork(s)) {
      return Image.network(
        s,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: _error,
      );
    }
    if (_isAsset(s) || _isFileName(s)) {
      return Image.asset(
        _isAsset(s) ? s : 'assets/images/$s',
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: _error,
      );
    }

    final memory = _memoryImage;
    if (memory == null) return _placeholder();
    return Image(
      image: memory,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: _error,
    );
  }
}
