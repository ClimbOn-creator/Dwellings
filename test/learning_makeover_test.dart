import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';
import 'package:dwelling_iq/widgets/site_copy_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final height in [500.0, 1000.0, 1400.0]) {
    testWidgets(
      'Learning sidebar fills the height and stays usable at $height',
      (tester) async {
        tester.view.physicalSize = Size(1440, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: LearningDashboardWorkspace()),
        );
        await tester.pumpAndSettle();
        final sidebar = find.byKey(const Key('learning-sidebar'));
        final background =
            tester.widget<Container>(sidebar).decoration as BoxDecoration;
        expect(background.gradient, PactBrand.learningGradient);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is SiteCopyText &&
                w.contentKey == 'dashboard.header.learning',
          ),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is SiteCopyText && w.contentKey == 'learning.nav.workspace',
          ),
          findsNothing,
        );
        final tabs = [
          for (final tab in LearningView.navigation)
            find.byKey(ValueKey('learning-sidebar-${tab.name}')),
        ];
        final centres = [for (final tab in tabs) tester.getCenter(tab).dy];
        final spacing = centres[1] - centres[0];
        for (var i = 1; i < centres.length; i++)
          expect(centres[i] - centres[i - 1], closeTo(spacing, .1));
        for (final tab in tabs) {
          final tile = tester.widget<ListTile>(tab);
          final text = tile.title as Text;
          expect(text.style!.color, Colors.black);
          expect(text.style!.fontWeight, FontWeight.w700);
        }
        if (height >= 1000) {
          expect(
            tester.getRect(tabs.last).bottom,
            closeTo(tester.getRect(sidebar).bottom - 16, .1),
          );
        }
        for (final topic in ['buying', 'succession', 'transfer']) {
          final gradient =
              tester
                      .widget<Container>(
                        find.byKey(ValueKey('learning-home-gradient-$topic')),
                      )
                      .decoration
                  as BoxDecoration;
          expect(gradient.gradient, background.gradient);
        }
        await tester.ensureVisible(tabs.last);
        await tester.tap(tabs.last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
