import 'package:dwelling_iq/models/learning_curriculum.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/widgets/learning_lesson_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'learning_profile_test.dart' show MemoryLearningRepository;

void main() {
  for (final width in [390.0, 1200.0]) {
    testWidgets('guided answers and library share saved values at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryLearningRepository();
      final controller = LearningProfileController(repo);
      final lesson = discoverLessons.firstWhere((l) => l.id == 'motivations');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningLessonTemplate(
              track: LearningTrack.buying,
              section: 'discover',
              lesson: lesson,
              controller: controller,
              onNext: () {},
              onResources: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final goal = find.byKey(
        const ValueKey('answer-discover.ownership_goals-independence_control'),
      );
      await tester.ensureVisible(goal);
      await tester.tap(goal);
      await tester.pumpAndSettle();
      expect(
        controller
            .profile(LearningTrack.buying)
            .choices('discover.ownership_goals'),
        ['independence_control'],
      );
      final save = find.widgetWithText(FilledButton, 'Save answers');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        repo.records['account-a-buying']!.choices('discover.ownership_goals'),
        ['independence_control'],
      );
      final profile = find.text('My learning profile');
      await tester.ensureVisible(profile);
      await tester.tap(profile);
      await tester.pumpAndSettle();
      expect(find.text('Question library'), findsOneWidget);
      final libraryGoal = find.descendant(
        of: find.byType(Dialog),
        matching: goal,
      );
      await tester.ensureVisible(libraryGoal);
      expect(tester.widget<FilterChip>(libraryGoal).selected, isTrue);
      await tester.tap(libraryGoal);
      await tester.pumpAndSettle();
      expect(
        controller
            .profile(LearningTrack.buying)
            .choices('discover.ownership_goals'),
        isEmpty,
      );
      final librarySave = find.widgetWithText(FilledButton, 'Save profile');
      await tester.ensureVisible(librarySave);
      await tester.tap(librarySave);
      await tester.pumpAndSettle();
      expect(
        repo.records['account-a-buying']!.choices('discover.ownership_goals'),
        isEmpty,
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(goal);
      expect(tester.widget<FilterChip>(goal).selected, isFalse);
      repo.switchAccount(null);
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(goal).onSelected, isNull);
      expect(controller.profile(LearningTrack.buying).answers, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      await repo.changes.close();
    });
  }
}
