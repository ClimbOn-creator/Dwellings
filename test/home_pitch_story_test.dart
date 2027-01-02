import 'package:dwelling_iq/models/about_story_content.dart';
import 'package:dwelling_iq/models/home_section_copy.dart';
import 'package:dwelling_iq/models/home_story_photo.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'package:dwelling_iq/services/site_copy_catalog.dart';
import 'package:dwelling_iq/widgets/home_pitch_story.dart';
import 'package:dwelling_iq/widgets/site_copy_text.dart';
import 'package:dwelling_iq/widgets/site_image.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';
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
        if (entry.value.isNotEmpty) {
          expect(siteCopyIdsByDefault[entry.value], entry.key);
        }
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
      'Home shows free offerings, seven photos, and its gradient footer at $width',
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
        final offerings = find.byKey(const Key('home-free-offerings'));
        final bubbles = find.descendant(
          of: offerings,
          matching: find.byType(OutlinedButton),
        );
        expect(bubbles, findsNWidgets(7));
        expect(
          find.descendant(of: offerings, matching: find.byType(Icon)),
          findsNothing,
        );
        expect(find.text('For free'), findsOneWidget);

        final collage = find.byKey(const Key('home-story-collage'));
        final story = find.byKey(const Key('home-story-copy'));
        final photos = find.descendant(
          of: collage,
          matching: find.byType(SiteImage),
        );
        expect(photos, findsNWidgets(7));
        expect(
          find.descendant(of: collage, matching: find.byType(Transform)),
          findsNWidgets(7),
        );
        expect(
          tester.widgetList<SiteImage>(photos).map((photo) => photo.contentKey),
          contains('image.about.workshop'),
        );
        if (width >= 900) {
          expect(
            tester.getTopRight(collage).dx,
            lessThan(tester.getTopLeft(story).dx),
          );
          expect(
            tester.getSize(story).width,
            greaterThan(tester.getSize(collage).width),
          );
        }
        expect(
          tester.getSize(collage).height,
          greaterThan(tester.getSize(collage).width),
        );
        expect(
          find.text(homeSectionCopy['preview.project.1.body']!),
          findsOneWidget,
        );
        expect(
          find.text('1% of profits for Water Conservation.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('preview-close-section')), findsNothing);
        for (final i in [0, 2, 3, 4, 5]) {
          expect(find.byKey(ValueKey('about-section-$i-copy')), findsNothing);
        }
        final pledge = find.byKey(const Key('home-water-pledge'));
        final footer = find.byKey(const Key('public-site-footer'));
        LinearGradient gradient(Finder section) =>
            (tester.widget<Container>(section).decoration as BoxDecoration)
                    .gradient!
                as LinearGradient;
        expect(
          gradient(footer).colors,
          containsAllInOrder([
            PactBrand.mint,
            PactBrand.coral,
            PactBrand.lilac,
          ]),
        );
        final homeGradient = find.byKey(const Key('home-content-gradient'));
        final background =
            tester.widget<DecoratedBox>(homeGradient).decoration
                as BoxDecoration;
        final homeColors = (background.gradient as LinearGradient).colors;
        expect(homeColors.last, gradient(footer).colors.first);
        expect(
          homeColors,
          containsAll([
            PactBrand.blueWash,
            PactBrand.mint,
            PactBrand.coral,
            PactBrand.lilac,
          ]),
        );
        expect(
          tester.getRect(footer).top,
          closeTo(tester.getRect(pledge).bottom, .01),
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

  test('extra offering text supports labels and safe links', () {
    final bubbles = parseHomeExtraOfferings(
      'Free templates\nLocal guides | https://pactus.ca/?module=resources',
    );
    expect(bubbles.first.label, 'Free templates');
    expect(bubbles.first.url, isNull);
    expect(bubbles.last.url?.host, 'pactus.ca');
    expect(
      () => parseHomeExtraOfferings('Unsafe | javascript:example'),
      throwsFormatException,
    );
  });

  test('saved collage changes preserve original photo slots and removals', () {
    final photos = [...HomeStoryPhoto.defaults]..removeAt(3);
    photos[0] = photos[0].move(const Offset(.08, .12)).resize(.64);
    photos.add(
      const HomeStoryPhoto(
        'photo-new',
        Rect.fromLTWH(.1, 1.4, .4, .3),
        0,
        upload: 'https://example.test/upload.jpg',
      ),
    );
    final saved = HomeStoryPhoto.fromPublished(HomeStoryPhoto.encode(photos));
    expect(saved.first.contentKey, 'image.about.workshop');
    expect(saved.first.rect.left, closeTo(.132, .00001));
    expect(saved.first.rect.width, .64);
    expect(saved.map((photo) => photo.id), isNot(contains('3')));
    expect(saved.last.contentKey, 'image.home.story.upload.photo-new');
    expect(saved.last.upload, 'https://example.test/upload.jpg');
    expect(HomeStoryPhoto.fromPublished('[]'), isEmpty);
    expect(
      HomeStoryPhoto.fromPublished('invalid JSON'),
      HomeStoryPhoto.defaults,
    );
  });
}
