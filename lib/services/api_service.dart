import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.88.130:8000/api';

  // quản lý token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ─── Header dùng chung ───────────────────────────────────

  // auth: true = thêm token vào header, false = không cần token
  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ─── Helper xử lý response ───────────────────────────────

  // Hàm này kiểm tra status code:
  // 200-299 = thành công → trả về data
  // Khác    = lỗi → ném Exception
  static dynamic _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    // Lỗi validation từ Laravel (422)
    if (body is Map && body.containsKey('errors')) {
      final errors = body['errors'] as Map<String, dynamic>;
      final firstError = errors.values.first;
      final msg = firstError is List ? firstError.first : firstError.toString();
      throw Exception(msg);
    }
    throw Exception(body['message'] ?? 'Có lỗi xảy ra');
  }

  // ─── AUTH APIs ───────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: await _headers(auth: false),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: await _headers(auth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _handleResponse(response);
  }

  static Future<void> logout() async {
    await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: await _headers(),
    );
  }

  // ─── TODO APIs ───────────────────────────────────────────

  static Future<List<dynamic>> getTodos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/todos'),
      headers: await _headers(),
    );
    return _handleResponse(response); // Laravel trả về array
  }

  static Future<Map<String, dynamic>> createTodo(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/todos'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> updateTodo(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/todos/$id'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  static Future<void> deleteTodo(int id) async {
    await http.delete(
      Uri.parse('$baseUrl/todos/$id'),
      headers: await _headers(),
    );
  }

  static Future<Map<String, dynamic>> toggleTodo(int id) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/todos/$id/toggle'),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }
}
