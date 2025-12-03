import 'package:shared_preferences/shared_preferences.dart';
 
/// ================== HELPER TOKEN ==================
/// Public constants to be reused across the app
const String tokenKey = 'access_token';
const String tokenTypeKey = 'token_type';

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
