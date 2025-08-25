import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:realestate/utils/constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();

  final String _tokenKey = 'authToken';
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Accept': 'application/json'},
      body: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final String token = responseData['token'];
      await _saveAuthToken(token);
      return {'success': true, 'data': responseData};
    } else {
      final errorData = json.decode(response.body);
      return {
        'success': false,
        'message': errorData['message'] ?? 'فشل تسجيل الدخول',
      };
    }
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Accept': 'application/json'},
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    if (response.statusCode == 201) {
      final responseData = json.decode(response.body);
      final String token = responseData['token'];
      await _saveAuthToken(token);
      return {'success': true, 'data': responseData};
    } else {
      final errorData = json.decode(response.body);
      return {
        'success': false,
        'message': errorData['message'] ?? 'فشل التسجيل',
      };
    }
  }

  Future<Map<String, dynamic>> logout() async {
    final token = await getAuthToken();
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      await _deleteAuthToken();
      return {'success': true, 'message': 'تم تسجيل الخروج بنجاح'};
    } else {
      final errorData = json.decode(response.body);
      return {
        'success': false,
        'message': errorData['message'] ?? 'فشل تسجيل الخروج',
      };
    }
  }

  Future<void> _saveAuthToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getAuthToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<void> _deleteAuthToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
