import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Для Windows используй localhost, для Android эмулятора 10.0.2.2
  static const String baseUrl = 'http://localhost:8080';
  
  static String? _token;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> register(String email, String password, String fullName) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'full_name': fullName}),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getPlants() async {
    final response = await http.get(
      Uri.parse('$baseUrl/plants'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addToCollection(int plantId, String nickname, String location) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/user-plants'),
      headers: headers,
      body: jsonEncode({
        'plant_id': plantId,
        'nickname': nickname,
        'location': location,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getMyPlants() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/user-plants'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> waterPlant(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/user-plants/$id/water'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

    // Care logs (дневник ухода)
  static Future<List<dynamic>> getCareLogs(int userPlantId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/user-plants/$userPlantId/logs'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // User profile
  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/profile'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // Statistics
  static Future<Map<String, dynamic>> getStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/stats'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }
}