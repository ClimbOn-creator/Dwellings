import 'package:dwelling_iq/models/buyer_question_journey.dart';
import 'package:dwelling_iq/models/discover_question_journey.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/services/site_copy_catalog.dart';
import 'package:dwelling_iq/widgets/learning_track_lesson.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'learning_profile_test.dart' show MemoryLearningRepository;

void main() {
  for (final stage in [prepareQuestionStage, searchQuestionStage]) {
    testWidgets('${stage.id} Help opens at every question’s guide section', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 840));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final controller = LearningProfileController(MemoryLearningRepository());
      addTearDown(controller.dispose);
      final questions = stage.questions.where(
        (question) => question.kind != DiscoverQuestionKind.summary,
      );
      expect(questions.length, lessThanOrEqualTo(30));
      expect(stage.questionById.length, stage.questions.length);
      expect(
        stage.article.map((section) => section.id).toSet().length,
        stage.article.length,
      );
      for (final question in questions) {
        final reading = stage.article.singleWhere(
          (section) => section.id == question.articleId,
        );
        expect(reading.body, isNotEmpty);
        expect(siteCopyCatalog[question.questionCopyKey], question.question);
        if (question.kind == DiscoverQuestionKind.quickCheck) {
          expect(
            question.answers.where((answer) => answer.correct),
            hasLength(1),
          );
        }
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LearningTrackLesson(
                track: LearningTrack.buying,
                section: stage.id,
                videoOnLeft: false,
                profileController: controller,
                questionDriven: true,
                questionId: question.id,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(question.question), findsOneWidget);
        await tester.tap(find.byKey(const Key('discover-reading-help')));
        await tester.pumpAndSettle();
        final viewport = find.byKey(const Key('discover-article-scroll'));
        final anchor = find.byKey(
          ValueKey('buyer-article-section-${reading.id}'),
        );
        expect(
          find.descendant(of: anchor, matching: find.text(reading.title)),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(anchor).dy,
          closeTo(tester.getTopLeft(viewport).dy, 1),
        );
        await tester.drag(viewport, const Offset(0, 200));
        await tester.pumpAndSettle();
        expect(
          tester.widget<CustomScrollView>(viewport).controller!.offset,
          lessThan(0),
        );
        await tester.tap(find.byKey(const Key('discover-close-article')));
        await tester.pumpAndSettle();
        expect(find.text(question.question), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets(
    'planning notes save privately and practice answers stay transient',
    (tester) async {
      final repo = MemoryLearningRepository();
      final controller = LearningProfileController(repo);
      addTearDown(controller.dispose);
      var questionId = 'industry-shortlist';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => LearningTrackLesson(
                track: LearningTrack.buying,
                section: 'prepare',
                videoOnLeft: false,
                profileController: controller,
                questionDriven: true,
                questionId: questionId,
                onQuestionChanged: (id) => setState(() => questionId = id),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const note = 'Plumbing and HVAC. I have led dispatch teams.';
      await tester.enterText(find.byType(TextFormField), note);
      await tester.tap(find.byKey(const Key('discover-continue')));
      await tester.pumpAndSettle();
      const choice = ValueKey('discover-answer-culture-fit-decision-example');
      await tester.ensureVisible(find.byKey(choice));
      await tester.tap(find.byKey(choice));
      await tester.pumpAndSettle();
      expect(find.text('That’s right'), findsOneWidget);
      await tester.tap(find.byKey(const Key('discover-continue')));
      await tester.pumpAndSettle();
      final saved = repo.records['account-a-buying']!;
      expect(saved.note('prepare.industry-shortlist'), note);
      expect(saved.answers.keys, ['prepare.industry-shortlist']);
    },
  );
}
