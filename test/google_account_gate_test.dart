import 'dart:async';
import 'package:dwelling_iq/screens/auth_page.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/services/backend_service.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:dwelling_iq/services/learning_service.dart';
import 'package:dwelling_iq/widgets/learning_loading_screen.dart';
import 'package:dwelling_iq/widgets/google_account_gate.dart';
import 'package:dwelling_iq/widgets/learning_terms_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'learning_profile_test.dart' show MemoryLearningRepository;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'returning learners see a spinning ring while terms are checked',
    (tester) async {
      final status = Completer<bool>();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: false),
            child: child!,
          ),
          home: LearningTermsGate(
            userId: 'returning',
            readAcknowledgment: (_) => status.future,
            builder: (_) => const Text('Private learning'),
          ),
        ),
      );
      final loading = find.byType(LearningLoadingScreen);
      expect(loading, findsOneWidget);
      expect(find.text('Terms and Conditions'), findsNothing);
      expect(find.text('Private learning'), findsNothing);
      final rotation = find.byKey(const Key('learning-loading-ring'));
      final turns = tester.widget<RotationTransition>(rotation).turns;
      expect(turns.isAnimating, isTrue);
      await tester.pump(const Duration(milliseconds: 180));
      expect(find.text('Privacy Policy'), findsNothing);

      status.complete(true);
      await tester.pumpAndSettle();
      expect(loading, findsNothing);
      expect(find.text('Terms and Conditions'), findsNothing);
      expect(find.text('Private learning'), findsOneWidget);
    },
  );

  testWidgets('Learning startup covers the terms check and Home data load', (
    tester,
  ) async {
    final terms = Completer<bool>();
    final saved = Completer<LearningProfile>();
    final permissions = Completer<LearningPermissions>();
    final repo = MemoryLearningRepository()..pendingLoad = saved;
    addTearDown(repo.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        home: LearningTermsGate(
          userId: 'returning',
          readAcknowledgment: (_) => terms.future,
          builder: (_) => LearningDashboardWorkspace(
            profileRepository: repo,
            loadPermissions: () => permissions.future,
            startupHold: const Duration(seconds: 1),
          ),
        ),
      ),
    );
    final loading = find.byType(LearningLoadingScreen);
    final dashboard = find.text('What do you want to learn?');
    void expectLoading() {
      expect(loading, findsOneWidget);
      expect(find.text('Terms and Conditions'), findsNothing);
      expect(find.text('Privacy Policy'), findsNothing);
      expect(dashboard, findsNothing);
    }

    expectLoading();
    terms.complete(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 9));
    expectLoading();
    saved.complete(const LearningProfile());
    await tester.pump();
    expectLoading();
    permissions.complete(const LearningPermissions());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 999));
    expectLoading();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(loading, findsNothing);
    expect(dashboard, findsOneWidget);
    expect(find.text('Terms and Conditions'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A failed terms check shows a retry without opening the terms', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: LearningTermsGate(
          userId: 'returning',
          readAcknowledgment: (_) async {
            if (++attempts == 1) throw StateError('Connection lost');
            return true;
          },
          builder: (_) => const Text('Private learning'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Terms and Conditions'), findsNothing);
    expect(find.text('Privacy Policy'), findsNothing);
    expect(find.text('Private learning'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Private learning'), findsOneWidget);
    expect(find.text('Terms and Conditions'), findsNothing);
  });

  testWidgets('Learning acknowledgment is required once for each account', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final acknowledgments = <String>{};
    final save = Completer<void>();

    Future<void> open(String userId) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LearningTermsGate(
            key: ValueKey(userId),
            userId: userId,
            readAcknowledgment: (id) async => acknowledgments.contains(id),
            saveAcknowledgment: (id) async {
              await save.future;
              acknowledgments.add(id);
            },
            builder: (_) => const Text('Private learning'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open('first');
    expect(find.text('Terms and Conditions'), findsOneWidget);
    expect(find.text('Private learning'), findsNothing);
    final confirm = find.text('I understand');
    final initialPosition = tester.getCenter(confirm);
    final scroller = find.byType(Scrollable);
    await tester.scrollUntilVisible(
      find.text('Privacy Policy'),
      220,
      scrollable: scroller,
    );
    await tester.scrollUntilVisible(
      find.textContaining('teampactum@gmail.com'),
      270,
      scrollable: scroller,
    );
    expect(tester.getCenter(confirm), initialPosition);
    await tester.tap(confirm);
    await tester.pump();
    expect(find.text('Private learning'), findsNothing);
    save.complete();
    await tester.pumpAndSettle();
    expect(find.text('Private learning'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await open('first');
    expect(find.text('Private learning'), findsOneWidget);
    expect(confirm, findsNothing);
    await open('second');
    expect(find.text('Private learning'), findsNothing);
    expect(confirm, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Learning stays locked when the acknowledgment fails to save', (
    tester,
  ) async {
    var shouldFail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: LearningTermsGate(
          userId: 'account',
          readAcknowledgment: (_) async => false,
          saveAcknowledgment: (_) async {
            if (shouldFail) throw StateError('Request failed');
          },
          builder: (_) => const Text('Private learning'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final confirm = find.text('I understand');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.textContaining('couldn’t save'), findsOneWidget);
    expect(find.text('Private learning'), findsNothing);

    shouldFail = false;
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Private learning'), findsOneWidget);
  });

  test('Google account checks server-owned identity metadata', () {
    User account(Map<String, dynamic> app, Map<String, dynamic> user) => User(
      id: 'account',
      appMetadata: app,
      userMetadata: user,
      aud: 'authenticated',
      createdAt: '2026-12-28T00:00:00Z',
    );
    expect(BackendService.isGoogleAccount(null), false);
    expect(
      BackendService.isGoogleAccount(
        account({'provider': 'email'}, {'provider': 'google'}),
      ),
      false,
    );
    expect(
      BackendService.isGoogleAccount(
        account({
          'providers': ['email', 'google'],
        }, {}),
      ),
      true,
    );
    expect(
      BackendService.isGoogleAccount(account({'provider': 'google'}, {})),
      true,
    );
  });
  for (final view in LearningView.values) {
    testWidgets(
      'direct Learning ${view.name} entry requires Google before loading',
      (tester) async {
        var loaded = false;
        await tester.pumpWidget(
          MaterialApp(
            home: LearningDashboardPage(
              initialView: view,
              loadSeminars: () async {
                loaded = true;
                return [];
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AuthPage), findsOneWidget);
        expect(find.byType(LearningDashboardWorkspace), findsNothing);
        expect(loaded, false);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'Google access opens content and sign-out immediately disposes it',
    (tester) async {
      var authorized = false;
      final changes = StreamController<void>.broadcast();
      addTearDown(changes.close);
      await tester.pumpWidget(
        MaterialApp(
          home: GoogleAccountGate(
            readAccess: () => authorized,
            accessChanges: changes.stream,
            builder: (_) => const Text('Private learning'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AuthPage), findsOneWidget);
      authorized = true;
      changes.add(null);
      await tester.pumpAndSettle();
      expect(find.text('Private learning'), findsOneWidget);
      expect(find.byType(AuthPage), findsNothing);
      authorized = false;
      changes.add(null);
      await tester.pumpAndSettle();
      expect(find.text('Private learning'), findsNothing);
      expect(find.byType(AuthPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
