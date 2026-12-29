import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'package:dwelling_iq/widgets/home_pitch_story.dart';
import 'package:dwelling_iq/widgets/site_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'Home-only pitch figures remain readable and enlarge at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: AcquisitionSupportPage()),
        );
        await tester.pumpAndSettle();
        expect(find.byType(HomePitchStory), findsOneWidget);
        expect(find.text('What’s next'), findsNothing);
        expect(find.text('Financial Projections'), findsNothing);
        for (final id in [
          'image.home.pitch.guided_path',
          'image.home.pitch.learning',
        ]) {
          expect(
            find.byWidgetPredicate(
              (widget) => widget is SiteImage && widget.contentKey == id,
            ),
            findsOneWidget,
          );
        }
        final figure = find.byKey(const ValueKey('home-guided-path-image'));
        await Scrollable.ensureVisible(tester.element(figure), alignment: .2);
        await tester.pumpAndSettle();
        await tester.tap(figure);
        await tester.pumpAndSettle();
        expect(find.byType(InteractiveViewer), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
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
        expect(find.byType(HomePitchStory), findsNothing);
        expect(find.text('What’s next'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
