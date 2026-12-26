import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'https://frathelicafe.com.br/api';

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/auth/login.php');

    final res = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    final body = _safeJson(res.body);

    if (res.statusCode != 200) {
      final msg = (body['error'] ?? 'Falha no login').toString();
      throw Exception(msg);
    }

    final token = body['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Token não retornado pela API');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);

    final user = body['user'];
    if (user != null) {
      await prefs.setString('auth_user', jsonEncode(user));
    }

    return Map<String, dynamic>.from(body);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Map<String, dynamic> _safeJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return {'raw': raw};
    } catch (_) {
      return {'raw': raw};
    }
  }
}