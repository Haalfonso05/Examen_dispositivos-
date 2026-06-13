import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

class AuthService {
  static const _sessionKey = 'spikeapp_session';

  static String _hash(String value) {
    final bytes = utf8.encode(value);
    return sha256.convert(bytes).toString();
  }


  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final exists = await DatabaseService.userExists(email);
    if (exists) {
      return {'success': false, 'message': 'El correo ya esta registrado.'};
    }

    await DatabaseService.insertUser(
      name: name,
      email: email,
      hashedPassword: _hash(password),
    );
    return {'success': true, 'message': 'Cuenta creada exitosamente.'};
  }


  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final user = await DatabaseService.getUser(email);
    if (user == null) {
      return {'success': false, 'message': 'Correo no registrado.'};
    }

    if (user['password'] != _hash(password)) {
      return {'success': false, 'message': 'Contrasena incorrecta.'};
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode({
      'name': user['name'],
      'email': user['email'],
    }));

    return {
      'success': true,
      'user': {'name': user['name'], 'email': user['email']},
    };
  }


  static Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
