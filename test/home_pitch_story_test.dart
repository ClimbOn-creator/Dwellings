import 'package:dwelling_iq/models/about_story_content.dart';
import 'package:dwelling_iq/models/home_section_copy.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/services/auth_return_location.dart';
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

  testWidgets('Home study cards keep their destination through sign-in', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AcquisitionSupportPage()));
    await tester.pumpAndSettle();
    for (final (label, view, module) in [
      ('Prepare', LearningView.prepare, 'learning-prepare'),
      ('Search and screen', LearningView.search, 'learning-search'),
    ]) {
      final card = find.widgetWithText(OutlinedButton, label);
      await Scrollable.ensureVisible(tester.element(card));
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<LearningDashboardPage>(find.byType(LearningDashboardPage))
            .initialView,
        view,
      );
      expect(
        AuthReturnLocation.web(
          Uri.parse('https://pactus.ca/'),
          module: module,
        ).queryParameters['module'],
        module,
      );
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'Home uses full-width banners and keeps the original story available at $width',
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
            skipOffstage: false,
          );
          expect(copy, findsWidgets);
          for (final widget in tester.widgetList<SiteCopyText>(copy)) {
            expect(widget.fallback, entry.value);
          }
        }
        for (final id in ['home-full-width-banner', 'home-learning-banner']) {
          expect(tester.getSize(find.byKey(Key(id))).width, width);
        }
        expect(find.byKey(const Key('home-story-collage')), findsOneWidget);
        final storyTile = find.ancestor(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is SiteCopyText &&
                widget.contentKey == 'preview.project.1.body',
            skipOffstage: false,
          ),
          matching: find.byType(ExpansionTile),
        );
        await Scrollable.ensureVisible(
          tester.element(storyTile),
          alignment: .35,
        );
        await tester.pumpAndSettle();
        await tester.tap(storyTile);
        await tester.pumpAndSettle();
        expect(
          find.text(homeSectionCopy['preview.project.1.body']!),
          findsOneWidget,
        );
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
