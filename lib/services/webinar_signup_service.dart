import 'dart:convert';
import 'package:http/http.dart' as http;

abstract final class WebinarSignupService {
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
