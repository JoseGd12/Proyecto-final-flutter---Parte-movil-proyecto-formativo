import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario.dart';

class AuthService {
  static const String _userKey = 'user_data';

  Future<LoginResponse> login(String correo, String contrasena) async {
    // Por ahora, sin autenticación
    // Este método se puede implementar más adelante si es necesario
    return LoginResponse(
      success: false,
      message: 'Autenticación no implementada',
    );
  }

  Future<bool> resetPassword(String email) async {
    // Por ahora, sin funcionalidad
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  Future<String?> getToken() async {
    // Por ahora, retornar null ya que no hay autenticación
    return null;
  }

  Future<Usuario?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return Usuario.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    // Por ahora, siempre retornar false ya que no hay autenticación
    return false;
  }
}
