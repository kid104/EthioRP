import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';

class AuthDatasource {
  static const String _authBase = '${ApiConfig.baseUrl}/api/auth';
  static const String _registerUrl = '$_authBase/register';
  static const String _loginUrl = '$_authBase/login';

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String businessName,
    required String email,
    required String password,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse(_registerUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'businessName': businessName,
        'email': email,
        'password': password,
        'role': role.toUpperCase(),
      }),
    );

    final data = _decodeResponse(response.body);
    if (response.statusCode == 201) {
      return data;
    }
    throw Exception(data['message'] ?? 'Registration failed (${response.statusCode}).');
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(_loginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = _decodeResponse(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Login failed (${response.statusCode}).');
  }

  Map<String, dynamic> _decodeResponse(String body) {
    if (body.isEmpty) return {};
    return jsonDecode(body) as Map<String, dynamic>;
  }
}