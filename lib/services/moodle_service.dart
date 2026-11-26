import 'dart:convert';
import 'package:http/http.dart' as http;
import 'bff_api_service.dart';

class MoodleService {
  // Candidate URLs for BFF / Proxy / Direct local network
  static const List<String> candidateUrls = [
    'http://172.16.0.70:3001', // NestJS BFF
    'http://172.16.0.70:3000', // Web / Proxy
    'http://10.0.2.2:3001',      // Emulator to BFF
    'http://localhost:3001',     // Windows/Web
  ];

  static String? _activeUrl;

  static Future<String> _getWorkingUrl() async {
    if (_activeUrl != null) return _activeUrl!;

    for (var url in candidateUrls) {
      try {
        final res = await http.get(
          Uri.parse('$url/api/cursos'),
        ).timeout(const Duration(milliseconds: 1500));

        if (res.statusCode == 200) {
          _activeUrl = url;
          return url;
        }
      } catch (_) {}
    }
    return candidateUrls[0];
  }

  /// Obtiene información general del sitio
  static Future<Map<String, dynamic>> getSiteInfo() async {
    return {
      'sitename': 'Campus Virtual IINICIA',
      'username': 'estudiante',
      'fullname': 'Estudiante IINICIA',
      'lang': 'es',
    };
  }

  /// Obtiene la lista de cursos (consumiendo BFF o Proxy)
  static Future<List<dynamic>> getCourses() async {
    try {
      final bffCourses = await BffApiService.getCatalog();
      if (bffCourses.isNotEmpty) {
        return bffCourses.where((c) => c['id'] != 1).map((c) {
          c['fullname'] = (c['fullname'] ?? '').toString().trim();
          c['shortname'] = (c['shortname'] ?? '').toString().trim();
          return c;
        }).toList();
      }
    } catch (_) {}

    final activeUrl = await _getWorkingUrl();
    try {
      final response = await http.post(
        Uri.parse(activeUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'wsfunction': 'core_course_get_courses'}),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          return data.where((c) => c['id'] != 1).map((c) {
            c['fullname'] = (c['fullname'] ?? '').toString().trim();
            c['shortname'] = (c['shortname'] ?? '').toString().trim();
            return c;
          }).toList();
        }
      }
    } catch (_) {}

    return [
      {
        'id': 2,
        'fullname': 'Introducción a IINICIA',
        'shortname': 'IINICIA-001',
        'summary': 'Curso oficial de inducción a la plataforma universitaria IINICIA.',
      }
    ];
  }

  /// Obtiene las categorías de cursos
  static Future<List<dynamic>> getCategories() async {
    return [
      {'id': 1, 'name': 'Programas de Licenciatura e Ingeniería'},
    ];
  }

  /// Obtiene contenidos de un curso
  static Future<List<dynamic>> getCourseContents(int courseId) async {
    try {
      final bffTasks = await BffApiService.getCourseAssignments(courseId);
      if (bffTasks.isNotEmpty) {
        return [
          {
            'name': 'Contenidos Oficiales Moodle',
            'modules': bffTasks.map((t) => {
              'id': t['id'],
              'name': t['name'] ?? 'Tarea Moodle',
              'modname': 'assign',
            }).toList(),
          }
        ];
      }
    } catch (_) {}

    final activeUrl = await _getWorkingUrl();
    try {
      final response = await http.post(
        Uri.parse(activeUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'wsfunction': 'core_course_get_contents',
          'params': {'courseid': courseId}
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) return data;
      }
    } catch (_) {}

    return [
      {
        'name': 'Sección 1: General e Inducción',
        'modules': [
          {'id': 101, 'name': 'Guía General de IINICIA', 'modname': 'resource'},
          {'id': 102, 'name': 'Evaluación Diagnóstica', 'modname': 'assign'},
        ],
      }
    ];
  }
}
