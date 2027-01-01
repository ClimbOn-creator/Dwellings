import 'dart:async';
import 'package:dwelling_iq/screens/webinar_admin_page.dart';
import 'package:dwelling_iq/services/webinar_admin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAdmin extends WebinarAdminRepository {
  final changes = StreamController<void>.broadcast(sync: true);
  bool access = true, failSave = false, attended = false;
  String? identity = 'admin';
  String title = 'Ownership questions';
  final calls = <String>[];
  Map<String, dynamic>? lastSave;
  Completer<Map<String, dynamic>>? pendingOverview;
  @override
  String? get userId => identity;
  @override
  Stream<void> get authChanges => changes.stream;
  @override
  Future<bool> allowed() async => access;
  Map<String, dynamic> get event => {
    'id': 'event-1',
    'title': title,
    'start_local': '2026-01-01 10:00',
    'end_local': '2026-01-01 11:00',
    'starts_at': '2026-01-01T10:00:00Z',
    'ends_at': '2026-01-01T11:00:00Z',
    'timezone': 'UTC',
    'status': 'completed',
    'revision': 1,
    'join_url': 'https://meeting.test/private',
    'confirmed': 1,
    'pending': 0,
    'attended': attended ? 1 : 0,
  };
  Map<String, dynamic> get overview => {
    'events': [event],
    'totals': {'webinars_offered': 1, 'people_helped': attended ? 1 : 0},
  };
  @override
  Future<Map<String, dynamic>> request(
    String action, [
    Map<String, dynamic> data = const {},
  ]) async {
    calls.add(action);
    switch (action) {
      case 'overview':
        return pendingOverview == null ? overview : pendingOverview!.future;
      case 'registrations':
        return {
          'total': 1,
          'rows': [
            {
              'id': 'registration-1',
              'name': 'Private attendee',
              'email': 'private@example.test',
              'phone': '123',
              'status': 'confirmed',
              'attended': attended,
              'attendance_recorded_at': attended
                  ? '2026-01-02T10:00:00Z'
                  : null,
              'confirmed_at': '2025-12-01T10:00:00Z',
            },
          ],
        };
      case 'attendance':
        expect(data['expected_attended'], attended);
        attended = data['attended'] as bool;
        return {'ok': true};
      case 'save':
        lastSave = data;
        if (failSave) throw StateError('Offline');
        title = data['title'] as String;
        return {'id': 'event-1'};
    }
    throw StateError('Unexpected action');
  }
}

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'admin sees private registrations and records attendance at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = FakeAdmin();
        addTearDown(repo.changes.close);
        await tester.pumpWidget(
          MaterialApp(home: WebinarAdminPage(repository: repo)),
        );
        await tester.pumpAndSettle();
        expect(find.text('private@example.test'), findsOneWidget);
        expect(find.text('0 unique attendees'), findsOneWidget);
        final checkbox = find.byType(CheckboxListTile);
        await tester.ensureVisible(checkbox);
        await tester.pumpAndSettle();
        await tester.tap(checkbox);
        await tester.pumpAndSettle();
        expect(repo.attended, isTrue);
        expect(find.text('1 unique attendees'), findsOneWidget);
        expect(tester.takeException(), isNull);
        repo.identity = null;
        repo.access = false;
        repo.changes.add(null);
        await tester.pumpAndSettle();
        expect(find.text('private@example.test'), findsNothing);
        expect(find.text('Pactus administrators only'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets('nonadmin cannot load private webinar records', (tester) async {
    final repo = FakeAdmin()..access = false;
    addTearDown(repo.changes.close);
    await tester.pumpWidget(
      MaterialApp(home: WebinarAdminPage(repository: repo)),
    );
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    expect(find.byKey(const ValueKey('webinar-create')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'failed edit preserves input and saves the selected timezone and revision',
    (tester) async {
      final repo = FakeAdmin()..failSave = true;
      addTearDown(repo.changes.close);
      await tester.pumpWidget(
        MaterialApp(home: WebinarAdminPage(repository: repo)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit selected webinar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('webinar-admin-title')),
        'Updated title',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final save = find.text('Save webinar');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Updated title'), findsOneWidget);
      expect(repo.lastSave?['revision'], 1);
      expect(repo.lastSave?['timezone'], 'UTC');
      expect(repo.lastSave?['start_local'], '2026-01-01 10:00');
      repo.failSave = false;
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Save webinar'), findsNothing);
      expect(repo.title, 'Updated title');
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('late private response is discarded after sign out', (
    tester,
  ) async {
    final repo = FakeAdmin()
      ..pendingOverview = Completer<Map<String, dynamic>>();
    addTearDown(repo.changes.close);
    await tester.pumpWidget(
      MaterialApp(home: WebinarAdminPage(repository: repo)),
    );
    await tester.pump();
    repo.access = false;
    repo.identity = null;
    repo.changes.add(null);
    await tester.pump();
    repo.pendingOverview!.complete(repo.overview);
    await tester.pumpAndSettle();
    expect(find.text('private@example.test'), findsNothing);
    expect(find.text('Ownership questions'), findsNothing);
    expect(repo.calls, ['overview']);
    await tester.pumpWidget(const SizedBox());
  });
}
