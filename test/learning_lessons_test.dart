import 'package:dwelling_iq/models/buyer_question_journey.dart';
import 'package:dwelling_iq/models/discover_question_journey.dart';
import 'package:dwelling_iq/widgets/site_copy_text.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/widgets/learning_track_lesson.dart';
import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime _afterRollout() => DateTime(2027, 1, 26);
DateTime _beforeRollout() => DateTime(2026, 12, 30);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'Teaching stages show reusable lessons and subsections at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(
            home: LearningDashboardWorkspace(
              initialView: LearningView.discover,
              now: _afterRollout,
            ),
          ),
        );
        await tester.pumpAndSettle();
        const pages = LearningView.teaching;
        expect(pages.length, 7);
        for (var i = 0; i < pages.length; i++) {
          if (i > 0) {
            final tab = find.text(pages[i].label);
            await tester.ensureVisible(tab);
            await tester.tap(tab);
            await tester.pumpAndSettle();
          }
          final layout = find.byType(LearningTrackLesson);
          expect(layout, findsOneWidget);
          final stage = buyerStageFor(pages[i].name);
          final questionTitle =
              stage?.groups.first.questions.first.question ??
              (i == 0 ? discoverPromptPages.first.prompt.title : null);
          if (questionTitle != null) {
            expect(
              find.descendant(of: layout, matching: find.text(questionTitle)),
              findsOneWidget,
            );
            expect(
              find.byKey(const Key('discover-reading-help')),
              findsOneWidget,
            );
            expect(find.byKey(const Key('discover-continue')), findsOneWidget);
          } else {
            expect(
              find.text(
                learningTrackCopy['learning.track.buying.${pages[i].name}.body']!,
              ),
              findsOneWidget,
            );
            expect(find.text('Your next step'), findsOneWidget);
            expect(find.text('Save answers'), findsOneWidget);
          }
          expect(
            questionTitle != null
                ? find.byTooltip('My learning profile')
                : find.text('My learning profile'),
            findsOneWidget,
          );
          if (width < 900) {
            expect(
              find.byType(DropdownButtonFormField<String>),
              findsOneWidget,
            );
          } else {
            expect(
              find.byKey(ValueKey('learning-sidebar-${pages[i].name}')),
              findsOneWidget,
            );
          }
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
  testWidgets('Buyer journeys continue to the next teaching stage', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: LearningDashboardWorkspace(
          initialView: LearningView.prepare,
          now: _beforeRollout,
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final stage in [prepareQuestionStage, searchQuestionStage]) {
      expect(
        find.text(stage.groups.first.questions.first.question),
        findsOneWidget,
      );
      expect(
        find.byKey(
          ValueKey('learning-subsection-${stage.id}-${stage.groups.first.id}'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('My learning profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(stage.continueLabel));
      await tester.pumpAndSettle();
    }
    expect(find.byType(LearningTrackLesson), findsNothing);
    expect(find.text('Coming soon · Monday, January 4, 2027'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (stage, day) in const [
    (LearningView.evaluate, 4),
    (LearningView.validate, 11),
    (LearningView.acquire, 18),
    (LearningView.manageAndGrow, 25),
  ]) {
    testWidgets('${stage.label} opens on its scheduled Monday', (tester) async {
      var now = DateTime(2027, 1, day - 1, 23, 59, 59);
      expect(stage.releaseDate, DateTime(2027, 1, day));
      expect(stage.releaseDate!.weekday, DateTime.monday);
      await tester.pumpWidget(
        MaterialApp(
          home: LearningDashboardWorkspace(initialView: stage, now: () => now),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LearningTrackLesson), findsNothing);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(
        find.text('Coming soon · Monday, January $day, 2027'),
        findsOneWidget,
      );

      now = stage.releaseDate!;
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('learning-coming-soon')), findsNothing);
      expect(
        tester
            .widget<LearningTrackLesson>(find.byType(LearningTrackLesson))
            .section,
        stage.name,
      );
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });
  }

  for (final track in LearningTrack.values) {
    testWidgets(
      'Discover uses the brand gradient and bold black text for ${track.name}',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LearningTrackLesson(
                track: track,
                section: 'discover',
                videoOnLeft: false,
              ),
            ),
          ),
        );
        for (final pane in ['learning-video-pane', 'learning-text-pane']) {
          final decoration =
              tester.widget<Container>(find.byKey(ValueKey(pane))).decoration
                  as BoxDecoration;
          expect(decoration.gradient, PactBrand.learningGradient);
        }
        final copies = tester.widgetList<SiteCopyText>(
          find.descendant(
            of: find.byType(LearningTrackLesson),
            matching: find.byType(SiteCopyText),
          ),
        );
        for (final copy in copies) {
          expect(copy.style!.color, Colors.black);
          expect(copy.style!.fontWeight, FontWeight.w700);
        }
        expect(
          find.text(
            learningTrackCopy['learning.track.${track.name}.discover.body']!,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('switching tracks updates every section and survives remounting', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> open(LearningView view) async {
      await tester.ensureVisible(find.text(view.label));
      await tester.tap(find.text(view.label));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      const MaterialApp(home: LearningDashboardWorkspace(now: _afterRollout)),
    );
    await tester.pumpAndSettle();
    for (final track in LearningTrack.values) {
      await tester.tap(
        find.byKey(ValueKey('learning-home-topic-${track.name}')),
      );
      await tester.pumpAndSettle();
      for (final section in LearningView.teaching) {
        await open(section);
        expect(
          tester
              .widget<LearningTrackLesson>(find.byType(LearningTrackLesson))
              .track,
          track,
        );
        if (track == LearningTrack.buying &&
            (section == LearningView.discover ||
                buyerStageFor(section.name) != null)) {
          expect(
            find.byKey(const Key('discover-reading-help')),
            findsOneWidget,
          );
        } else {
          expect(
            find.text(
              learningTrackCopy['learning.track.${track.name}.${section.name}.body']!,
            ),
            findsOneWidget,
          );
        }
      }
      await open(LearningView.home);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      const MaterialApp(
        home: LearningDashboardWorkspace(initialView: LearningView.discover),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<LearningTrackLesson>(find.byType(LearningTrackLesson))
          .track,
      LearningTrack.transfer,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
