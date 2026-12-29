import 'package:dwelling_iq/widgets/consulting_story.dart';
import 'package:dwelling_iq/widgets/partner_story.dart';
import 'package:dwelling_iq/services/site_content_service.dart';
import 'package:dwelling_iq/models/consulting_content.dart';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/public_help_page.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'Connect opens advisory, webinar and partnership pages at $width',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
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
            home: const AcquisitionSupportPage(),
          ),
        );
        await tester.pumpAndSettle();
        final mouse = width > 700
            ? await tester.createGesture(kind: PointerDeviceKind.mouse)
            : null;
        if (mouse != null) {
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(find.text('Connect')));
        } else {
          await tester.tap(find.text('Connect'));
        }
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('help-navigation-panel')), findsOneWidget);
        expect(find.text('Advisory services'), findsOneWidget);
        expect(find.text('Partner with us'), findsOneWidget);
        final advisoryButton = tester.getRect(
          find.byKey(const ValueKey('help-consultant')),
        );
        final partnerButton = tester.getRect(
          find.byKey(const ValueKey('help-partners')),
        );
        expect(advisoryButton.top, closeTo(partnerButton.top, .5));
        expect(advisoryButton.right, lessThan(partnerButton.left));
        final advisoryStyle = tester
            .widget<TextButton>(find.byKey(const ValueKey('help-consultant')))
            .style!;
        expect(advisoryStyle.backgroundColor, isNull);
        expect(advisoryStyle.alignment, Alignment.topLeft);
        expect(
          tester.getSize(find.byKey(const Key('help-navigation-panel'))).height,
          lessThan(160),
        );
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
          expect(gradient.colors.first, switch (topic) {
            PublicHelpTopic.consultant => PactBrand.coral,
            PublicHelpTopic.webinars => PactBrand.mint,
            PublicHelpTopic.partners => PactBrand.lilac,
          });
          if (topic == PublicHelpTopic.consultant) {
            final bodies = [
              for (var i = 0; i < 2; i++)
                consultingCopy['consulting.public.section.$i.body']!,
            ];
            expect(
              bodies[1].split(RegExp(r'\s+')).length,
              lessThanOrEqualTo(100),
            );
            for (var i = 0; i < 2; i++) {
              final photo = find.byKey(ValueKey('consulting-photo-$i'));
              final copy = find.byKey(ValueKey('consulting-copy-$i'));
              expect(photo, findsOneWidget);
              if (width > 800) {
                expect(
                  tester.getTopLeft(photo).dx,
                  i == 0
                      ? lessThan(tester.getTopLeft(copy).dx)
                      : greaterThan(tester.getTopLeft(copy).dx),
                );
              } else {
                if (i == 0) {
                  expect(
                    tester.getBottomLeft(photo).dy,
                    lessThan(tester.getTopLeft(copy).dy),
                  );
                } else {
                  expect(
                    tester.getBottomLeft(copy).dy,
                    lessThan(tester.getTopLeft(photo).dy),
                  );
                }
              }
            }
          }
          expect(find.byKey(const Key('pebble_page_help')), findsNothing);
          expect(tester.takeException(), isNull);
          if (topic == PublicHelpTopic.partners) {
            expect(
              find.descendant(
                of: find.byType(PartnerStory),
                matching: find.text('Partner with us'),
              ),
              findsOneWidget,
            );
          }
          if (topic != PublicHelpTopic.values.last) {
            await tester.tap(find.text('Connect'));
            await tester.pumpAndSettle();
          }
        }
        await mouse?.removePointer();
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  testWidgets(
    'partner gradient keeps its existing drift and pauses for editing',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      addTearDown(() => SiteContentService.editing.value = false);
      await tester.pumpWidget(
        const MaterialApp(
          home: PublicHelpPage(topic: PublicHelpTopic.partners),
        ),
      );
      final moving = find.descendant(
        of: find.byType(DriftingConsultingGradient),
        matching: find.byType(DecoratedBox),
      );
      LinearGradient gradient() =>
          (tester.widget<DecoratedBox>(moving).decoration as BoxDecoration)
                  .gradient!
              as LinearGradient;
      final initial = gradient();
      await tester.pump(const Duration(seconds: 3));
      expect(gradient().begin, isNot(initial.begin));
      expect(gradient().colors, initial.colors);
      SiteContentService.editing.value = true;
      await tester.pumpAndSettle();
      expect(moving, findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Advisory and Webinars keep their backgrounds still without motion controls',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      for (final topic in [
        PublicHelpTopic.consultant,
        PublicHelpTopic.webinars,
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(topic),
            home: PublicHelpPage(topic: topic),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DriftingConsultingGradient), findsNothing);
        expect(find.text('Pause motion'), findsNothing);
        expect(find.text('Play motion'), findsNothing);
        expect(find.byType(Switch), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
}
