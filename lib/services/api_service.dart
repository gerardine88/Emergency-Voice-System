import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  // 🔗 Base URL from config.dart
  static final String baseUrl = Config.baseUrl;

  // ===============================
  // LOGIN
  // ===============================
  static Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password, "role": role}),
      );

      print("📝 LOGIN status: ${res.statusCode}");
      print("📝 LOGIN body: ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        if (data is Map<String, dynamic> && data["user"] != null) {
          return Map<String, dynamic>.from(data["user"]);
        }
      }

      return null;
    } catch (e) {
      print("❌ Login error: $e");
      return null;
    }
  }

  // ===============================
  // SEND REPORT
  // ===============================
  static Future<bool> sendReport({
    required String audioPath,
    required double latitude,
    required double longitude,
    required String deviceId,
    required String deviceModel,
    required String simInfo,
    required String createdAt,
  }) async {
    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/reports"),
      );

      request.fields["latitude"] = latitude.toString();
      request.fields["longitude"] = longitude.toString();
      request.fields["deviceId"] = deviceId;
      request.fields["deviceModel"] = deviceModel;
      request.fields["simInfo"] = simInfo;
      request.fields["status"] = "pending";
      request.fields["createdAt"] = DateTime.now().toIso8601String();

      if (audioPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath("audio", audioPath),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("📝 Send report response: ${response.statusCode}");
      print("📝 Send report body: $responseBody");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ Error sending report: $e");
      return false;
    }
  }

  // ===============================
  // GET ALL REPORTS
  // ===============================
  static Future<List<Map<String, dynamic>>> getReports() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reports"));

      print("📝 GET /reports response: ${response.statusCode}");
      print("📝 GET /reports body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map<String, dynamic> && data["reports"] != null) {
          return List<Map<String, dynamic>>.from(data["reports"]);
        }

        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
      }

      return [];
    } catch (e) {
      print("❌ GetReports error: $e");
      return [];
    }
  }

  // ===============================
  // GET RESPONDERS
  // ===============================
  static Future<List<Map<String, dynamic>>> getResponders() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/responders"));

      print("📝 GET /responders: ${response.statusCode}");
      print("📝 GET /responders body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map<String, dynamic> && data["responders"] != null) {
          return List<Map<String, dynamic>>.from(data["responders"]);
        }

        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
      }

      return [];
    } catch (e) {
      print("❌ GetResponders error: $e");
      return [];
    }
  }

  // ===============================
  // ASSIGN RESPONDER
  // ===============================
  static Future<bool> assignResponder({
    required String reportId,
    required String responderId,
  }) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/reports/$reportId/assign"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"responderId": responderId}),
      );

      print("📝 Assign responder status: ${response.statusCode}");
      print("📝 Assign responder body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("❌ AssignResponder error: $e");
      return false;
    }
  }

  // ===============================
  // GET REPORTS FOR RESPONDER
  // ===============================
  static Future<List<Map<String, dynamic>>> getResponderReports({
    required String userId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/reports/responder/$userId"),
      );

      print("📝 GET responder reports: ${response.statusCode}");
      print("📝 GET responder reports body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map<String, dynamic> && data["reports"] != null) {
          return List<Map<String, dynamic>>.from(data["reports"]);
        }
      }

      return [];
    } catch (e) {
      print("❌ GetResponderReports error: $e");
      return [];
    }
  }

  // ===============================
  // START RESPONDING
  // ===============================
  static Future<bool> startResponding({required String reportId}) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/reports/$reportId/start"),
      );

      print("📝 Start responding: ${response.statusCode}");
      print("📝 Start responding body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("❌ StartResponding error: $e");
      return false;
    }
  }

  // ===============================
  // MARK RESOLVED
  // ===============================
  static Future<bool> markResolved({required String reportId}) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/reports/$reportId/resolve"),
      );

      print("📝 Mark resolved: ${response.statusCode}");
      print("📝 Mark resolved body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("❌ MarkResolved error: $e");
      return false;
    }
  }
}
