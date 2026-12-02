import 'dart:convert';
import 'dart:typed_data';

import '../models/ai_result.dart';

/// Version sans IA (plateformes non web).
class ImageAiService {
  Future<AiResult> analyze(Uint8List bytes, String mimeType) async {
    return AiResult(
      imageDataUrl: 'data:$mimeType;base64,${base64Encode(bytes)}',
      category: '',
      confidence: 0,
      error: 'L\'analyse par IA n\'est disponible que sur le web.',
    );
  }
}
