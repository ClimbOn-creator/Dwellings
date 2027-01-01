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
        for (final (index, tab) in tabs.indexed) {
          final tile = tester.widget(tab);
          final title = tile is ListTile
              ? tile.title!
              : (tile as ExpansionTile).title;
          final text = title as Text;
          final release = LearningView.navigation[index].releaseDate;
          final isUpcoming =
              release != null && DateTime.now().isBefore(release);
          expect(
            text.style!.color,
            isUpcoming ? PactBrand.slate : Colors.black,
          );
          expect(text.style!.fontWeight, FontWeight.w700);
        }
        await tester.ensureVisible(tabs[1]);
        await tester.tap(tabs[1]);
        await tester.pumpAndSettle();
        expect(
          tester
              .getTopLeft(find.byKey(const Key('learning-reading-surface')))
              .dy,
          tester.getTopLeft(sidebar).dy,
        );
        expect(
          tester.getRect(find.byTooltip('Deal comparison quiz')).right,
          lessThanOrEqualTo(tester.getRect(sidebar).right),
        );
        final finalLesson = find.byKey(
          const ValueKey('learning-subsection-discover-support-team'),
        );
        await tester.ensureVisible(finalLesson);
        await tester.tap(finalLesson);
        await tester.pumpAndSettle();
        expect(find.text('Where would you look?'), findsOneWidget);
        await tester.ensureVisible(tabs.first);
        await tester.tap(tabs.first);
        await tester.pumpAndSettle();
        final topics = ['buying', 'succession', 'transfer'];
        final rowStart = tester
            .getRect(
              find.byKey(const ValueKey('learning-home-gradient-buying')),
            )
            .left;
        final rowEnd = tester
            .getRect(
              find.byKey(const ValueKey('learning-home-gradient-transfer')),
            )
            .right;
        for (final topic in topics) {
          final gradient =
              tester
                      .widget<Container>(
                        find.byKey(ValueKey('learning-home-gradient-$topic')),
                      )
                      .decoration
                  as BoxDecoration;
          final slice = gradient.gradient! as LinearGradient;
          final rect = tester.getRect(
            find.byKey(ValueKey('learning-home-gradient-$topic')),
          );
          expect(slice.colors, PactBrand.learningGradient.colors);
          // The shader endpoints line up in the row, not at each button edge.
          expect(
            rect.left +
                (slice.begin as Alignment).x * rect.width / 2 +
                rect.width / 2,
            closeTo(rowStart, .01),
          );
          expect(
            rect.left +
                (slice.end as Alignment).x * rect.width / 2 +
                rect.width / 2,
            closeTo(rowEnd, .01),
          );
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
