import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dwelling_iq/services/cal_booking_config.dart';
import 'package:dwelling_iq/widgets/cal_booking_panel.dart';

void main() {
  test('accepts a Cal.com event and strips tracking or prefilled data', () {
    expect(
      CalBookingConfig.parse(
        ' https://cal.com/pact/30min?email=private@example.com#details ',
      )?.toString(),
      'https://cal.com/pact/30min',
    );
    expect(
      CalBookingConfig.parse('https://www.cal.com/pact/consultation')?.host,
      'cal.com',
    );
  });
  test('rejects incomplete, unsafe and unrelated booking destinations', () {
    for (final value in [
      '',
      'https://cal.com/pact',
      'http://cal.com/pact/30min',
      'https://cal.com.evil.test/pact/30min',
      'https://user:secret@cal.com/pact/30min',
      'javascript:alert(1)',
      'https://cal.com:8443/pact/30min',
    ]) {
      expect(CalBookingConfig.parse(value), isNull, reason: value);
    }
  });
  testWidgets('calendar launch failure stays on page and offers retry', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CalBookingPanel(
              openCalendar: (_) async {
                calls++;
                return false;
              },
            ),
          ),
        ),
      ),
    );
    final chat = find.byKey(const ValueKey('consulting-chat-button'));
    await tester.ensureVisible(chat);
    await tester.tap(chat);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(
      find.text('The calendar could not open. Please try again.'),
      findsOneWidget,
    );
    expect(find.byType(CalBookingPanel), findsOneWidget);
  });
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'three advisory packages explore details and chat opens Cal at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Uri? opened;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CalBookingPanel(
                  openCalendar: (uri) async {
                    opened = uri;
                    return true;
                  },
                ),
              ),
            ),
          ),
        );
        expect(find.text('Explore'), findsNWidgets(3));
        expect(find.text('30 minutes · Free'), findsOneWidget);
        expect(find.text('Dependent on availability'), findsNWidgets(2));
        expect(find.textContaining('60 minutes · CAD'), findsNothing);
        final first = find.byKey(
          const ValueKey('consulting-package-introduction'),
        );
        final last = find.byKey(
          const ValueKey('consulting-package-acquisition'),
        );
        if (width > 900) {
          expect(tester.getTopLeft(first).dy, tester.getTopLeft(last).dy);
          expect(tester.getSize(first).height, tester.getSize(last).height);
        } else {
          expect(
            tester.getBottomLeft(first).dy,
            lessThan(tester.getTopLeft(last).dy),
          );
        }
        for (final id in ['introduction', 'follow_up', 'acquisition']) {
          final explore = find.byKey(ValueKey('consulting-explore-$id'));
          await tester.ensureVisible(explore);
          await tester.tap(explore);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          await tester.tap(find.text('Close'));
          await tester.pumpAndSettle();
        }
        final chat = find.byKey(const ValueKey('consulting-chat-button'));
        await tester.ensureVisible(chat);
        expect(tester.getSize(chat).width, greaterThan(width * .9));
        await tester.tap(chat);
        await tester.pumpAndSettle();
        expect(opened, CalBookingConfig.event);
        expect(
          opened.toString(),
          'https://cal.com/daniela-fischer-f8pv1d/30min',
        );
        expect(find.byType(Dialog), findsNothing);
        expect(find.text('Confirm my introduction'), findsNothing);
        expect(find.text('Follow-ups coming soon'), findsNothing);
        expect(find.byKey(const ValueKey('open-cal-booking')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
