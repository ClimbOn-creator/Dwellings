import 'dart:ui';
import 'package:dwelling_iq/models/discover_question_journey.dart';
import 'package:dwelling_iq/models/learning_curriculum.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/widgets/discover_question_journey.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'learning_profile_test.dart' show MemoryLearningRepository;

class JourneyHarness extends StatefulWidget {
  const JourneyHarness({
    super.key,
    required this.controller,
    required this.initial,
  });
  final LearningProfileController controller;
  final String initial;
  @override
  State<JourneyHarness> createState() => _JourneyHarnessState();
}

class _JourneyHarnessState extends State<JourneyHarness> {
  late String id = widget.initial;
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: DiscoverQuestionJourney(
        controller: widget.controller,
        screenId: id,
        onNavigate: (next) => setState(() => id = next),
        onPrepare: () {},
      ),
    ),
  );
}

void main() {
  test(
    'six stops, 29 question screens, summary and canonical profile identities',
    () {
      expect(discoverStops.length, 6);
      expect(discoverQuestions.length, 30);
      expect(discoverQuestions.map((q) => q.id).toSet().length, 30);
      expect(discoverQuestions.last.kind, DiscoverQuestionKind.summary);
      for (final q in discoverQuestions) {
        expect(discoverStops.any((s) => s.id == q.stopId), isTrue);
        expect(q.article.body, isNotEmpty);
        expect(q.answers.map((a) => a.id).toSet().length, q.answers.length);
        if (q.kind == DiscoverQuestionKind.quickCheck) {
          expect(q.answers.where((a) => a.correct).length, 1);
          expect(q.profileKey, isNull);
        }
        if (q.kind == DiscoverQuestionKind.explore ||
            q.kind == DiscoverQuestionKind.sort)
          expect(q.profileKey, isNull);
      }
      for (final prompt in discoverLessons.expand((l) => l.prompts)) {
        final screen = discoverQuestions.singleWhere(
          (q) => q.profileKey == prompt.id,
        );
        expect(
          screen.answers.map((a) => a.id).toList(),
          prompt.choices.map((a) => a.id).toList(),
        );
        expect(screen.question, prompt.title);
      }
      expect(
        discoverJourneyCopy.values.join(' '),
        isNot(contains('Please confirm:')),
      );
      expect(discoverJourneyCopy.values.join(' '), isNot(contains('200,000')));
      expect(
        discoverJourneyCopy.values.join(' '),
        isNot(contains('Readiness Report')),
      );
    },
  );

  testWidgets('headline pages keep numbered topics inside their articles', (
    tester,
  ) async {
    final repo = MemoryLearningRepository();
    final controller = LearningProfileController(repo);
    await tester.pumpWidget(
      JourneyHarness(controller: controller, initial: 'why-own'),
    );
    await tester.pumpAndSettle();
    final help = find.byKey(const Key('discover-reading-help'));
    final next = find.byKey(const Key('discover-continue'));
    for (final page in discoverPromptPages) {
      final stop = page.stop;
      expect(find.text(page.prompt.title), findsOneWidget);
      for (final other in discoverStopPrompts[stop.id]!.where(
        (p) => p.id != page.prompt.id,
      )) {
        expect(find.text(other.title), findsNothing);
      }
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Quick check'), findsNothing);
      expect(find.text('Show suggested answer'), findsNothing);
      if (page.id == 'why-own') {
        for (final id in ['independence_control', 'flexibility']) {
          final choice = find.byKey(
            ValueKey('discover-choice-discover.ownership_goals-$id'),
          );
          await tester.ensureVisible(choice);
          await tester.tap(choice);
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: choice,
              matching: find.byIcon(Icons.check_box_rounded),
            ),
            findsOneWidget,
          );
        }
        await tester.ensureVisible(help);
      }
      final topics = discoverQuestions.where(
        (topic) =>
            topic.stopId == stop.id &&
            topic.kind != DiscoverQuestionKind.summary,
      );
      for (final topic in topics) {
        expect(find.text(topic.title), findsNothing);
      }
      expect(find.text('Buying a Business'), findsNothing);
      expect(find.text('My learning profile'), findsNothing);
      await tester.tap(help);
      await tester.pumpAndSettle();
      for (final topic in topics) {
        expect(find.text(topic.number), findsOneWidget);
        expect(find.text(topic.title), findsWidgets);
      }
      await tester.tap(find.byKey(const Key('discover-close-article')));
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.text('Continue to Prepare'), findsOneWidget);
    final profile = repo.records['account-a-buying']!;
    expect(profile.answers.keys, ['discover.ownership_goals']);
    expect(profile.choices('discover.ownership_goals'), [
      'independence_control',
      'flexibility',
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    await repo.changes.close();
  });

  for (final width in [390.0, 1300.0]) {
    testWidgets(
      'help opens relevant scrollable reading and returns to question at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = MemoryLearningRepository();
        final controller = LearningProfileController(repo);
        await tester.pumpWidget(
          JourneyHarness(controller: controller, initial: 'ownership-models'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('discover-reading-help')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('discover-article-scroll')),
          findsOneWidget,
        );
        final article = discoverQuestion('ownership-models').article;
        expect(find.text(article.title).hitTestable(), findsOneWidget);
        expect(find.text(article.body), findsOneWidget);
        final overlay = tester.getRect(
          find.byKey(const Key('discover-reading-overlay')),
        );
        expect(overlay.right, greaterThan(width - 30));
        expect(overlay.left, greaterThanOrEqualTo(44));
        expect(overlay.height, greaterThan(950));
        expect(overlay.width, greaterThan(width > 600 ? 800 : 300));
        expect(
          find.byKey(const Key('discover-original-article')),
          findsNothing,
        );
        final reading = find.byKey(const Key('discover-article-scroll'));
        await tester.drag(reading, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('discover-close-article')), findsOneWidget);
        await tester.tapAt(Offset(overlay.left / 2, 350));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('discover-article-scroll')), findsNothing);
        expect(
          find.text('Which ownership models would you be open to exploring?'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        await repo.changes.close();
      },
    );
  }

  testWidgets(
    'hover previews without saving; tap saves the same canonical answer; quick checks stay separate',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryLearningRepository();
      final c = LearningProfileController(repo);
      await tester.pumpWidget(
        JourneyHarness(controller: c, initial: 'ownership-models'),
      );
      await tester.pumpAndSettle();
      final answer = find.byKey(
        const ValueKey('discover-answer-ownership-models-semi_absentee'),
      );
      final next = find.byKey(const Key('discover-continue'));
      final back = find.widgetWithText(OutlinedButton, 'Back');
      final nextPosition = tester.getRect(next);
      final backPosition = tester.getRect(back);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(1, 1));
      await mouse.moveTo(tester.getCenter(answer));
      await tester.pumpAndSettle();
      expect(
        find.text(discoverQuestion('ownership-models').answers[2].explanation),
        findsOneWidget,
      );
      expect(tester.getRect(next), nextPosition);
      expect(tester.getRect(back), backPosition);
      expect(c.profile(LearningTrack.buying).answers, isEmpty);
      await tester.tap(answer);
      await tester.pumpAndSettle();
      expect(
        c.profile(LearningTrack.buying).choices('discover.ownership_models'),
        ['semi_absentee'],
      );
      expect(tester.getRect(next), nextPosition);
      expect(tester.getRect(back), backPosition);
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('discover-continue')));
      await tester.tap(find.byKey(const Key('discover-continue')));
      await tester.pumpAndSettle();
      expect(
        repo.records['account-a-buying']!.choices('discover.ownership_models'),
        ['semi_absentee'],
      );
      expect(
        find.text('True or false: absentee ownership means passive income.'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('discover-answer-absentee-passive-false')),
      );
      await tester.pumpAndSettle();
      expect(find.text('That’s right'), findsOneWidget);
      expect(c.profile(LearningTrack.buying).answers.keys, [
        'discover.ownership_models',
      ]);
      await mouse.removePointer();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
      await repo.changes.close();
    },
  );

  testWidgets(
    'sorting and article exploration never write Buyer Profile answers',
    (tester) async {
      final repo = MemoryLearningRepository();
      final c = LearningProfileController(repo);
      await tester.pumpWidget(
        JourneyHarness(controller: c, initial: 'what-you-inherit'),
      );
      await tester.pumpAndSettle();
      final strength = find.byKey(
        const ValueKey('discover-sort-an-established-customer-base-strength'),
      );
      await tester.ensureVisible(strength);
      await tester.tap(strength);
      await tester.pumpAndSettle();
      expect(find.text('That’s right'), findsOneWidget);
      expect(c.profile(LearningTrack.buying).answers, isEmpty);
      repo.switchAccount('account-b');
      await tester.pumpAndSettle();
      expect(find.text('That’s right'), findsNothing);
      expect(c.profile(LearningTrack.buying).answers, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
      await repo.changes.close();
    },
  );

  testWidgets(
    'profile choices stay structured while legacy written responses remain saved',
    (tester) async {
      final repo = MemoryLearningRepository();
      repo.records['account-a-buying'] = LearningProfile(
        answers: {
          'discover.personal_limits': {'value': 'No relocation'},
        },
      );
      final c = LearningProfileController(repo);
      await tester.pumpWidget(
        JourneyHarness(controller: c, initial: 'limits-future'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      final choice = find.byKey(
        const ValueKey(
          'discover-choice-discover.personal_limit_choices-relocation',
        ),
      );
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('discover-continue')));
      await tester.pumpAndSettle();
      final saved = repo.records['account-a-buying']!;
      expect(saved.note('discover.personal_limits'), 'No relocation');
      expect(saved.choices('discover.personal_limit_choices'), ['relocation']);
      await tester.tap(find.byTooltip('My learning profile'));
      await tester.pumpAndSettle();
      final review = find.byKey(const Key('buyer-report-edit-responses'));
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();
      final edit = find.byKey(
        const ValueKey('discover-summary-discover.personal_limit_choices'),
      );
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: choice,
          matching: find.byIcon(Icons.check_box_rounded),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
      await repo.changes.close();
    },
  );
  testWidgets(
    'selection limit is explained and a failed save keeps the current question and draft',
    (tester) async {
      final repo = MemoryLearningRepository();
      final c = LearningProfileController(repo);
      await tester.pumpWidget(
        JourneyHarness(controller: c, initial: 'life-priorities'),
      );
      await tester.pumpAndSettle();
      for (final id in [
        'financial_security',
        'quality_of_life',
        'decision_freedom',
        'purpose_fulfilment',
      ]) {
        final option = find.byKey(
          ValueKey('discover-answer-life-priorities-$id'),
        );
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
      }
      expect(
        c
            .profile(LearningTrack.buying)
            .choices('discover.life_priorities')
            .length,
        3,
      );
      expect(
        find.text('You have chosen 3. Remove one before adding another.'),
        findsOneWidget,
      );
      repo.failSave = true;
      final next = find.byKey(const Key('discover-continue'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'What would you like business ownership to bring to your life?',
        ),
        findsOneWidget,
      );
      expect(c.dirty(LearningTrack.buying), isTrue);
      expect(repo.records, isEmpty);
      repo.failSave = false;
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'What best describes your interest in buying a business today?',
        ),
        findsOneWidget,
      );
      expect(
        repo.records['account-a-buying']!
            .choices('discover.life_priorities')
            .length,
        3,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
      await repo.changes.close();
    },
  );
  for (final width in [390.0, 1300.0]) {
    testWidgets('all document screens render without overflow at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryLearningRepository();
      final c = LearningProfileController(repo);
      for (final id in [
        ...discoverQuestions.map((q) => q.id),
        ...discoverPromptPages.map((page) => page.id),
        'three-year-picture',
      ]) {
        await tester.pumpWidget(
          JourneyHarness(key: ValueKey(id), controller: c, initial: id),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('discover-continue')),
          findsOneWidget,
          reason: id,
        );
        if (discoverPromptPageById[id]?.prompt.id ==
            'discover.ownership_models') {
          final first = tester.getRect(
            find.byKey(
              const ValueKey(
                'discover-choice-discover.ownership_models-owner_operator',
              ),
            ),
          );
          final second = tester.getRect(
            find.byKey(
              const ValueKey(
                'discover-choice-discover.ownership_models-owner_manager',
              ),
            ),
          );
          if (width < 560) {
            expect(second.left, first.left);
            expect(second.top, greaterThan(first.bottom));
          } else {
            expect(second.top, first.top);
            expect(second.left, greaterThan(first.right));
          }
        }
        expect(tester.takeException(), isNull, reason: id);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      c.dispose();
      await repo.changes.close();
    });
  }
}
