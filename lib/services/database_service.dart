import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const _usersBox = 'spike_users';
  static const _movementsBox = 'spike_movements';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_usersBox);
    await Hive.openBox<String>(_movementsBox);
  }


  static Box<String> get _users => Hive.box<String>(_usersBox);

  static Future<bool> userExists(String email) async {
    return _users.containsKey(email.trim().toLowerCase());
  }

  static Future<void> insertUser({
    required String name,
    required String email,
    required String hashedPassword,
  }) async {
    final key = email.trim().toLowerCase();
    await _users.put(key, jsonEncode({
      'name': name.trim(),
      'email': key,
      'password': hashedPassword,
      'created_at': DateTime.now().toIso8601String(),
    }));
  }

  static Future<Map<String, dynamic>?> getUser(String email) async {
    final raw = _users.get(email.trim().toLowerCase());
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }


  static Box<String> get _movements => Hive.box<String>(_movementsBox);

  static Future<int> insertMovement({
    required String userEmail,
    required String type,
    required String description,
    required double amount,
    required String date,
  }) async {
    final key = userEmail.trim().toLowerCase();
    final raw = _movements.get(key);
    final List<dynamic> list = raw != null ? jsonDecode(raw) as List : [];

    final id = DateTime.now().millisecondsSinceEpoch;
    list.insert(0, {
      'id': id,
      'type': type,
      'description': description,
      'amount': amount,
      'date': date,
    });

    await _movements.put(key, jsonEncode(list));
    return id;
  }

  static Future<List<Map<String, dynamic>>> getMovements(
      String userEmail) async {
    final key = userEmail.trim().toLowerCase();
    final raw = _movements.get(key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> updateMovement({
    required String userEmail,
    required int id,
    required String type,
    required String description,
    required double amount,
    required String date,
  }) async {
    final key = userEmail.trim().toLowerCase();
    final raw = _movements.get(key);
    if (raw == null) return;
    final list = (jsonDecode(raw) as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final idx = list.indexWhere((m) => m['id'] == id);
    if (idx == -1) return;
    list[idx] = {
      'id': id,
      'type': type,
      'description': description,
      'amount': amount,
      'date': date,
    };
    await _movements.put(key, jsonEncode(list));
  }

  static Future<void> deleteMovement({
    required String userEmail,
    required int id,
  }) async {
    final key = userEmail.trim().toLowerCase();
    final raw = _movements.get(key);
    if (raw == null) return;
    final list = (jsonDecode(raw) as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((m) => m['id'] != id)
        .toList();
    await _movements.put(key, jsonEncode(list));
  }
}
