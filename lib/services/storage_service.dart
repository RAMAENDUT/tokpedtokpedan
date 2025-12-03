import 'package:shared_preferences/shared_preferences.dart';

// Service untuk menyimpan data lokal
class StorageService {
  static const String _keyToken = 'user_token';
  static const String _keyEmail = 'user_email';
  static const String _keyNama = 'user_nama';

  // Simpan token
  Future<void> simpanToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  // Ambil token
  Future<String?> ambilToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  // Simpan email
  Future<void> simpanEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email);
  }

  // Ambil email
  Future<String?> ambilEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail);
  }

  // Simpan nama
  Future<void> simpanNama(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNama, nama);
  }

  // Ambil nama
  Future<String?> ambilNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNama);
  }

  // Cek sudah login atau belum
  Future<bool> sudahLogin() async {
    final token = await ambilToken();
    return token != null && token.isNotEmpty;
  }

  // Logout dan hapus semua data
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
