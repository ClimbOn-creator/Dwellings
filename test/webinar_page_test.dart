import 'package:dwelling_iq/models/webinar_schedule.dart';
import 'package:dwelling_iq/widgets/webinar_story.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'live webinar totals, schedule and one join button fit $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        var total = 12;
        final next = ScheduledWebinar(
          id: '11111111-1111-4111-8111-111111111111',
          title: 'Fixture upcoming webinar',
          startsAt: DateTime.now().add(const Duration(days: 1)),
          endsAt: DateTime.now().add(const Duration(days: 1, hours: 1)),
          scheduleLabel: 'Tomorrow at 2:00 PM (UTC)',
        );
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                controller: scroll,
                child: WebinarStory(
                  controller: scroll,
                  loadSnapshot: () async => WebinarSnapshot(
                    webinarsOffered: total,
                    peopleHelped: 42,
                    next: next,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('12'), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
        expect(
          find.text('Next webinar: Fixture upcoming webinar'),
          findsOneWidget,
        );
        expect(find.text('Tomorrow at 2:00 PM (UTC)'), findsOneWidget);
        expect(find.text('Explore consulting'), findsNothing);
        expect(
          find.text('Want to talk about your own next chapter?'),
          findsNothing,
        );
        expect(find.byType(WebinarSignupForm), findsNothing);
        expect(
          find.byKey(const ValueKey('webinar-programme-first-90-days')),
          findsOneWidget,
        );
        expect(find.text('What can a webinar help you do?'), findsOneWidget);
        final photo = find.byKey(const ValueKey('webinar-explanation-photo'));
        final words = find.byKey(const ValueKey('webinar-explanation-copy'));
        if (width > 800) {
          expect(
            tester.getTopLeft(photo).dx,
            lessThan(tester.getTopLeft(words).dx),
          );
          expect(
            tester.getSize(photo).width,
            lessThan(tester.getSize(words).width),
          );
        } else {
          expect(
            tester.getBottomLeft(photo).dy,
            lessThan(tester.getTopLeft(words).dy),
          );
        }

        expect(find.text('Be part of the next conversation.'), findsNothing);
        total = 13;
        await tester.pump(const Duration(seconds: 31));
        await tester.pumpAndSettle();
        expect(find.text('13'), findsOneWidget);
        final join = find.byKey(const ValueKey('webinar-join-button'));
        expect(find.byType(FilledButton), findsOneWidget);
        await tester.ensureVisible(join);
        await tester.pumpAndSettle();
        await tester.tap(join);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(WebinarSignupForm), findsOneWidget);
        expect(find.text('Join this webinar'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets('empty schedule uses real zeros and does not invent a date', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: WebinarStory(
              controller: scroll,
              loadSnapshot: () async =>
                  const WebinarSnapshot(webinarsOffered: 0, peopleHelped: 0),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(2));
    expect(
      find.text('The next webinar date will be announced soon.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });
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
      find.text('Registration will open shortly. Please check back soon.'),
      findsOneWidget,
    );
  });
}
