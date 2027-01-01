import 'package:dwelling_iq/models/about_story_content.dart';
import 'package:dwelling_iq/models/home_section_copy.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'package:dwelling_iq/services/site_copy_catalog.dart';
import 'package:dwelling_iq/widgets/home_pitch_story.dart';
import 'package:dwelling_iq/widgets/site_copy_text.dart';
import 'package:dwelling_iq/widgets/site_parallax_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'revised Home defaults retain permanent IDs and older wording aliases',
    () {
      for (final entry in homeSectionCopy.entries) {
        expect(siteCopyCatalog[entry.key], entry.value);
        expect(siteCopyIdsByDefault[entry.value], entry.key);
      }
      expect(
        siteCopyIdsByDefault[aboutStoryCopy['about.story.purpose.body']],
        'about.story.purpose.body',
      );
      expect(siteCopyCatalog.containsKey('home.pitch.problem.body'), isTrue);
    },
  );

  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'Home rewrites its existing sections without added pitch blocks or pictures at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: AcquisitionSupportPage()),
        );
        await tester.pumpAndSettle();
        expect(find.byType(HomePitchStory), findsNothing);
        expect(find.byKey(const ValueKey('home-pitch-story')), findsNothing);
        expect(find.text('What’s next'), findsNothing);
        for (final entry in homeSectionCopy.entries) {
          final copy = find.byWidgetPredicate(
            (widget) =>
                widget is SiteCopyText && widget.contentKey == entry.key,
          );
          expect(copy, findsOneWidget);
          expect(tester.widget<SiteCopyText>(copy).fallback, entry.value);
          expect(find.text(entry.value), findsOneWidget);
        }
        for (var i = 0; i < 6; i++) {
          expect(
            find.byKey(ValueKey('about-section-$i-media')),
            findsOneWidget,
          );
          expect(find.byKey(ValueKey('about-section-$i-copy')), findsOneWidget);
        }
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is SiteParallaxImage &&
                widget.contentKey == 'image.design-preview.project.0',
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('home-guided-path-image')),
          findsNothing,
        );
        final community = find
            .ancestor(
              of: find.byKey(const Key('about-section-5-copy')),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration as BoxDecoration).gradient
                        is LinearGradient,
              ),
            )
            .first;
        final closing = find.byKey(const Key('preview-close-section'));
        LinearGradient gradient(Finder section) =>
            (tester.widget<Container>(section).decoration as BoxDecoration)
                    .gradient!
                as LinearGradient;
        expect(gradient(closing).colors.first, gradient(community).colors.last);
        expect(gradient(closing).colors.toSet().length, greaterThan(1));
        expect(
          tester.getRect(closing).top,
          closeTo(tester.getRect(community).bottom, .01),
        );
        final scroll = tester
            .widget<SingleChildScrollView>(
              find.byType(SingleChildScrollView).first,
            )
            .controller!;
        for (
          var offset = 0.0;
          offset < scroll.position.maxScrollExtent;
          offset += 750
        ) {
          scroll.jumpTo(offset);
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const MaterialApp(home: DesignPreviewPage()));
        await tester.pumpAndSettle();
        expect(
          find.text(aboutStoryCopy['about.story.purpose.body']!),
          findsOneWidget,
        );
        expect(
          find.text(homeSectionCopy['about.story.purpose.body']!),
          findsNothing,
        );
        expect(find.text('What’s next'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
