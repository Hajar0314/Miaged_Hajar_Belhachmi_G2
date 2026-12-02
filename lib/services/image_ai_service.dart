// Sélectionne l'implémentation selon la plateforme :
//  - web  : image_ai_web.dart (TensorFlow.js dans le navigateur)
//  - autre : image_ai_stub.dart (pas d'IA, image simplement encodée)
export 'image_ai_stub.dart' if (dart.library.js_interop) 'image_ai_web.dart';
