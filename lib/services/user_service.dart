import 'dart:typed_data';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class UserService {
  // ── Singleton pour éviter les instances multiples ──────────────────────
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  static const String _usersKey = 'registered_users';
  static const String _currentUserKey = 'logged_in_user';

  // Cache en mémoire pour éviter les problèmes de lecture/écriture concurrente
  Map<String, dynamic>? _usersCache;

  // ── Lire tous les utilisateurs (avec cache) ────────────────────────────
  Future<Map<String, dynamic>> _readUsers() async {
    if (_usersCache != null) return Map.from(_usersCache!);

    final prefs = await SharedPreferences.getInstance();
    // Force un reload depuis le disque
    await prefs.reload();
    final usersJson = prefs.getString(_usersKey);

    if (usersJson == null || usersJson.isEmpty) {
      return {};
    }

    try {
      _usersCache = Map<String, dynamic>.from(jsonDecode(usersJson));
      return Map.from(_usersCache!);
    } catch (e) {
      print('❌ Erreur lecture users: $e');
      return {};
    }
  }

  // ── Écrire tous les utilisateurs ───────────────────────────────────────
  Future<bool> _writeUsers(Map<String, dynamic> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(users);
      final success = await prefs.setString(_usersKey, json);

      if (success) {
        // Mettre à jour le cache
        _usersCache = Map.from(users);
        print('💾 Users sauvegardés: ${users.keys.toList()}');
      } else {
        print('❌ Échec écriture SharedPreferences');
      }

      return success;
    } catch (e) {
      print('❌ Erreur écriture users: $e');
      return false;
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  //  REGISTER
  // ══════════════════════════════════════════════════════════════════════
  Future<bool> register(UserModel user, String password) async {
    try {
      // Invalider le cache avant lecture
      _usersCache = null;

      final users = await _readUsers();
      print('📝 Register - ID: "${user.id}" | Users existants: ${users.keys.toList()}');

      // Vérifier si l'ID existe déjà
      if (users.containsKey(user.id)) {
        print('❌ ID déjà existant: "${user.id}"');
        return false;
      }

      // Ajouter le nouvel utilisateur
      users[user.id] = {
        'user': user.toJson(),
        'password': password,
        'profileImage': null,
        'documents': {},
      };

      final success = await _writeUsers(users);

      if (success) {
        print('✅ Compte créé: "${user.id}" | Total: ${users.length}');
        // Vérification immédiate
        await _verifyUserSaved(user.id, password);
      }

      return success;
    } catch (e) {
      print('❌ Erreur register: $e');
      return false;
    }
  }

  // Vérification que l'utilisateur est bien sauvegardé
  Future<void> _verifyUserSaved(String id, String password) async {
    _usersCache = null; // Forcer relecture depuis disque
    final users = await _readUsers();
    if (users.containsKey(id)) {
      print('✅ Vérification OK: "${id}" bien enregistré');
      print('   Password stocké: "${users[id]['password']}"');
    } else {
      print('❌ ERREUR: "${id}" non trouvé après sauvegarde !');
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  //  LOGIN
  // ══════════════════════════════════════════════════════════════════════
  Future<UserModel?> login({required String id, required String password}) async {
    try {
      // Toujours lire depuis le disque lors du login
      _usersCache = null;
      final users = await _readUsers();

      // Nettoyer les espaces
      final cleanId = id.trim();
      final cleanPassword = password.trim();

      print('🔍 Login - ID: "$cleanId" | Password: "$cleanPassword"');
      print('📋 Users disponibles: ${users.keys.toList()}');

      if (users.isEmpty) {
        print('❌ Aucun utilisateur dans la base');
        return null;
      }

      if (!users.containsKey(cleanId)) {
        print('❌ ID "$cleanId" non trouvé');
        // Debug: afficher tous les IDs pour comparaison
        for (final key in users.keys) {
          print('   → "$key" (length: ${key.length})');
        }
        return null;
      }

      final userData = users[cleanId];
      final storedPassword = userData['password']?.toString() ?? '';

      print('🔑 Password saisi: "$cleanPassword" (length: ${cleanPassword.length})');
      print('🔑 Password stocké: "$storedPassword" (length: ${storedPassword.length})');

      if (storedPassword == cleanPassword) {
        final user = UserModel.fromJson(userData['user']);
        await saveUser(user);
        print('✅ Connexion réussie: ${user.fullName}');
        return user;
      } else {
        print('❌ Mot de passe incorrect');
        return null;
      }
    } catch (e) {
      print('❌ Erreur login: $e');
      return null;
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  //  SESSION
  // ══════════════════════════════════════════════════════════════════════
  Future<void> saveUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
      print('💾 Session sauvegardée: ${user.id}');
    } catch (e) {
      print('❌ Erreur saveUser: $e');
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final userJson = prefs.getString(_currentUserKey);

      if (userJson != null && userJson.isNotEmpty) {
        return UserModel.fromJson(jsonDecode(userJson));
      }
      return null;
    } catch (e) {
      print('❌ Erreur getCurrentUser: $e');
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
      // Invalider le cache à la déconnexion
      _usersCache = null;
      print('🚪 Déconnexion OK');
    } catch (e) {
      print('❌ Erreur logout: $e');
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  //  IMAGES & DOCUMENTS
  // ══════════════════════════════════════════════════════════════════════
  Future<bool> saveProfileImage(String userId, Uint8List imageBytes) async {
    try {
      _usersCache = null;
      final users = await _readUsers();
      if (!users.containsKey(userId)) return false;

      users[userId]['profileImage'] = base64Encode(imageBytes);
      return await _writeUsers(users);
    } catch (e) {
      print('❌ Erreur saveProfileImage: $e');
      return false;
    }
  }

  Future<Uint8List?> getProfileImage(String userId) async {
    try {
      final users = await _readUsers();
      final img = users[userId]?['profileImage'];
      if (img != null) return base64Decode(img);
      return null;
    } catch (e) {
      print('❌ Erreur getProfileImage: $e');
      return null;
    }
  }

  Future<bool> saveDocumentImage(
      String userId, String docId, Uint8List imageBytes) async {
    try {
      _usersCache = null;
      final users = await _readUsers();
      if (!users.containsKey(userId)) return false;

      users[userId]['documents'] ??= {};
      users[userId]['documents'][docId] = base64Encode(imageBytes);
      return await _writeUsers(users);
    } catch (e) {
      print('❌ Erreur saveDocumentImage: $e');
      return false;
    }
  }

  Future<Uint8List?> getDocumentImage(String userId, String docId) async {
    try {
      final users = await _readUsers();
      final doc = users[userId]?['documents']?[docId];
      if (doc != null) return base64Decode(doc);
      return null;
    } catch (e) {
      print('❌ Erreur getDocumentImage: $e');
      return null;
    }
  }

  Future<bool> deleteDocumentImage(String userId, String docId) async {
    try {
      _usersCache = null;
      final users = await _readUsers();
      if (users[userId]?['documents']?[docId] == null) return false;

      users[userId]['documents'].remove(docId);
      return await _writeUsers(users);
    } catch (e) {
      print('❌ Erreur deleteDocumentImage: $e');
      return false;
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  //  GETTERS
  // ══════════════════════════════════════════════════════════════════════
  Future<String> getDriverFirstName() async =>
      (await getCurrentUser())?.firstName ?? '';

  Future<String> getDriverLastName() async =>
      (await getCurrentUser())?.lastName ?? '';

  Future<String> getDriverId() async =>
      (await getCurrentUser())?.id ?? '';

  // ══════════════════════════════════════════════════════════════════════
  //  DEBUG
  // ══════════════════════════════════════════════════════════════════════
  Future<void> printAllUsers() async {
    _usersCache = null;
    final users = await _readUsers();
    if (users.isEmpty) {
      print('📋 Aucun utilisateur enregistré');
      return;
    }
    print('📋 ═══ LISTE DES UTILISATEURS (${users.length}) ═══');
    users.forEach((key, value) {
      print('  ID: "$key"');
      print('  Nom: ${value['user']['lastName']}');
      print('  Prénom: ${value['user']['firstName']}');
      print('  Password: "${value['password']}"');
      print('  ───────────────');
    });
  }

  // Effacer toutes les données (pour tests)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usersKey);
    await prefs.remove(_currentUserKey);
    _usersCache = null;
    print('🗑️ Toutes les données effacées');
  }
}