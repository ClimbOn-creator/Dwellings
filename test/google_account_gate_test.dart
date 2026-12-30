import 'dart:async';
import 'package:dwelling_iq/screens/auth_page.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/services/backend_service.dart';
import 'package:dwelling_iq/widgets/google_account_gate.dart';
import 'package:dwelling_iq/widgets/learning_terms_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
