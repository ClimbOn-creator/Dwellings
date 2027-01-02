import 'dart:convert';

import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/services/backend_service.dart';
import 'package:dwelling_iq/services/site_content_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const copyKey = 'preview.project.1.body';
  const imageKey = 'image.about.workshop';
  const savedCopy = 'An owner-edited first sentence.\n\nAnother sentence.';
  const savedImage = 'https://example.test/owner-workshop.jpg';

  setUpAll(() async {
    if (!BackendService.configured) return;
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: BackendService.supabaseUrl,
      publishableKey: BackendService.supabaseKey,
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/site_content');
        return http.Response(
          jsonEncode([
            {'content_key': copyKey, 'content_value': savedCopy},
            {'content_key': imageKey, 'content_value': savedImage},
          ]),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
  });
  tearDownAll(() async {
    if (BackendService.configured) await Supabase.instance.dispose();
  });

  testWidgets(
    'Home collage and single-paragraph story retain published overrides',
    (tester) async {
      await SiteContentService.initialize();
      await tester.pumpWidget(
        const MaterialApp(home: AcquisitionSupportPage()),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('An owner-edited first sentence. Another sentence.'),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is NetworkImage &&
              (w.image as NetworkImage).url == savedImage,
        ),
        findsOneWidget,
      );
      expect(SiteContentService.published(copyKey), savedCopy);
      expect(SiteContentService.published(imageKey), savedImage);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: !BackendService.configured,
  );
}
