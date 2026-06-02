import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('user_token', token); // حفظ الـ Token
}

class AuthRepository {
  final String _loginUrl = 'https://pharmauthentication.runasp.net/api/Auth/token';

  Future<String?> authenticate(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(_loginUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token']; // استخراج الـ Token
        await saveToken(token); // حفظ الـ Token
        return token; // إرجاع الـ Token
      }
      return null;
    } catch (error) {
      throw Exception('Failed to login: $error');
    }
  }
}

Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('user_token'); // استرجاع الـ Token
}
