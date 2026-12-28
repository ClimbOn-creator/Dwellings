import 'package:dwelling_iq/screens/public_help_page.dart';
import 'package:dwelling_iq/widgets/webinar_story.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('free webinar series and consulting journey fit $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const PublicHelpPage(topic: PublicHelpTopic.webinars),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Six webinars. Every year.'), findsOneWidget);
      expect(find.text('Free to attend · Live online'), findsOneWidget);
      expect(find.text('Our next date is on its way.'), findsOneWidget);
      expect(find.text('PACT Ownership Lab'), findsNothing);
      final consulting = find.byKey(const ValueKey('webinar-consulting-link'));
      await tester.ensureVisible(consulting);
      await tester.pumpAndSettle();
      await tester.tap(consulting);
      await tester.pumpAndSettle();
      expect(
        tester.widget<PublicHelpPage>(find.byType(PublicHelpPage).last).topic,
        PublicHelpTopic.consultant,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'signup requires consent, keeps failed input and clears it only after server acceptance',
    (tester) async {
      bool fail = true;
      int submits = 0;
      String? receivedPhone;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WebinarSignupForm(
                checkAvailability: () async => true,
                submit:
                    ({required name, required email, required phone}) async {
                      submits++;
                      receivedPhone = phone;
                      if (fail) throw StateError('offline');
                    },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final submit = find.byKey(const ValueKey('webinar-signup-submit'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.enterText(
        find.byKey(const ValueKey('webinar-signup-name')),
        'Alex',
      );
      await tester.enterText(
        find.byKey(const ValueKey('webinar-signup-email')),
        'alex@example.test',
      );
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(submits, 1);
      expect(find.text('Alex'), findsOneWidget);
      expect(
        find.text(
          'Check your inbox to confirm your email. If you’re already confirmed, your signup stays in place.',
        ),
        findsNothing,
      );
      fail = false;
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(receivedPhone, '');
      expect(submits, 2);
      expect(find.text('Alex'), findsNothing);
      expect(find.textContaining('Check your inbox'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('unconfigured signup offers no false registration action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WebinarSignupForm(checkAvailability: () async => false),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('webinar-signup-submit')), findsNothing);
    expect(
      find.textContaining('Online signup is being prepared.'),
      findsOneWidget,
    );
  });
}
