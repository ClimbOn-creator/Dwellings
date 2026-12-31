import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/widgets/learning_track_lesson.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'learning_profile_test.dart' show MemoryLearningRepository;

void main() {
  const profile = LearningProfile(
    answers: {
      'discover.personal_limits': {'value': 'No weekend shifts'},
      'prepare.industry-shortlist': {'value': 'Plumbing and HVAC'},
      'prepare.price-range': {
        'value': ['250k-to-499k'],
      },
      'search.fit-and-limits': {'value': 'No owner-dependent client list'},
      'prepare.cleaning-risk': {
        'value': ['renewal'],
      },
    },
  );
  for (final (stage, title, writtenResponse, coverage) in const [
    ('discover', 'Your ownership brief', 'No weekend shifts', [0.0, .2, 0.0]),
    (
      'prepare',
      'Your Buyer Blueprint',
      'Plumbing and HVAC',
      [1 / 6, 1 / 3, 0.0],
    ),
    (
      'search',
      'Your search brief',
      'No owner-dependent client list',
      [0.0, .5, 0.0],
    ),
  ]) {
    testWidgets(
      '$stage report summarizes only that stage’s private responses',
      (tester) async {
        final repo = MemoryLearningRepository()
          ..records['account-a-buying'] = profile;
        final controller = LearningProfileController(repo);
        addTearDown(controller.dispose);
        addTearDown(repo.changes.close);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LearningTrackLesson(
                track: LearningTrack.buying,
                section: stage,
                videoOnLeft: false,
                profileController: controller,
                questionDriven: true,
                questionId: 'summary',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final report = find.byKey(const Key('buyer-learning-report'));
        expect(
          find.descendant(of: report, matching: find.text(title)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: report, matching: find.text(writtenResponse)),
          findsOneWidget,
        );
        final bars = tester.widgetList<LinearProgressIndicator>(
          find.descendant(
            of: report,
            matching: find.byType(LinearProgressIndicator),
          ),
        );
        expect(bars.map((bar) => bar.value), coverage);
        for (final other in [
          'No weekend shifts',
          'Plumbing and HVAC',
          'No owner-dependent client list',
        ].where((response) => response != writtenResponse)) {
          expect(
            find.descendant(of: report, matching: find.text(other)),
            findsNothing,
          );
        }
        final priceBands = find.byKey(const Key('buyer-report-price-bands'));
        expect(priceBands, stage == 'prepare' ? findsOneWidget : findsNothing);
        if (stage == 'prepare') {
          final selectedBand = find.descendant(
            of: priceBands,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics && widget.properties.selected == true,
            ),
          );
          expect(
            find.descendant(
              of: selectedBand,
              matching: find.text(r'$250,000 to $499,999'),
            ),
            findsOneWidget,
          );
        }
        expect(find.text('renewal'), findsNothing);

        repo.switchAccount('account-b');
        await tester.pumpAndSettle();
        expect(find.text(writtenResponse), findsNothing);
        expect(
          find.descendant(
            of: report,
            matching: find.byType(LinearProgressIndicator),
          ),
          findsNothing,
        );
      },
    );
  }
}
