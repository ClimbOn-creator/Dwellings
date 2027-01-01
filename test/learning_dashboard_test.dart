import 'package:dwelling_iq/services/site_copy_catalog.dart';
import 'package:dwelling_iq/widgets/site_copy_text.dart';
import 'package:dwelling_iq/widgets/learning_start_search.dart';
import 'package:dwelling_iq/widgets/acquisition_journey_panel.dart';
import 'package:dwelling_iq/models/learning_journey.dart';
import 'package:dwelling_iq/screens/member_overview_page.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/services/learning_service.dart';
import 'package:dwelling_iq/services/app_tunnel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTunnelController.select(AppTunnel.learning);
  });
  testWidgets(
    'moved Member overview learning action opens the independent workspace',
    (tester) async {
      AppTunnelController.select(AppTunnel.landing);
      await tester.pumpWidget(const MaterialApp(home: MemberOverviewPage()));
      await tester.pump(const Duration(seconds: 1));
      final button = find.text('I want to learn');
      expect(button, findsOneWidget);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LearningDashboardPage), findsOneWidget);
      expect(AppTunnelController.current.value, AppTunnel.learning);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  test(
    'buyer and seller lessons are distinct and checks have valid answers',
    () {
      final phases = [...buyerLearningJourney, ...sellerLearningJourney];
      expect(phases.map((p) => p.id).toSet().length, 16);
      for (final p in phases) {
        expect(p.choices.length, 3);
        expect(p.correct, inInclusiveRange(0, 2));
        expect(p.feedback, isNotEmpty);
        expect(p.documents, isNotEmpty);
      }
    },
  );
  test('seminars join only during the session or explicit live status', () {
    final start = DateTime.utc(2026, 10, 20, 18);
    LearningSeminar session(String status) => LearningSeminar(
      id: 's',
      hostId: 'h',
      title: 'Finance',
      description: '',
      startsAt: start,
      duration: 60,
      joinUrl: 'https://example.com/meet',
      status: status,
    );
    expect(
      session('scheduled').canJoin(start.subtract(const Duration(minutes: 1))),
      false,
    );
    expect(session('scheduled').canJoin(start), true);
    expect(
      session('scheduled').canJoin(start.add(const Duration(hours: 1))),
      false,
    );
    expect(session('cancelled').canJoin(start), false);
    expect(session('ended').canJoin(start), false);
    expect(LearningSeminar.validUrl('javascript:alert(1)'), false);
    expect(LearningSeminar.validUrl('https://example.com/meet'), true);
  });
  for (final width in [390.0, 1440.0]) {
    testWidgets('Learning tabs and quiz fit at $width', (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: LearningDashboardWorkspace(
            loadSeminars: () async => [],
            loadPermissions: () async =>
                const LearningPermissions(canPublish: true, isOwner: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final tab in [
        'Home',
        'Discover',
        'Prepare',
        'Search and screen',
        'Evaluate',
        'Validate',
        'Acquire',
        'Manage and grow',
        'Resources',
        'Calculators',
      ]) {
        expect(find.text(tab), findsOneWidget);
      }
      final renderedTabs = width < 600
          ? tester
                .widgetList<ChoiceChip>(find.byType(ChoiceChip))
                .map((chip) => (chip.label as Text).data)
                .toList()
          : tester
                .widgetList<ListTile>(find.byType(ListTile))
                .map((tile) => (tile.title as Text).data)
                .toList();
      expect(renderedTabs, [
        'Home',
        'Discover',
        'Prepare',
        'Search and screen',
        'Evaluate',
        'Validate',
        'Acquire',
        'Manage and grow',
        'Resources',
        'Calculators',
      ]);
      expect(find.byKey(const Key('affinity-navigation-bar')), findsNothing);
      expect(find.text('Welcome to your Learning workspace'), findsNothing);
      expect(find.text('Start learning'), findsNothing);
      expect(find.text('Seminars'), findsNothing);
      expect(find.text('What do you want to learn?'), findsOneWidget);
      final topicButtons = [
        for (final topic in ['buying', 'succession', 'transfer'])
          find.byKey(ValueKey('learning-home-topic-$topic')),
      ];
      for (final button in topicButtons) {
        expect(button, findsOneWidget);
        expect(tester.getRect(button).right, lessThanOrEqualTo(width));
      }
      expect(
        tester.getCenter(topicButtons[0]).dy,
        tester.getCenter(topicButtons[2]).dy,
      );
      expect(
        tester.getRect(topicButtons[0]).right,
        lessThan(tester.getRect(topicButtons[1]).left),
      );
      expect(
        tester.getTopLeft(topicButtons[0]).dy -
            tester.getBottomLeft(find.text('What do you want to learn?')).dy,
        greaterThanOrEqualTo(240),
      );
      for (final button in topicButtons) {
        final gesture = await tester.startGesture(tester.getCenter(button));
        await tester.pump(const Duration(milliseconds: 150));
        final scale = find.ancestor(
          of: button,
          matching: find.byType(AnimatedScale),
        );
        expect(tester.widget<AnimatedScale>(scale).scale, .94);
        await gesture.cancel();
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedScale>(scale).scale, 1);
      }
      await tester.tap(topicButtons[1]);
      await tester.pumpAndSettle();
      expect(
        find.text('Discover your succession goals'),
        width < 900 ? findsNWidgets(2) : findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('discover-office')), findsNothing);
      for (final retired in [
        'First steps',
        'Roadmap',
        'Financial',
        'Documents',
        'Deal Structure',
        'Transition',
        'FAQ',
      ]) {
        expect(find.text(retired), findsNothing);
      }
      expect(find.text('Learning feed'), findsNothing);
      expect(find.text('Pactus examples'), findsNothing);
      expect(find.byKey(const Key('learning-create-post')), findsNothing);
      expect(find.text('Deal comparison quiz'), findsNothing);
      final quiz = find.byTooltip('Deal comparison quiz');
      expect(
        tester.getRect(quiz).right,
        lessThanOrEqualTo(tester.getRect(find.byTooltip('Sign in')).left),
      );
      await tester.ensureVisible(find.text('Prepare'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prepare'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('learning-workspace-prepare-')),
        findsOneWidget,
      );
      await tester.tap(quiz);
      await tester.pumpAndSettle();
      expect(find.text('Prepare'), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('learning-workspace-prepare-')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Retained lesson search finds the matching document', (
    tester,
  ) async {
    LearningSearchDestination? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LearningStartSearch(onOpen: (result) => opened = result),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('learning-first-steps-search'));
    await tester.ensureVisible(field);
    expect(find.byType(TextField), findsOneWidget);
    final welcome = find.text('Welcome to Pactus.');
    expect(welcome, findsOneWidget);
    expect(
      tester.getBottomLeft(welcome).dy,
      lessThan(tester.getTopLeft(field).dy),
    );

    Future<void> search(String query) async {
      await tester.enterText(field, query);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
    }

    await search('no matching content qwerty');
    expect(
      find.textContaining('No matches in Pactus Learning'),
      findsOneWidget,
    );

    await search('working capital');
    final document = find.widgetWithText(
      ListTile,
      'Working capital, debt & asset schedule',
    );
    expect(document, findsOneWidget);
    await tester.ensureVisible(document);
    await tester.tap(document);
    await tester.pumpAndSettle();
    expect(opened?.section, LearningSearchSection.documents);
    expect(opened?.id, 'working-capital');
  });

  testWidgets('retired Seminars destination returns to Learning Home', (
    tester,
  ) async {
    var locationRequests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: LearningDashboardWorkspace(
          initialView: LearningView.seminars,
          loadSeminars: () async => [],
          loadPermissions: () async => const LearningPermissions(),
          locate: () async {
            locationRequests++;
            return (latitude: 48.4, longitude: -123.4);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('What do you want to learn?'), findsOneWidget);
    expect(find.text('Seminars'), findsNothing);
    expect(locationRequests, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Retained acquisition notes preserve permanent IDs and editable paragraphs',
    (tester) async {
      tester.view.physicalSize = const Size(2000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(width: 900, child: AcquisitionJourneyPanel()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final firstStage = find.byKey(const ValueKey('journey-stage-0'));
      final secondStage = find.byKey(const ValueKey('journey-stage-1'));
      final arrow = find.descendant(
        of: firstStage,
        matching: find.byType(AnimatedRotation),
      );
      expect(tester.getSize(firstStage).width, inExclusiveRange(650, 1000));
      await tester.ensureVisible(firstStage);
      expect(tester.widget<AnimatedRotation>(arrow).turns, 0);
      final firstBody = siteCopyCatalog['learning.journey.find.body']!;
      expect(find.text(firstBody), findsNothing);
      await tester.tap(firstStage);
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedRotation>(arrow).turns, .5);
      final body = find.widgetWithText(SiteCopyText, firstBody);
      expect(
        tester.widget<SiteCopyText>(body).contentKey,
        'learning.journey.find.body',
      );
      expect(firstBody.split('\n\n'), hasLength(2));
      expect(find.text('What would you do?'), findsNothing);
      expect(find.text('Documents for this stage'), findsNothing);
      await tester.ensureVisible(secondStage);
      await tester.tap(secondStage);
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedRotation>(arrow).turns, 0);
      expect(
        tester
            .widget<SiteCopyText>(
              find.widgetWithText(
                SiteCopyText,
                siteCopyCatalog['learning.journey.value.body']!,
              ),
            )
            .contentKey,
        'learning.journey.value.body',
      );
    },
  );
}
