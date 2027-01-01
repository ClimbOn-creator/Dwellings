import 'package:dwelling_iq/services/site_copy_catalog.dart';
import 'package:dwelling_iq/models/webinar_programme.dart';
import 'package:dwelling_iq/widgets/webinar_learning_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'empty resource slots never become aliases for private dynamic text',
    () {
      expect(siteCopyIdsByDefault.containsKey(''), false);
      expect(siteCopyCatalog.containsKey('webinars.replay.0.url'), true);
    },
  );
  test(
    'replay links reject executable, insecure and credential-bearing URLs',
    () {
      for (final url in [
        '',
        'javascript:alert(1)',
        'http://example.com/replay',
        'https://user:secret@example.com/replay',
      ]) {
        expect(webinarReplayUri(url), isNull);
      }
      expect(
        webinarReplayUri('https://www.youtube.com/watch?v=real-video')?.host,
        'www.youtube.com',
      );
    },
  );
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'proposed programme, first speaker, downloads and FAQ fit $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final opened = <Uri>[];
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    WebinarFeaturedSession(
                      loading: false,
                      failed: false,
                      onJoin: () {},
                    ),
                    const WebinarProgramme(),
                    WebinarResourceLibrary(
                      open: (uri) async {
                        opened.add(uri);
                        return true;
                      },
                    ),
                    const WebinarFaq(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Daniela Fischer'), findsNWidgets(2));
        expect(find.text('PROPOSED 2027 PROGRAMME'), findsOneWidget);
        expect(
          find.text('Define the role you want as an owner.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Turn your non-negotiables into practical search criteria.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Choose a manageable next step in your acquisition journey.',
          ),
          findsOneWidget,
        );
        for (final id in webinarProgrammeIds) {
          expect(find.byKey(ValueKey('webinar-programme-$id')), findsOneWidget);
        }
        for (final id in webinarWorksheetIds) {
          final button = find.byKey(ValueKey('webinar-worksheet-$id'));
          await tester.ensureVisible(button);
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
        expect(opened.map((u) => u.path), [
          for (final id in webinarWorksheetIds) '/worksheets/pactus-$id.pdf',
        ]);
        expect(find.text('Watch replay'), findsNothing);
        final faq = find.byKey(const ValueKey('webinar-faq-0'));
        await tester.ensureVisible(faq);
        await tester.tap(find.text('Are the webinars free?'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Yes. The Pactus webinar programme is free to attend, with no purchase required.',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
