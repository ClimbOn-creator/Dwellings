import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'backend_service.dart';

/// Private authenticated booking API. No provider secrets enter the web bundle.
abstract final class ConsultationService {
  static Future<Map<String, dynamic>> request(
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    if (!BackendService.configured) throw StateError('Please sign in first.');
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) throw StateError('Please sign in first.');
    final uri = Uri.base
        .resolve('/api/consultations/$path')
        .replace(queryParameters: query);
    final headers = {
      'authorization': 'Bearer $token',
      'content-type': 'application/json',
    };
    final response =
        await (body == null
                ? http.get(uri, headers: headers)
                : http.post(uri, headers: headers, body: jsonEncode(body)))
            .timeout(const Duration(seconds: 40));
    Map<String, dynamic> result;
    try {
      result = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw StateError(
        'Online appointments are being prepared. Please check back shortly.',
      );
    }
    if (response.statusCode >= 400) {
      throw StateError(
        result['error'] as String? ??
            'Booking is unavailable. Please try again.',
      );
    }
    return result;
  }
}
