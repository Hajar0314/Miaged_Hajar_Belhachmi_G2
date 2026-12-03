import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_user.dart';
import '../services/user_service.dart';
import 'add_clothing_page.dart';
import 'login_page.dart';

/// Onglet "Profil" (US#5) : consultation, modification, déconnexion.
class ProfilePage extends StatefulWidget {
  final AppUser user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _userService = UserService();

  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _birthdayCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _postalCodeCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    _birthdayCtrl.dispose();
    _addressCtrl.dispose();
    _postalCodeCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _fill(AppUser u) {
    _loginCtrl.text = u.login;
    _passwordCtrl.text = u.password;
    _birthdayCtrl.text = u.birthday;
    _addressCtrl.text = u.address;
    _postalCodeCtrl.text = u.postalCode;
    _cityCtrl.text = u.city;
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      final fromDb = await _userService.getUser(widget.user.login);
      _fill(fromDb ?? widget.user);
    } catch (e) {
      debugPrint('[PROFIL] Erreur de chargement : $e');
      _fill(widget.user);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  DateTime _parseBirthday(String text) {
    try {
      final p = text.split('/');
      if (p.length == 3) {
        return DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));
      }
    } catch (_) {}
    return DateTime(2000, 1, 1);
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _parseBirthday(_birthdayCtrl.text),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    final d = picked.day.toString().padLeft(2, '0');
    final m = picked.month.toString().padLeft(2, '0');
    setState(() {
      _birthdayCtrl.text = '$d/$m/${picked.year}';
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_passwordCtrl.text.isEmpty) {
      _showMessage('Le mot de passe ne peut pas être vide.');
      return;
    }
    setState(() => _saving = true);
    try {
      await _userService.updateUser(AppUser(
        login: widget.user.login,
        password: _passwordCtrl.text,
        birthday: _birthdayCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        postalCode: _postalCodeCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
      ));
      _showMessage('Profil enregistré.');
    } catch (e) {
      debugPrint('[PROFIL] Erreur d\'enregistrement : $e');
      _showMessage('Impossible d\'enregistrer le profil.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _logout() {
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _buildFieldCard({
    required TextEditingController controller,
    required String label,
    required IconData prefixIcon,
    Color? iconColor,
    Color? fillColor,
    bool readOnly = false,
    bool obscureText = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final cardColor = fillColor ?? Colors.white;
    return Material(
      color: cardColor,
      elevation: 1.5,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: TextField(
          controller: controller,
          readOnly: readOnly,
          obscureText: obscureText,
          onTap: onTap,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: readOnly && fillColor != null
                ? Colors.black54
                : Colors.black87,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            labelText: label,
            labelStyle: TextStyle(
              fontSize: 12,
              color: iconColor ?? Colors.grey.shade600,
            ),
            prefixIcon: Icon(
              prefixIcon,
              size: 20,
              color: iconColor ?? Colors.teal.shade700,
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 36),
            suffixIcon: suffixIcon,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayLogin =
        _loginCtrl.text.isNotEmpty ? _loginCtrl.text : widget.user.login;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A8B5),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Mon profil',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _saving || _loading ? null : _save,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF00838F),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Valider',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      // Bandeau du nom d'utilisateur (sans avatar ni badge vérifié)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECEEF1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 24,
                              color: Colors.black87,
                            ),
                            Expanded(
                              child: Text(
                                displayLogin,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Login (non modifiable)
                      _buildFieldCard(
                        controller: _loginCtrl,
                        label: 'Login',
                        prefixIcon: Icons.lock_outline,
                        iconColor: Colors.grey.shade600,
                        fillColor: const Color(0xFFE0E2E6),
                        readOnly: true,
                      ),
                      const SizedBox(height: 10),

                      // Mot de passe
                      _buildFieldCard(
                        controller: _passwordCtrl,
                        label: 'Mot de passe',
                        prefixIcon: Icons.vpn_key_outlined,
                        iconColor: Colors.black87,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: Colors.teal.shade700,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Anniversaire
                      _buildFieldCard(
                        controller: _birthdayCtrl,
                        label: 'Anniversaire',
                        prefixIcon: Icons.cake_outlined,
                        iconColor: Colors.deepOrange.shade300,
                        readOnly: true,
                        onTap: _pickBirthday,
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: Colors.deepOrange.shade300,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Adresse
                      _buildFieldCard(
                        controller: _addressCtrl,
                        label: 'Adresse',
                        prefixIcon: Icons.location_on,
                        iconColor: Colors.teal.shade700,
                      ),
                      const SizedBox(height: 10),

                      // Code Postal
                      _buildFieldCard(
                        controller: _postalCodeCtrl,
                        label: 'Code Postal',
                        prefixIcon: Icons.markunread_mailbox_outlined,
                        iconColor: Colors.teal.shade700,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Ville
                      _buildFieldCard(
                        controller: _cityCtrl,
                        label: 'Ville',
                        prefixIcon: Icons.location_city_outlined,
                        iconColor: Colors.teal.shade700,
                      ),
                      const SizedBox(height: 24),

                      // Bouton Ajouter un vêtement
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AddClothingPage(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black87,
                            backgroundColor: Colors.white,
                            side: BorderSide(color: Colors.teal.shade700),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 20),
                          label: const Text(
                            'Ajouter un vêtement',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Bouton Se déconnecter
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _logout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text(
                            'Se déconnecter',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}