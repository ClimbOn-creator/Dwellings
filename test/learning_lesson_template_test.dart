import 'package:dwelling_iq/widgets/learning_question_bubble.dart';
import 'package:dwelling_iq/widgets/learning_reading_passage.dart';
import 'package:dwelling_iq/models/learning_curriculum.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/widgets/learning_lesson_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'learning_profile_test.dart' show MemoryLearningRepository;

void main() {
  test(
    'reading passages preserve published wording, numbers, punctuation and links',
    () {
      const value =
          'A 1.5 million example. Read https://example.com/a?b=1. Next step!\n\nKeep every word, even without punctuation';
      for (final count in [1, 2, 4, 8]) {
        expect(LearningReadingPassage.divide(value, count).join(), value);
      }
      expect(LearningReadingPassage.divide('', 4).join(), '');
    },
  );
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
      expect(
        tester
            .widget<Material>(find.byKey(const Key('learning-reading-surface')))
            .color,
        Colors.white,
      );
      final bubbles = tester.widgetList<LearningQuestionBubble>(
        find.byType(LearningQuestionBubble),
      );
      expect(bubbles.map((b) => b.variant).toSet(), {0, 1, 2});
      expect(find.text('Make it yours'), findsNothing);
      final firstPassage = find.byKey(
        const ValueKey('learning-passage-discover.motivations-0'),
      );
      final firstBubble = find.byKey(
        const ValueKey('learning-question-bubble-discover.ownership_goals'),
      );
      final secondPassage = find.byKey(
        const ValueKey('learning-passage-discover.motivations-2'),
      );
      expect(
        tester.getTopLeft(firstPassage).dy,
        lessThan(tester.getTopLeft(firstBubble).dy),
      );
      expect(
        tester.getTopLeft(secondPassage).dy,
        greaterThan(tester.getBottomLeft(firstBubble).dy),
      );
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
