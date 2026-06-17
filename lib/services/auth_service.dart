import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static String? _token;
  static Map<String, dynamic>? _user;

  static String? get token => _token;
  static Map<String, dynamic>? get user => _user;
  static bool get isLoggedIn => _token != null;
  static bool get isAdmin => _user?['role'] == 'admin';

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      _token = data['token'];
      _user = data['user'];
      await fetchProfile();
      return {'success': true, 'user': _user!};
    } else {
      return {'success': false, 'message': data['message']};
    }
  }

  static Future<void> fetchProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );
      if (response.statusCode == 200) {
        _user = json.decode(response.body);
      }
    } catch (e) {
      // ignore
    }
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password, String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      }),
    );
    final data = json.decode(response.body);
    if (response.statusCode == 201) {
      _token = data['token'];
      _user = data['user'];
      await fetchProfile();
      return {'success': true, 'user': _user!};
    } else {
      return {'success': false, 'message': data['message']};
    }
  }

  static Future<Map<String, dynamic>> updateProfile(
      String name, String email, String phone, {String? photo}) async {
    final Map<String, dynamic> body = {
      'name': name,
      'email': email,
      'phone': phone,
    };
    if (photo != null) body['photo'] = photo;

    final response = await http.put(
      Uri.parse('$baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
      body: json.encode(body),
    );
    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      _user = data;
      return {'success': true, 'user': data};
    } else {
      return {'success': false, 'message': data['message']};
    }
  }

  static void logout() {
    _token = null;
    _user = null;
  }
}