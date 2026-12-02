import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import '../models/ai_result.dart';

/// Fonction JavaScript définie dans web/ai.js.
/// Elle réduit l'image, la compresse et prédit la catégorie avec TensorFlow.js.
@JS('miagedPrepare')
external JSPromise<JSString> _miagedPrepare(JSString dataUrl);

/// Analyse d'une image par le modèle entraîné (exécuté dans le navigateur).
class ImageAiService {
  Future<AiResult> analyze(Uint8List bytes, String mimeType) async {
    final dataUrl = 'data:$mimeType;base64,${base64Encode(bytes)}';
    final raw = await _miagedPrepare(dataUrl.toJS).toDart;
    final map = jsonDecode(raw.toDart) as Map<String, dynamic>;
    return AiResult(
      imageDataUrl: (map['image'] ?? dataUrl).toString(),
      category: (map['category'] ?? '').toString(),
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0,
      error: map['error']?.toString(),
    );
  }
}
