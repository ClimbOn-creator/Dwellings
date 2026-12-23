import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/public_help_page.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('Help opens separate empty gradient pages at $width', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: AcquisitionSupportPage()),
      );
      await tester.pumpAndSettle();
      final mouse = width > 700
          ? await tester.createGesture(kind: PointerDeviceKind.mouse)
          : null;
      if (mouse != null) {
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(find.text('Help')));
      } else {
        await tester.tap(find.text('Help'));
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('help-navigation-panel')), findsOneWidget);
      for (final topic in PublicHelpTopic.values) {
        await tester.tap(find.byKey(ValueKey('help-${topic.name}')));
        await tester.pumpAndSettle();
        expect(
          tester.widget<PublicHelpPage>(find.byType(PublicHelpPage)).topic,
          topic,
        );
        final background = tester.widget<Container>(
          find.byKey(ValueKey('public-help-${topic.name}-background')),
        );
        final gradient =
            (background.decoration! as BoxDecoration).gradient!
                as LinearGradient;
        expect(
          gradient.colors.first,
          topic == PublicHelpTopic.consultant
              ? PactBrand.coral
              : PactBrand.mint,
        );
        expect(find.byKey(const Key('pebble_page_help')), findsNothing);
        expect(tester.takeException(), isNull);
        if (topic == PublicHelpTopic.consultant) {
          await tester.tap(find.text('Help'));
          await tester.pumpAndSettle();
        }
      }
      await mouse?.removePointer();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
