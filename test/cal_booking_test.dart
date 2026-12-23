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
  testWidgets(
    'does not offer a false booking action when no account is configured',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CalBookingPanel(bookingUrl: '')),
        ),
      );
      expect(find.byKey(const ValueKey('open-cal-booking')), findsNothing);
      expect(
        find.text('Online appointments will be available here soon.'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'opens the configured calendar without claiming a confirmed booking',
    (tester) async {
      Uri? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CalBookingPanel(
              bookingUrl: 'https://cal.com/pact/30min',
              openBooking: (url) async {
                opened = url;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('open-cal-booking')));
      await tester.pumpAndSettle();
      expect(opened?.toString(), 'https://cal.com/pact/30min');
      expect(find.text('Booking confirmed'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('failed calendar opening shows an error and allows retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalBookingPanel(
            bookingUrl: 'https://cal.com/pact/30min',
            openBooking: (_) async => false,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-cal-booking')));
    await tester.pumpAndSettle();
    expect(
      find.text('The calendar could not open. Please try again.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('open-cal-booking')))
          .onPressed,
      isNotNull,
    );
  });
}
