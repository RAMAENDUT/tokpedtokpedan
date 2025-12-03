import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../utils/api_config.dart';
import 'storage_service.dart';

// Service untuk handle autentikasi dengan Laravel API
class AuthService {
  final StorageService _storage = StorageService();
  
  // Register user baru via Laravel API
  Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      // Validasi input
      if (nama.isEmpty || email.isEmpty || password.isEmpty) {
        return {
          'sukses': false,
          'pesan': 'Semua field harus diisi!',
        };
      }

      if (!email.contains('@')) {
        return {
          'sukses': false,
          'pesan': 'Format email tidak valid!',
        };
      }

      if (password.length < 6) {
        return {
          'sukses': false,
          'pesan': 'Password minimal 6 karakter!',
        };
      }

      // Kirim request ke Laravel API
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'name': nama,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Register berhasil
        final token = data['access_token'];
        final userData = data['user'];

        final user = UserModel(
          idUser: userData['id'].toString(),
          nama: userData['name'],
          email: userData['email'],
          password: '',
        );

        // Simpan token dan data user
        await _storage.simpanToken(token);
        await _storage.simpanEmail(user.email);
        await _storage.simpanNama(user.nama);

        return {
          'sukses': true,
          'pesan': 'Selamat datang, ${user.nama}!',
          'user': user,
        };
      } else {
        // Register gagal
        return {
          'sukses': false,
          'pesan': data['message'] ?? 'Registrasi gagal!',
        };
      }
    } catch (e) {
      return {
        'sukses': false,
        'pesan': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }

  // Login user via Laravel API
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validasi input
      if (email.isEmpty || password.isEmpty) {
        return {
          'sukses': false,
          'pesan': 'Email dan password harus diisi!',
        };
      }

      if (!email.contains('@')) {
        return {
          'sukses': false,
          'pesan': 'Format email tidak valid!',
        };
      }

      // Kirim request ke Laravel API
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Login berhasil
        final token = data['access_token'];
        final userData = data['user'];

        final user = UserModel(
          idUser: userData['id'].toString(),
          nama: userData['name'],
          email: userData['email'],
          password: '',
        );

        // Simpan token dan data user
        await _storage.simpanToken(token);
        await _storage.simpanEmail(user.email);
        await _storage.simpanNama(user.nama);

        return {
          'sukses': true,
          'pesan': 'Selamat datang kembali!',
          'user': user,
        };
      } else {
        // Login gagal
        return {
          'sukses': false,
          'pesan': data['message'] ?? 'Email atau password salah!',
        };
      }
    } catch (e) {
      return {
        'sukses': false,
        'pesan': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final token = await _storage.ambilToken();
      
      if (token != null) {
        // Kirim request logout ke server
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: ApiConfig.headers(token: token),
        );
      }
    } catch (e) {
      // Tetap logout local meski gagal ke server
      print('Error logout dari server: $e');
    } finally {
      // Hapus data local
      await _storage.logout();
    }
  }

  // Cek status login
  Future<bool> sudahLogin() async {
    return await _storage.sudahLogin();
  }
}
