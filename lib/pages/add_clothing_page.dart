import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/ai_result.dart';
import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../services/image_ai_service.dart';
import '../widgets/clothing_image.dart';

/// Formulaire d'ajout d'un vêtement (US#6).
/// La catégorie est déterminée automatiquement par le modèle d'IA
/// dès que l'image est choisie, et n'est pas modifiable.
class AddClothingPage extends StatefulWidget {
  const AddClothingPage({super.key});

  @override
  State<AddClothingPage> createState() => _AddClothingPageState();
}

class _AddClothingPageState extends State<AddClothingPage> {
  final _picker = ImagePicker();
  final _ai = ImageAiService();
  final _clothingService = ClothingService();

  final _titreCtrl = TextEditingController();
  final _categorieCtrl = TextEditingController();
  final _tailleCtrl = TextEditingController();
  final _marqueCtrl = TextEditingController();
  final _prixCtrl = TextEditingController();

  String? _imageDataUrl;
  double _confidence = 0;
  String? _aiWarning;
  bool _analyzing = false;
  bool _saving = false;

  @override
  void dispose() {
    _titreCtrl.dispose();
    _categorieCtrl.dispose();
    _tailleCtrl.dispose();
    _marqueCtrl.dispose();
    _prixCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;

      setState(() {
        _analyzing = true;
        _aiWarning = null;
      });

      final Uint8List bytes = await file.readAsBytes();
      final mime = file.mimeType ?? 'image/jpeg';

      AiResult result;
      try {
        result = await _ai.analyze(bytes, mime);
      } catch (e) {
        debugPrint('[IA] Erreur : $e');
        result = const AiResult(
          imageDataUrl: '',
          category: '',
          confidence: 0,
          error: 'Analyse impossible.',
        );
      }

      if (!mounted) return;
      if (result.imageDataUrl.isEmpty) {
        setState(() => _analyzing = false);
        _showMessage('Image illisible, essayez-en une autre.');
        return;
      }

      setState(() {
        _imageDataUrl = result.imageDataUrl;
        _confidence = result.confidence;
        if (result.category.isNotEmpty) {
          _categorieCtrl.text = result.category;
          _aiWarning = null;
        } else {
          // IA indisponible : on met une valeur par défaut pour pouvoir continuer.
          _categorieCtrl.text = 'Autre';
          _aiWarning = result.error ?? 'Catégorie non détectée.';
        }
        _analyzing = false;
      });
    } catch (e) {
      debugPrint('[ADD] Erreur sélection image : $e');
      if (mounted) setState(() => _analyzing = false);
      _showMessage('Impossible de charger l\'image.');
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    final titre = _titreCtrl.text.trim();
    final taille = _tailleCtrl.text.trim();
    final marque = _marqueCtrl.text.trim();
    final prix = double.tryParse(_prixCtrl.text.trim().replaceAll(',', '.'));

    if (_imageDataUrl == null) {
      _showMessage('Veuillez choisir une image.');
      return;
    }
    if (titre.isEmpty || taille.isEmpty || marque.isEmpty || prix == null) {
      _showMessage('Veuillez remplir tous les champs.');
      return;
    }

    setState(() => _saving = true);
    try {
      await _clothingService.addClothing(Clothing(
        id: '',
        titre: titre,
        categorie: _categorieCtrl.text,
        taille: taille,
        marque: marque,
        prix: prix,
        image: _imageDataUrl!,
      ));
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Vêtement ajouté.')));
    } catch (e) {
      debugPrint('[ADD] Erreur enregistrement : $e');
      _showMessage('Impossible d\'enregistrer le vêtement.');
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau vêtement'),
        actions: [
          TextButton(
            onPressed: _saving || _analyzing ? null : _save,
            child: const Text(
              'Valider',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Image ---
                Container(
                  height: 260,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _analyzing
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 12),
                              Text('Analyse de l\'image par l\'IA...'),
                            ],
                          ),
                        )
                      : _imageDataUrl == null
                          ? const Center(
                              child: Icon(Icons.image_outlined,
                                  size: 64, color: Colors.grey),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: ClothingImage(
                                source: _imageDataUrl!,
                                width: double.infinity,
                                height: 260,
                                fit: BoxFit.contain,
                              ),
                            ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _analyzing ? null : _pickImage,
                  icon: const Icon(Icons.upload),
                  label: Text(
                      _imageDataUrl == null ? 'Choisir une image' : 'Changer l\'image'),
                ),
                const SizedBox(height: 16),

                // --- Champs ---
                TextField(
                  controller: _titreCtrl,
                  decoration: const InputDecoration(labelText: 'Titre'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _categorieCtrl,
                  readOnly: true, // non éditable : défini par l'IA
                  enableInteractiveSelection: false,
                  decoration: InputDecoration(
                    labelText: 'Catégorie (détectée par l\'IA)',
                    helperText: _imageDataUrl != null &&
                            _aiWarning == null &&
                            _confidence > 0
                        ? 'Confiance : ${(_confidence * 100).toStringAsFixed(0)} %'
                        : _aiWarning,
                    suffixIcon: const Icon(Icons.auto_awesome, size: 18),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _tailleCtrl,
                  decoration: const InputDecoration(labelText: 'Taille'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _marqueCtrl,
                  decoration: const InputDecoration(labelText: 'Marque'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _prixCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*[.,]?\d{0,2}')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Prix (€)',
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _saving || _analyzing ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Valider'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
