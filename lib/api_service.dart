import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String? token;
  static String? refreshToken; // ✅ NEW

  static const String baseUrl =
      "https://madinaty-production.up.railway.app/api/client";

  static Map<String, dynamic> _handleError() {
    return {
      "code": 0,
      "data": [],
      "message": ""
    };
  }

  // ================= LOGIN =================
  static Future<Map<String, dynamic>> login(
      String phone,
      String password,
      ) async {
    final url = Uri.parse('$baseUrl/auth/login/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"phone": phone, "password": password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        token = data['data']?['access'];
        refreshToken = data['data']?['refresh']; // ✅ NEW

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token!);
        await prefs.setString('refresh', refreshToken!); // ✅ NEW
      }

      return data;
    } catch (e) {
      return _handleError();
    }
  }

  // ================= WRAPPER =================
  static Future<http.Response> requestWithAuth(
      Future<http.Response> Function(String token) request) async {

    if (token == null) {
      await loadToken();
    }

    http.Response response = await request(token!);

    // ❌ لو التوكن expired
    if (response.statusCode == 401) {
      bool refreshed = await refreshTokenFunc();

      if (refreshed) {
        response = await request(token!);
      }
    }

    return response;
  }

  // ================= REFRESH TOKEN =================
  static Future<bool> refreshTokenFunc() async {
    final prefs = await SharedPreferences.getInstance();
    final refresh = prefs.getString('refresh');

    if (refresh == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh-token/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"refresh": refresh}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final newAccess = data['data']?['access'];

        if (newAccess != null) {
          await prefs.setString('token', newAccess); // ✅ FIX
          token = newAccess;
          return true;
        }
      }
    } catch (e) {}

    return false;
  }

  // ================= REGISTER =================
  static Future<Map<String, dynamic>> register(
      Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/auth/register/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String phone) async {
    final url = Uri.parse('$baseUrl/auth/forgot-password/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"phone": phone}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  static Future<Map<String, dynamic>> verifyOtp(
      String phone, String otp) async {
    final url = Uri.parse('$baseUrl/auth/verify-otp/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"phone": phone, "otp": otp}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
      String phone, String otp, String newPassword) async {
    final url = Uri.parse('$baseUrl/auth/forget-password/confirm/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "phone": phone,
          "otp": otp,
          "new_password": newPassword,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  // ================= PROTECTED APIs =================
  static Future<Map<String, dynamic>> getRecentReports() async {
    final url = Uri.parse('$baseUrl/complaints/');
    try {
      final response = await requestWithAuth(
            (token) => http.get(url, headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  static Future<Map<String, dynamic>> getProfileData() async {
    final url = Uri.parse('$baseUrl/profile/');
    try {
      final response = await requestWithAuth(
            (token) => http.get(url, headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  static Future<Map<String, dynamic>> getNotifications() async {
    final url = Uri.parse('$baseUrl/notifications/');
    try {
      final response = await requestWithAuth(
            (token) => http.get(url, headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return _handleError();
    }
  }

  // ================= HELPERS =================
  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders() async {
    if (token == null) {
      await loadToken();
    }

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  static Future<Map<String, dynamic>> getNews() async {
    final url = Uri.parse('$baseUrl/news/');
    try {
      final response = await requestWithAuth(
            (token) => http.get(url, headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        }),
      );

      final decodedBody = utf8.decode(response.bodyBytes);
      return jsonDecode(decodedBody);
    } catch (e) {
      return _handleError();
    }
  }
}