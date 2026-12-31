import 'package:dwelling_iq/widgets/site_copy_text.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'package:dwelling_iq/services/app_tunnel.dart';
import 'package:dwelling_iq/services/pika_visibility.dart';
import 'package:dwelling_iq/widgets/app_display_scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTunnelController.select(AppTunnel.landing);
  });

  testWidgets(
    'Home includes the complete company story without separate public pages',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AcquisitionSupportPage()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DesignPreviewPage), findsOneWidget);
      expect(find.text('A shared purpose.'), findsOneWidget);
      for (final key in [
        'about.story.purpose.body',
        'about.story.pledge.body',
        'about.story.team.0.name',
        'footer.page.approach.intro',
      ]) {
        expect(
          find.byWidgetPredicate(
            (w) => w is SiteCopyText && w.contentKey == key,
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Moose'), findsOneWidget);
      expect(find.text('Karl'), findsOneWidget);
      expect(find.text('Potato'), findsOneWidget);
      expect(pikaAllowedOnPage('design-preview'), isFalse);
      expect(find.byKey(const Key('pebble_page_help')), findsNothing);
      expect(find.byType(AcquisitionSupportPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final width in [390.0, 851.0, 1440.0]) {
    testWidgets('Home logo shrinks without overlapping navigation at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: AcquisitionSupportPage()),
      );
      await tester.pumpAndSettle();
      final logo = find.byKey(const Key('home-scrolling-logo'));
      final navigation = find.byKey(const Key('affinity-navigation-bar'));
      final initial = tester.getSize(logo).width;
      final initialLeft = tester.getTopLeft(logo).dx;
      expect(
        tester.getRect(logo).right,
        lessThan(tester.getRect(navigation).left),
      );
      final photo = find.byKey(const ValueKey('landing-photo-0'));
      await Scrollable.ensureVisible(tester.element(photo), alignment: .3);
      await tester.pumpAndSettle();
      expect(tester.getSize(logo).width, lessThan(initial));
      expect(tester.getTopLeft(logo).dx, lessThan(initialLeft));
      if (width >= 600) {
        expect(
          tester.getRect(logo).right,
          lessThanOrEqualTo(tester.getRect(photo).left),
        );
      }
      final copy = tester.widget<Text>(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) =>
                w is SiteCopyText && w.contentKey == 'about.story.purpose.body',
          ),
          matching: find.byType(Text),
        ),
      );
      expect(copy.style!.fontSize, 21);
      expect(copy.style!.color, const Color(0xFF101010));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'preview motion is always on despite the platform motion flag, with no controls',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: AppDisplayScale(child: child!),
          ),
          home: const DesignPreviewPage(),
        ),
      );
      double titleOpacity() => tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.text('A shared purpose.'),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      expect(titleOpacity(), 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final firstFrame = titleOpacity();
      expect(firstFrame, greaterThan(0));
      expect(firstFrame, lessThan(1));
      await tester.pump(const Duration(milliseconds: 250));
      expect(titleOpacity(), greaterThan(firstFrame));
      expect(titleOpacity(), lessThan(1));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('preview-toggle-motion')), findsNothing);
      expect(find.byKey(const Key('preview-replay-motion')), findsNothing);
      expect(find.text('Pause motion'), findsNothing);
      expect(find.text('Play motion'), findsNothing);
      expect(find.text('Replay animations'), findsNothing);
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(find.text('A shared purpose.')),
        ),
        isFalse,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Home photos stay non-interactive and workspace CTA opens the pill picker',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: AcquisitionSupportPage()),
      );
      await tester.pumpAndSettle();
      final photo = find.byKey(const ValueKey('landing-photo-0'));
      await Scrollable.ensureVisible(tester.element(photo), alignment: .3);
      await tester.pumpAndSettle();
      await tester.tap(photo);
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(tester.widget<InkWell>(photo).onTap, isNull);
      final action = find.text('Find your workspace');
      await Scrollable.ensureVisible(tester.element(action), alignment: .4);
      await tester.pumpAndSettle();
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('dashboard-navigation-panel')),
        findsOneWidget,
      );
      expect(find.byType(DesignPreviewPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final width in [390.0, 851.0, 1440.0, 1441.0]) {
    testWidgets('preview scrolls through gallery without overflow at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: width != 1441),
            child: AppDisplayScale(child: child!),
          ),
          home: const DesignPreviewPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('What’s next'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is SiteCopyText && w.contentKey == 'preview.gallery.title',
        ),
        findsNothing,
      );
      for (var i = 0; i < 7; i++) {
        final media = find.byKey(ValueKey('about-section-$i-media'));
        final copy = find.byKey(ValueKey('about-section-$i-copy'));
        if (width >= 1440) {
          expect(
            tester.getTopLeft(media).dx < tester.getTopLeft(copy).dx,
            i.isEven,
          );
        } else if (width == 390) {
          expect(
            tester.getBottomLeft(media).dy,
            lessThan(tester.getTopLeft(copy).dy),
          );
        }
      }
      final scroll = tester
          .widget<SingleChildScrollView>(
            find.byType(SingleChildScrollView).first,
          )
          .controller!;
      for (
        var offset = 0.0;
        offset < scroll.position.maxScrollExtent;
        offset += 650
      ) {
        scroll.jumpTo(offset);
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      if (width == 1441) {
        await Scrollable.ensureVisible(
          tester.element(find.text('What’s next')),
          alignment: .3,
        );
        await tester.pumpAndSettle();
        expect(find.text('What’s next').last.hitTestable(), findsOneWidget);
      }
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Back to top').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Back to top'));
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
