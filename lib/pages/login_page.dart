import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import '../main.dart' show nightModeNotifier;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onLoginSuccess});

  final VoidCallback? onLoginSuccess;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ← Singleton : même instance partout
  final _userService = UserService();

  bool _isLoading = false;
  bool _isLoginMode = true;

  @override
  void initState() {
    super.initState();
    _checkIfLoggedIn();
  }

  Future<void> _checkIfLoggedIn() async {
    final isLoggedIn = await _userService.isLoggedIn();
    if (isLoggedIn && mounted) {
      widget.onLoginSuccess?.call();
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  // ── LOGIN ──────────────────────────────────────────────────────────────
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = await _userService.login(
        id: _idController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (user != null && mounted) {
        widget.onLoginSuccess?.call();
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {
            'id': user.id,
            'firstName': user.firstName,
            'lastName': user.lastName,
          },
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ID ou mot de passe incorrect'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        _passwordController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── REGISTER ───────────────────────────────────────────────────────────
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les mots de passe ne correspondent pas'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = UserModel(
        id: _idController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
      );

      final success = await _userService.register(
        user,
        _passwordController.text.trim(),
      );

      if (success && mounted) {
        // ── Garder l'ID et passer en mode login ──────────────────────
        final savedId = _idController.text.trim();

        setState(() {
          _isLoginMode = true;
          // Garder l'ID pour que l'user n'ait qu'à retaper son mot de passe
          _idController.text = savedId;
          _firstNameController.clear();
          _lastNameController.clear();
          _passwordController.clear();
          _confirmPasswordController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Compte créé ! Entrez votre mot de passe pour vous connecter'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cet ID existe déjà'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── DEMO ───────────────────────────────────────────────────────────────
  Future<void> _demoLogin() async {
    _idController.text = 'D001';
    _passwordController.text = '123456';
    await _handleLogin();
  }

  @override
  void dispose() {
    _idController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── BUILD ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: nightModeNotifier,
      builder: (_, isNight, __) {
        final bgColor =
        isNight ? const Color(0xFF020617) : const Color(0xFFF1F5F9);
        final cardColor = isNight ? const Color(0xFF1E293B) : Colors.white;
        final textColor =
        isNight ? Colors.white : const Color(0xFF1E293B);
        final inputBgColor =
        isNight ? const Color(0xFF334155) : const Color(0xFFF8FAFC);
        final hintColor =
        isNight ? Colors.white54 : Colors.black54;

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── Logo ──────────────────────────────────────────
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.local_shipping_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'TruckTrack',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLoginMode
                          ? 'Connectez-vous à votre compte'
                          : 'Créez votre compte chauffeur',
                      style: TextStyle(fontSize: 14, color: hintColor),
                    ),
                    const SizedBox(height: 40),

                    // ── Formulaire ────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // ID
                            _buildField(
                              controller: _idController,
                              label: 'ID Chauffeur *',
                              hint: 'ex: D001',
                              icon: Icons.badge_rounded,
                              textColor: textColor,
                              inputBgColor: inputBgColor,
                              hintColor: hintColor,
                              isNight: isNight,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Veuillez entrer votre ID';
                                }
                                if (v.trim().length < 2) {
                                  return 'ID trop court';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Prénom (register uniquement)
                            if (!_isLoginMode) ...[
                              _buildField(
                                controller: _firstNameController,
                                label: 'Prénom *',
                                hint: 'ex: Jean',
                                icon: Icons.person,
                                textColor: textColor,
                                inputBgColor: inputBgColor,
                                hintColor: hintColor,
                                isNight: isNight,
                                validator: (v) => !_isLoginMode &&
                                    (v == null || v.trim().isEmpty)
                                    ? 'Veuillez entrer votre prénom'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              _buildField(
                                controller: _lastNameController,
                                label: 'Nom *',
                                hint: 'ex: Dupont',
                                icon: Icons.person_outline,
                                textColor: textColor,
                                inputBgColor: inputBgColor,
                                hintColor: hintColor,
                                isNight: isNight,
                                validator: (v) => !_isLoginMode &&
                                    (v == null || v.trim().isEmpty)
                                    ? 'Veuillez entrer votre nom'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Mot de passe
                            _buildField(
                              controller: _passwordController,
                              label: 'Mot de passe *',
                              hint: '',
                              icon: Icons.lock,
                              obscure: true,
                              textColor: textColor,
                              inputBgColor: inputBgColor,
                              hintColor: hintColor,
                              isNight: isNight,
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Veuillez entrer votre mot de passe';
                                }
                                if (v.length < 6) {
                                  return 'Minimum 6 caractères';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Confirmation (register uniquement)
                            if (!_isLoginMode) ...[
                              _buildField(
                                controller: _confirmPasswordController,
                                label: 'Confirmer le mot de passe *',
                                hint: '',
                                icon: Icons.lock_outline,
                                obscure: true,
                                textColor: textColor,
                                inputBgColor: inputBgColor,
                                hintColor: hintColor,
                                isNight: isNight,
                                validator: (v) =>
                                !_isLoginMode && (v == null || v.isEmpty)
                                    ? 'Veuillez confirmer votre mot de passe'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                            ],

                            const SizedBox(height: 16),

                            // Bouton principal
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : (_isLoginMode
                                    ? _handleLogin
                                    : _handleRegister),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4F46E5),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : Text(
                                  _isLoginMode
                                      ? 'SE CONNECTER'
                                      : 'CRÉER MON COMPTE',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Switch login ↔ register
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isLoginMode
                                      ? 'Pas encore de compte ?'
                                      : 'Déjà un compte ?',
                                  style: TextStyle(
                                      color: hintColor, fontSize: 14),
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    _isLoginMode = !_isLoginMode;
                                    _formKey.currentState?.reset();
                                    _passwordController.clear();
                                    _confirmPasswordController.clear();
                                  }),
                                  child: Text(
                                    _isLoginMode
                                        ? 'Créer un compte'
                                        : 'Se connecter',
                                    style: const TextStyle(
                                      color: Color(0xFF4F46E5),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Mode Démo
                            if (_isLoginMode)
                              TextButton.icon(
                                onPressed: _demoLogin,
                                icon: Icon(Icons.play_circle_outline,
                                    color: hintColor, size: 18),
                                label: Text('Mode Démo',
                                    style: TextStyle(
                                        color: hintColor, fontSize: 12)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Helper champ texte ─────────────────────────────────────────────────
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color textColor,
    required Color inputBgColor,
    required Color hintColor,
    required bool isNight,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: hintColor),
        hintText: hint,
        hintStyle: TextStyle(
            color: isNight ? Colors.white38 : Colors.black38),
        prefixIcon: Icon(icon, color: Colors.indigoAccent),
        filled: true,
        fillColor: inputBgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Colors.indigoAccent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      validator: validator,
    );
  }
}