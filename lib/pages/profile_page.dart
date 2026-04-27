import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import '../utils/app_translations.dart';
import '../main.dart' show nightModeNotifier;

// ══════════════════════════════════════════════════════════════════════════════
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _view = 'profile';
  static const Color cardDark = Color(0xFF1E293B);

  // Données utilisateur (depuis login)
  UserModel? _currentUser;

  // Données locales
  String _driverName = '';
  String _driverEmail = '';
  Uint8List? _profileImage;
  String _selectedLanguage = 'Français';

  // Documents avec images locales
  final List<_DocItem> _docs = [
    _DocItem(
      id: 'permis',
      translationKey: 'doc.permis',
      icon: Icons.badge_rounded,
      color: const Color(0xFF4F46E5),
    ),
    _DocItem(
      id: 'cin',
      translationKey: 'doc.cin',
      icon: Icons.credit_card_rounded,
      color: const Color(0xFF0EA5E9),
    ),
    _DocItem(
      id: 'carte_grise',
      translationKey: 'doc.carte_grise',
      icon: Icons.directions_car_rounded,
      color: const Color(0xFF10B981),
    ),
  ];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadDocuments();
  }

  Future<void> _loadUserData() async {
    final user = await UserService().getCurrentUser();
    setState(() {
      _currentUser = user;
      if (user != null) {
        _driverName = user.fullName;
        _driverEmail = 'ID: ${user.id}';
      } else {
        _driverName = 'Non connecté';
        _driverEmail = '';
      }
    });

    // Charger l'image de profil
    await _loadProfileImage();
  }

  // Charger l'image de profil sauvegardée
  Future<void> _loadProfileImage() async {
    if (_currentUser != null) {
      final imageBytes = await UserService().getProfileImage(_currentUser!.id);
      if (imageBytes != null && mounted) {
        setState(() {
          _profileImage = imageBytes;
        });
      }
    }
  }

  // Charger les documents sauvegardés
  Future<void> _loadDocuments() async {
    if (_currentUser != null) {
      for (var doc in _docs) {
        final imageBytes = await UserService().getDocumentImage(_currentUser!.id, doc.id);
        if (imageBytes != null && mounted) {
          setState(() {
            doc.imageBytes = imageBytes;
            doc.hasImage = true;
          });
        }
      }
    }
  }

  Future<void> _pickImageForDoc(_DocItem doc) async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null && _currentUser != null) {
      final bytes = await picked.readAsBytes();

      // Sauvegarder dans SharedPreferences
      final success = await UserService().saveDocumentImage(
          _currentUser!.id,
          doc.id,
          bytes
      );

      if (success && mounted) {
        setState(() {
          doc.imageBytes = bytes;
          doc.hasImage = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppTranslations.t(doc.translationKey, appLanguageNotifier.value)} ajouté'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _removeImage(_DocItem doc) async {
    if (_currentUser != null) {
      final success = await UserService().deleteDocumentImage(_currentUser!.id, doc.id);

      if (success && mounted) {
        setState(() {
          doc.imageBytes = null;
          doc.hasImage = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppTranslations.t(doc.translationKey, appLanguageNotifier.value)} supprimé'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _previewImage(Uint8List imageBytes, String title) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.memory(imageBytes, fit: BoxFit.contain),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickProfileImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null && _currentUser != null) {
      final bytes = await picked.readAsBytes();

      final success = await UserService().saveProfileImage(_currentUser!.id, bytes);

      if (success && mounted) {
        setState(() {
          _profileImage = bytes;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil mise à jour'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnecter', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await UserService().logout();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguageNotifier,
      builder: (_, lang, __) {
        return ValueListenableBuilder<bool>(
          valueListenable: nightModeNotifier,
          builder: (_, isNight, __) {
            return Directionality(
              textDirection: AppTranslations.textDirection(lang),
              child: Scaffold(
                backgroundColor: isNight ? const Color(0xFF020617) : const Color(0xFFF1F5F9),
                body: _view == 'documents'
                    ? _buildDocumentsView(lang, isNight)
                    : _buildProfileView(lang, isNight),
              ),
            );
          },
        );
      },
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  VIEW 1 — PROFILE
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildProfileView(AppLanguage lang, bool isNight) {
    final hc = isNight ? Colors.white : const Color(0xFF0F172A);
    final sc = isNight ? Colors.white54 : const Color(0xFF475569);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Avatar
          GestureDetector(
            onTap: _pickProfileImage,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.indigoAccent.withOpacity(0.1),
                border: Border.all(color: Colors.indigoAccent, width: 3),
              ),
              child: _profileImage != null
                  ? ClipOval(
                child: Image.memory(
                  _profileImage!,
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              )
                  : const Icon(
                Icons.person,
                size: 60,
                color: Colors.indigoAccent,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _driverName,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: hc),
          ),
          const SizedBox(height: 4),
          Text(
            _driverEmail,
            style: TextStyle(fontSize: 12, color: sc),
          ),
          if (_currentUser != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.indigoAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'ID: ${_currentUser!.id}',
                style: const TextStyle(fontSize: 11, color: Colors.indigoAccent),
              ),
            ),
          const SizedBox(height: 40),
          // Stats
          _statRow('Kilomètres ce mois', '12,450 km', Icons.map, isNight),
          _statRow('Temps de conduite', '184h', Icons.timer, isNight),
          _statRow('Score éco-conduite', '94/100', Icons.eco, isNight),
          const SizedBox(height: 30),
          // Menu
          _menuBtn(Icons.description, 'Mes documents', () => setState(() => _view = 'documents'), isNight),
          _menuBtn(Icons.language, 'Langue', _showLanguagePicker, isNight),
          _menuBtn(Icons.logout, 'Se déconnecter', _logout, isNight),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  VIEW 2 — DOCUMENTS
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildDocumentsView(AppLanguage lang, bool isNight) {
    final uploaded = _docs.where((d) => d.hasImage).length;
    final hc = isNight ? Colors.white : const Color(0xFF0F172A);

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _view = 'profile'),
                icon: Icon(Icons.arrow_back, color: hc),
              ),
              const SizedBox(width: 8),
              Text(
                'Mes documents',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: hc),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.indigoAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$uploaded/${_docs.length}',
                  style: const TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Progress card
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Progression', style: TextStyle(color: Colors.white70)),
                  Text('$uploaded/${_docs.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: uploaded / _docs.length,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Documents list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _docs.length,
            itemBuilder: (_, index) {
              final doc = _docs[index];
              return _docCard(doc, lang, isNight);
            },
          ),
        ),
      ],
    );
  }

  Widget _docCard(_DocItem doc, AppLanguage lang, bool isNight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNight ? cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: doc.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(doc.icon, color: doc.color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppTranslations.t(doc.translationKey, lang),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isNight ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  doc.hasImage ? 'Document ajouté' : 'Non ajouté',
                  style: TextStyle(fontSize: 11, color: doc.hasImage ? Colors.green : Colors.grey),
                ),
              ],
            ),
          ),
          if (doc.hasImage) ...[
            IconButton(
              icon: const Icon(Icons.visibility, color: Colors.blue),
              onPressed: () => _previewImage(doc.imageBytes!, AppTranslations.t(doc.translationKey, lang)),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeImage(doc),
            ),
          ] else
            ElevatedButton.icon(
              onPressed: () => _pickImageForDoc(doc),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Ajouter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: doc.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  SHARED WIDGETS
  // ══════════════════════════════════════════════════════════════════════════
  Widget _statRow(String label, String value, IconData icon, bool isNight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNight ? cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.indigoAccent, size: 20),
              const SizedBox(width: 12),
              Text(label, style: TextStyle(color: isNight ? Colors.white70 : Colors.black54)),
            ],
          ),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isNight ? Colors.white : Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _menuBtn(IconData icon, String label, VoidCallback onTap, bool isNight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isNight ? cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigoAccent),
        title: Text(label, style: TextStyle(color: isNight ? Colors.white : Colors.black87)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choisir la langue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Text('🇫🇷', style: TextStyle(fontSize: 24)),
              title: const Text('Français'),
              onTap: () {
                appLanguageNotifier.value = AppLanguage.french;
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Text('🇸🇦', style: TextStyle(fontSize: 24)),
              title: const Text('العربية'),
              onTap: () {
                appLanguageNotifier.value = AppLanguage.arabic;
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
              title: const Text('English'),
              onTap: () {
                appLanguageNotifier.value = AppLanguage.english;
                Navigator.pop(context);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Document model ───────────────────────────────────────────────────────────
class _DocItem {
  final String id;
  final String translationKey;
  final IconData icon;
  final Color color;
  Uint8List? imageBytes;
  bool hasImage;

  _DocItem({
    required this.id,
    required this.translationKey,
    required this.icon,
    required this.color,
    this.imageBytes,
    this.hasImage = false,
  });
}