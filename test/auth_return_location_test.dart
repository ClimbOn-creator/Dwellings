import 'package:dwelling_iq/services/auth_return_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'callback stays on the current preview and preserves Learning destination',
    () {
      final page = Uri.parse(
        'https://5ecfe0fb.dwelling-iq-app.pages.dev/?old=value#private-fragment',
      );
      expect(
        AuthReturnLocation.web(page, module: 'learning-map').toString(),
        'https://5ecfe0fb.dwelling-iq-app.pages.dev/?module=learning-map',
      );
      expect(
        AuthReturnLocation.web(page).toString(),
        'https://5ecfe0fb.dwelling-iq-app.pages.dev/',
      );
    },
  );
  test(
    'only fixed Learning modules survive; local development ports are retained',
    () {
      final page = Uri.parse('http://localhost:54321/?code=private');
      for (final module in AuthReturnLocation.learningModules) {
        final callback = AuthReturnLocation.web(page, module: module);
        expect(callback.origin, 'http://localhost:54321');
        expect(callback.queryParameters, {'module': module});
      }
      for (final invalid in [
        'https://other.example/',
        '//other.example/',
        'unknown',
        'learning-fake',
      ]) {
        expect(
          AuthReturnLocation.web(page, module: invalid).toString(),
          'http://localhost:54321/',
        );
      }
      expect(
        () => AuthReturnLocation.web(
          Uri.parse('https://user:secret@example.com/'),
        ),
        throwsArgumentError,
      );
    },
  );
}
