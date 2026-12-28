import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/webinar_schedule.dart';
import 'backend_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class WebinarSignupService {
  static Future<WebinarSnapshot> snapshot() async {
    if (BackendService.configured) {
      final data = await Supabase.instance.client
          .rpc('pact_public_webinar_snapshot')
          .timeout(const Duration(seconds: 10));
      return WebinarSnapshot.fromJson(Map<String, dynamic>.from(data as Map));
    }
    final response = await http
        .get(Uri.base.resolve('/api/webinars'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw StateError('Webinar schedule unavailable');
    }
    return WebinarSnapshot.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<bool> available() async {
    try {
      final response = await http
          .get(Uri.base.resolve('/api/webinar-signup'))
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200 &&
          (jsonDecode(response.body) as Map)['available'] == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> signup({
    required String name,
    required String email,
    required String phone,
    String? webinarId,
  }) async {
    final response = await http
        .post(
          Uri.base.resolve('/api/webinar-signup'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'name': name,
            'email': email,
            'phone': phone,
            'consent': true,
            'webinar_id': ?webinarId,
          }),
        )
        .timeout(const Duration(seconds: 25));
    if (response.statusCode != 202) {
      throw StateError(
        'Your request could not be sent. Please try again shortly.',
      );
    }
  }
}
