import 'package:dwelling_iq/widgets/consulting_story.dart';
import 'package:dwelling_iq/widgets/partner_story.dart';
import 'package:dwelling_iq/models/consulting_content.dart';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/public_help_page.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';
import 'package:dwelling_iq/widgets/app_display_scale.dart';
import 'package:dwelling_iq/widgets/gentle_entrance.dart';
import 'package:dwelling_iq/widgets/site_copy_text.dart';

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
        final connect = find.byWidgetPredicate(
          (widget) =>
              widget is SiteCopyText &&
              widget.contentKey == 'navigation.organizer.help',
        );
        if (mouse != null) {
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(connect));
        } else {
          await tester.tap(connect);
        }
        await tester.pumpAndSettle();
        final panel = find.byKey(const Key('help-navigation-panel'));
        final advisoryLabel = find.descendant(
          of: panel,
          matching: find.text('Advisory services'),
        );
        expect(panel, findsOneWidget);
        expect(advisoryLabel, findsOneWidget);
        expect(
          find.descendant(of: panel, matching: find.text('Partner with us')),
          findsOneWidget,
        );
        final advisoryButton = tester.getRect(
          find.byKey(const ValueKey('help-consultant')),
        );
        final partnerButton = tester.getRect(
          find.byKey(const ValueKey('help-partners')),
        );
        expect(advisoryButton.top, closeTo(partnerButton.top, .5));
        expect(advisoryButton.width, closeTo(partnerButton.width, .01));
        expect(advisoryButton.height, closeTo(partnerButton.height, .01));

        expect(advisoryButton.right, lessThan(partnerButton.left));
        final advisoryStyle = tester
            .widget<TextButton>(find.byKey(const ValueKey('help-consultant')))
            .style!;
        expect(advisoryStyle.backgroundColor, isNull);
        expect(advisoryStyle.alignment, Alignment.centerLeft);
        final dropdownIcons = tester.widgetList<Icon>(
          find.descendant(
            of: find.byKey(const Key('help-navigation-panel')),
            matching: find.byType(Icon),
          ),
        );
        expect(dropdownIcons.length, 3);
        expect(
          dropdownIcons.every(
            (icon) =>
                icon.icon == Icons.arrow_forward_rounded && icon.size == 14,
          ),
          isTrue,
        );
        final arrow = tester.getRect(
          find.descendant(
            of: find.byKey(const ValueKey('help-consultant')),
            matching: find.byType(Icon),
          ),
        );
        expect(arrow.left, greaterThan(tester.getRect(advisoryLabel).right));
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
            await tester.tap(connect);
            await tester.pumpAndSettle();
          }
        }
        await mouse?.removePointer();
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  testWidgets(
    'Connect pages keep their backgrounds still without motion controls',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      for (final topic in PublicHelpTopic.values) {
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
  for (final topic in PublicHelpTopic.values) {
    for (final reduced in [false, true]) {
      testWidgets(
        '${topic.name} visibly animates at 80% scale with Reduce Motion: $reduced',
        (tester) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(disableAnimations: reduced);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          SharedPreferences.setMockInitialValues({});
          final navigator = GlobalKey<NavigatorState>();
          await tester.pumpWidget(
            MaterialApp(
              navigatorKey: navigator,
              builder: (_, child) => AppDisplayScale(child: child!),
              home: const Scaffold(),
            ),
          );
          navigator.currentState!.push(
            PageRouteBuilder<void>(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (_, _, _) => PublicHelpPage(topic: topic),
            ),
          );
          await tester.pump();
          await tester.pump();
          final titleId = switch (topic) {
            PublicHelpTopic.consultant => 'consulting.public.title',
            PublicHelpTopic.webinars => 'webinars.public.title',
            PublicHelpTopic.partners => 'partners.public.title',
          };
          final title = find.byWidgetPredicate(
            (widget) => widget is SiteCopyText && widget.contentKey == titleId,
          );
          final reveal = find
              .ancestor(of: title, matching: find.byType(GentleEntrance))
              .first;
          final opacity = find
              .descendant(of: reveal, matching: find.byType(Opacity))
              .first;
          expect(tester.widget<Opacity>(opacity).opacity, 0);
          if (reduced) {
            expect(
              find.descendant(of: reveal, matching: find.byType(Transform)),
              findsNothing,
            );
            await tester.pump(const Duration(milliseconds: 50));
          } else {
            await tester.pump(const Duration(milliseconds: 200));
            expect(tester.widget<Opacity>(opacity).opacity, 0);
            await tester.pump(const Duration(milliseconds: 350));
          }
          await tester.pump(const Duration(milliseconds: 120));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));
          expect(
            tester.widget<Opacity>(opacity).opacity,
            inExclusiveRange(0, 1),
          );
          await tester.pumpAndSettle();
          expect(tester.widget<Opacity>(opacity).opacity, 1);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
