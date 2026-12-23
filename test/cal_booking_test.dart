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
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'booking requires sign-in and paid follow-ups stay inactive at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: CalBookingPanel()),
            ),
          ),
        );
        expect(
          find.byKey(const ValueKey('consultation-sign-in')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('open-cal-booking')), findsNothing);
        final followUp = find.widgetWithText(
          OutlinedButton,
          'Follow-ups coming soon',
        );
        expect(tester.widget<OutlinedButton>(followUp).onPressed, isNull);
        expect(find.textContaining('60 minutes · CAD'), findsOneWidget);
        expect(
          find.textContaining('Pricing will be announced'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
