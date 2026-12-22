import '../datasource/auth_datasource.dart';

class AuthService {
  static final AuthDatasource _datasource = AuthDatasource();

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String businessName,
    required String email,
    required String password,
    required String role,
  }) {
    return _datasource.register(
      fullName: fullName,
      businessName: businessName,
      email: email,
      password: password,
      role: role,
    );
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _datasource.login(email: email, password: password);
  }
}