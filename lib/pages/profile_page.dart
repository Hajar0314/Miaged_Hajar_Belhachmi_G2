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
    _birthdayCtrl.text = '$d/$m/${picked.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        actions: [
          TextButton(
            onPressed: _saving || _loading ? null : _save,
            child: const Text(
              'Valider',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      TextField(
                        controller: _loginCtrl,
                        readOnly: true, // login non modifiable
                        decoration: const InputDecoration(labelText: 'Login'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordCtrl,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _birthdayCtrl,
                        readOnly: true,
                        onTap: _pickBirthday,
                        decoration: const InputDecoration(
                          labelText: 'Anniversaire',
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _addressCtrl,
                        decoration: const InputDecoration(labelText: 'Adresse'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _postalCodeCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration:
                            const InputDecoration(labelText: 'Code Postal'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(labelText: 'Ville'),
                      ),
                      const SizedBox(height: 28),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AddClothingPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter un vêtement'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Se déconnecter'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
