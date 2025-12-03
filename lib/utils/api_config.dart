class ApiConfig {
  // Base URL Laravel API
  // Ganti dengan IP komputer Anda jika test di real device
  // Untuk emulator Android: 10.0.2.2
  // Untuk emulator iOS: localhost
  // Untuk real device: IP address komputer (misal: 192.168.1.100)
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';
  
  // Endpoints
  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String user = '$baseUrl/user';
  static const String products = '$baseUrl/products';
  
  // Headers
  static Map<String, String> headers({String? token}) {
    final Map<String, String> defaultHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (token != null) {
      defaultHeaders['Authorization'] = 'Bearer $token';
    }
    
    return defaultHeaders;
  }
}
