import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/ai_result.dart';
import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../services/image_ai_service.dart';
import '../theme.dart';
import '../widgets/clothing_image.dart';

/// Turquoise foncé : texte et boutons bien contrastés sur fond blanc.
const Color _kDark = Color(0xFF00838F);

/// Fond turquoise très clair (zones de l'image et de la catégorie).
const Color _kTint = Color(0xFFE0F7FA);

/// Formulaire d'ajout d'un vêtement (US#6).
/// La catégorie est déterminée automatiquement par le modèle d'IA
/// dès que l'image est choisie, et n'est pas modifiable.
class AddClothingPage extends StatefulWidget {
  const AddClothingPage({super.key});

  @override
  State<AddClothingPage> createState() => _AddClothingPageState();
}

class _AddClothingPageState extends State<AddClothingPage> {
  static const double _maxWidth = 560;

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

  // ---------------------------------------------------------------
  // Éléments de design
  // ---------------------------------------------------------------

  /// Carte blanche arrondie qui regroupe une section du formulaire.
  Widget _section({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: kPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263238),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  /// Style commun des champs : fond doux, bordure arrondie, focus turquoise.
  InputDecoration _decoration(
    String label, {
    String? helper,
    String? suffixText,
    Widget? suffixIcon,
    Color fill = const Color(0xFFF7FAFB),
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      helperText: helper,
      suffixText: suffixText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fill,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(color: Colors.grey.shade700),
      floatingLabelStyle:
          const TextStyle(color: _kDark, fontWeight: FontWeight.w600),
      border: border(Colors.grey.shade300),
      enabledBorder: border(Colors.grey.shade300),
      focusedBorder: border(kPrimary, 2),
    );
  }

  Widget _imageArea() {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: _kTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPrimary.withAlpha(110), width: 1.5),
      ),
      child: _analyzing
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: kPrimary),
                  SizedBox(height: 14),
                  Text(
                    'Analyse de l\'image par l\'IA...',
                    style: TextStyle(color: _kDark, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )
          : _imageDataUrl == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.image_outlined,
                          size: 60, color: _kDark),
                      const SizedBox(height: 10),
                      Text(
                        'Aucune image sélectionnée',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    color: Colors.white,
                    child: ClothingImage(
                      source: _imageDataUrl!,
                      width: double.infinity,
                      height: 260,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _saving || _analyzing;

    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau vêtement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Section 1 : image ---
                _section(
                  title: 'Photo du vêtement',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _imageArea(),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _analyzing ? null : _pickImage,
                        icon: const Icon(Icons.upload),
                        label: Text(_imageDataUrl == null
                            ? 'Choisir une image'
                            : 'Changer l\'image'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // --- Section 2 : informations ---
                _section(
                  title: 'Informations',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _titreCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _decoration('Titre'),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _categorieCtrl,
                        readOnly: true, // non éditable : défini par l'IA
                        enableInteractiveSelection: false,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _kDark,
                        ),
                        decoration: _decoration(
                          'Catégorie (détectée par l\'IA)',
                          fill: _kTint,
                          helper: _imageDataUrl != null &&
                                  _aiWarning == null &&
                                  _confidence > 0
                              ? 'Confiance : ${(_confidence * 100).toStringAsFixed(0)} %'
                              : _aiWarning,
                          suffixIcon:
                              const Icon(Icons.auto_awesome, size: 18),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _tailleCtrl,
                              decoration: _decoration('Taille'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _marqueCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: _decoration('Marque'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _prixCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*[.,]?\d{0,2}')),
                        ],
                        decoration: _decoration('Prix', suffixText: '€'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // --- « Valider » en bas : large, foncé, toujours visible ---
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: busy ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kDark,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      minimumSize: const Size.fromHeight(54),
                      elevation: 3,
                      textStyle: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Valider'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}