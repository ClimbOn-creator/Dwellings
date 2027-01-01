import 'package:dwelling_iq/models/discover_question_journey.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'learning_profile_test.dart' show MemoryLearningRepository;

void main() {
  for (final width in [1000.0, 1440.0]) {
    testWidgets(
      'sidebar resizes within limits and navigates while collapsed at $width',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = MemoryLearningRepository();
        await tester.pumpWidget(
          MaterialApp(
            home: LearningDashboardWorkspace(
              initialView: LearningView.discover,
              profileRepository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final sidebar = find.byKey(const Key('learning-sidebar'));
        final edge = find.byKey(const Key('learning-sidebar-resize'));
        final reading = find.byKey(const Key('learning-reading-surface'));
        expect(tester.getSize(sidebar).width, 232);
        await tester.drag(edge, const Offset(90, 0));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebar).width, greaterThan(280));
        await tester.drag(edge, const Offset(1000, 0));
        await tester.pumpAndSettle();
        final expandedWidth = tester.getSize(sidebar).width;
        expect(expandedWidth, lessThanOrEqualTo(360));
        expect(expandedWidth, lessThanOrEqualTo(width * .32));
        final expandedReading = tester.getSize(reading).width;
        final selected = tester.widget<ListTile>(
          find.byKey(const ValueKey('learning-subsection-discover-why-own')),
        );
        expect(selected.selected, isTrue);
        expect(selected.selectedTileColor, const Color(0xFFD6D7DA));
        await tester.tap(find.byKey(const Key('learning-sidebar-collapse')));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebar).width, 72);
        expect(tester.getSize(reading).width, greaterThan(expandedReading));
        await tester.tap(find.byTooltip('Discover'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Why own a business?').last);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: reading,
            matching: find.text(discoverPromptPages.first.prompt.title),
          ),
          findsOneWidget,
        );
        expect(tester.getSize(sidebar).width, 72);
        await tester.tap(find.byKey(const Key('learning-sidebar-expand')));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebar).width, expandedWidth);
        await tester.drag(edge, const Offset(-800, 0));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebar).width, 72);
        await tester.drag(edge, const Offset(180, 0));
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebar).width, greaterThanOrEqualTo(216));
        expect(tester.getSize(sidebar).width, lessThanOrEqualTo(360));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await repo.changes.close();
      },
    );
  }
}
