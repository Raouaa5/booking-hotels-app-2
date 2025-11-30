import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user.dart';

class AuthController extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _authError;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get authError => _authError;

  final String baseUrl = 'http://192.168.1.13:3000/api';

  // 🔐 LOGIN
  Future<bool> login(String username, String password) async {
    _authError = null;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);

        // ✅ Mappe correctement l'avatar depuis le backend
        _currentUser = User(
          id: userData['id'].toString(),
          username: userData['username'] ?? '',
          email: userData['email'] ?? '',
          role: (userData['role'] as String?)?.toLowerCase() ?? 'user',
          avatarUrl: userData['avatarUrl'], // ← clé renvoyée par le backend
        );

        notifyListeners();
        return true;
      } else {
        final message = jsonDecode(response.body)['message'] ?? 'Identifiants invalides';
        _authError = message;
        return false;
      }
    } catch (e) {
      _authError = 'Erreur réseau';
      debugPrint('Network error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔄 FETCH PROFILE (optionnel, utile si tu veux reload user après modification)
  Future<void> fetchProfile() async {
    if (_currentUser == null) return;

    try {
      final response = await http.get(Uri.parse('$baseUrl/profile/${_currentUser!.id}'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentUser = User(
          id: data['id'].toString(),
          username: data['username'] ?? '',
          email: data['email'] ?? '',
          role: (data['role'] as String?)?.toLowerCase() ?? 'user',
          avatarUrl: data['avatarUrl'], // récupère l'avatar mis à jour
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Fetch profile error: $e');
    }
  }

  // 🔄 FORGOT PASSWORD
  Future<bool> forgotPassword(String email) async {
    _authError = null;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) return true;

      final message = jsonDecode(response.body)['message'] ?? 'Échec de la réinitialisation';
      _authError = message;
      return false;
    } catch (e) {
      _authError = 'Erreur réseau';
      debugPrint('Forgot password error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔄 RESET PASSWORD
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _authError = null;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'code': code,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) return true;

      final message = jsonDecode(response.body)['message'] ?? 'Échec';
      _authError = message;
      return false;
    } catch (e) {
      _authError = 'Erreur réseau';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔓 LOGOUT
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void clearError() {
    _authError = null;
    notifyListeners();
  }
}
