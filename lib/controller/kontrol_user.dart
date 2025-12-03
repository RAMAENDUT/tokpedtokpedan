import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tokpedtokpedan/helpers/fungsi.dart'; // var url
import '../models/user_model.dart';
import '../helpers/auth.dart';

class UserController {
  static const String _baseurl = 'https://blowsiest-zaiden-unsmoothly.ngrok-free.dev';
  // static const String _tokenKey = 'access_token';
  // static const String _tokenTypeKey = 'token_type';

  /// ================== LOGIN ==================
  /// endpoint: POST /api/vq/login
  /// body: email, password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$url/api/vq/login');

    final response = await http.post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);

      // Ambil token (coba beberapa kemungkinan key)
      final String? token =
          data['access_token'] ?? data['token'] ?? data['data']?['token'];
      final String tokenType = (data['token_type'] ?? 'Bearer').toString();

      // simpan token ke SharedPreferences
      if (token != null && token.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, token);
        await prefs.setString(tokenTypeKey, tokenType);
      }

      // Parse user (fallback: data['data'] bila user ada di dalamnya)
      final userJson = (data['user'] ??
              data['data']?['user'] ??
              data['data']) as Map<String, dynamic>?;
      if (userJson == null) {
        throw Exception('User tidak ditemukan di response');
      }

      return UserModel.fromJson(userJson);
    } else {
      try {
        final data = jsonDecode(response.body);
        final message = data['message'] ?? 'Login gagal';
        throw Exception(message);
      } catch (_) {
        throw Exception('Login gagal: ${response.statusCode}');
      }
    }
  }

  /// ================== REGISTER ==================
  /// endpoint: POST /api/vq/register
  /// body: name, email, password, password_confirmation
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$url/api/vq/register');

    final response = await http.post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);

      // Simpan token bila tersedia
      final String? token =
          data['access_token'] ?? data['token'] ?? data['data']?['token'];
      final String tokenType = (data['token_type'] ?? 'Bearer').toString();
      if (token != null && token.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, token);
        await prefs.setString(tokenTypeKey, tokenType);
      }

      final userJson = (data['user'] ??
              data['data']?['user'] ??
              data['data']) as Map<String, dynamic>?;
      if (userJson == null) {
        throw Exception('User tidak ditemukan di response');
      }

      return UserModel.fromJson(userJson);
    } else {
      try {
        final data = jsonDecode(response.body);
        final message = data['message'] ?? 'Register gagal';
        throw Exception(message);
      } catch (_) {
        throw Exception('Register gagal: ${response.statusCode}');
      }
    }
  }

  /// ================== HELPER TOKEN ==================

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);
    final tokenType = prefs.getString(tokenTypeKey) ?? 'Bearer';

    if (token == null || token.isEmpty) {
      return {
        'Accept': 'application/json',
      };
    }

    return {
      'Accept': 'application/json',
      'Authorization': '$tokenType $token',
    };
  }

  Future<void> logoutLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(tokenTypeKey);
  }
}