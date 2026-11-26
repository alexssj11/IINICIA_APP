import 'dart:convert';
import 'package:http/http.dart' as http;
import 'supabase_service.dart';

class BffApiService {
  // Base URLs configuradas con la IP oficial de red 172.16.0.70
  static const String bffBaseUrl = 'http://172.16.0.70:3001';
  static const String webBaseUrl = 'http://172.16.0.70:3000';
  static const String moodleBaseUrl = 'http://172.16.0.70:8080';

  /// Obtiene los encabezados con Bearer JWT si existe una sesión activa en Supabase
  static Map<String, String> _getHeaders({bool requireAuth = true}) {
    final headers = {'Content-Type': 'application/json'};
    if (requireAuth) {
      final session = SupabaseService.client.auth.currentSession;
      if (session != null && session.accessToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${session.accessToken}';
      }
    }
    return headers;
  }

  /// Catálogo general: GET http://172.16.0.70:3001/api/cursos (Público)
  static Future<List<dynamic>> getCatalog() async {
    try {
      final response = await http.get(
        Uri.parse('$bffBaseUrl/api/cursos'),
        headers: _getHeaders(requireAuth: false),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) return data;
      }
    } catch (_) {}
    return [];
  }

  /// Cursos del estudiante: GET http://172.16.0.70:3001/api/usuarios/{moodle_user_id}/cursos (Requiere JWT)
  static Future<List<dynamic>> getStudentCourses(int moodleUserId) async {
    try {
      final response = await http.get(
        Uri.parse('$bffBaseUrl/api/usuarios/$moodleUserId/cursos'),
        headers: _getHeaders(requireAuth: true),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) return data;
      }
    } catch (_) {}
    return [];
  }

  /// Tareas: GET http://172.16.0.70:3001/api/cursos/{course_id}/tareas (Requiere JWT)
  static Future<List<dynamic>> getCourseAssignments(int courseId) async {
    try {
      final response = await http.get(
        Uri.parse('$bffBaseUrl/api/cursos/$courseId/tareas'),
        headers: _getHeaders(requireAuth: true),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) return data;
      }
    } catch (_) {}
    return [];
  }

  /// Calificaciones: GET http://172.16.0.70:3001/api/usuarios/{moodle_user_id}/cursos/{course_id}/calificaciones (Requiere JWT)
  static Future<Map<String, dynamic>> getStudentGrades(int moodleUserId, int courseId) async {
    try {
      final response = await http.get(
        Uri.parse('$bffBaseUrl/api/usuarios/$moodleUserId/cursos/$courseId/calificaciones'),
        headers: _getHeaders(requireAuth: true),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map<String, dynamic>) return data;
      }
    } catch (_) {}
    return {};
  }
}
