@TestOn('vm')
library;

import 'dart:typed_data';

import 'package:dwelling_iq/models/learning_track_content.dart';
import 'package:dwelling_iq/screens/my_learning_profile_page.dart';
import 'package:dwelling_iq/widgets/learning_track_lesson.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'learning_profile_test.dart' show MemoryLearningRepository;

class _ReportFilePicker extends FilePicker {
  String? fileName;
  Uint8List? bytes;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    this.fileName = fileName;
    this.bytes = bytes;
    return fileName;
  }
}

Future<void> _downloadPdf(WidgetTester tester) async {
  final button = tester.widget<OutlinedButton>(
    find.widgetWithText(OutlinedButton, 'Download PDF'),
  );
  await tester.runAsync(() async {
    final result = Function.apply(button.onPressed!, const []);
    if (result is Future<void>) await result;
  });
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('saved reports reopen from My Learning Profile and download', (
    tester,
  ) async {
    final picker = _ReportFilePicker();
    FilePicker.platform = picker;
    final repository = MemoryLearningRepository()
      ..records['account-a-buying'] = const LearningProfile(
        answers: {
          'prepare.industry-shortlist': {'value': 'Plumbing and HVAC'},
          'prepare.price-range': {
            'value': ['250k-to-499k'],
          },
        },
      );
    addTearDown(repository.changes.close);
    await tester.pumpWidget(
      MaterialApp(home: LearningReportsLibrary(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Learning Profile'), findsOneWidget);
    final blueprint = find.text('Your Buyer Blueprint');
    await tester.tap(blueprint);
    await tester.pumpAndSettle();
    expect(find.text('Plumbing and HVAC'), findsOneWidget);
    expect(find.byKey(const Key('buyer-report-price-bands')), findsOneWidget);

    final download = find.text('Download PDF');
    await tester.ensureVisible(download);
    await _downloadPdf(tester);
    expect(picker.fileName, 'pactus-buyer-blueprint.pdf');
    expect(String.fromCharCodes(picker.bytes!.take(5)), '%PDF-');

    repository.switchAccount('account-b');
    await tester.pumpAndSettle();
    expect(find.text('Plumbing and HVAC'), findsNothing);
    expect(download, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('downloading from a stage saves the responses for later', (
    tester,
  ) async {
    final picker = _ReportFilePicker();
    FilePicker.platform = picker;
    final repository = MemoryLearningRepository();
    final controller = LearningProfileController(repository);
    addTearDown(repository.changes.close);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LearningTrackLesson(
            track: LearningTrack.buying,
            section: 'search',
            questionDriven: true,
            questionId: 'summary',
            videoOnLeft: false,
            profileController: controller,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.answer(
      LearningTrack.buying,
      'search.weekly-routine',
      'Review saved listings every Tuesday',
      'search.journey.weekly-routine',
    );
    await tester.pumpAndSettle();
    await _downloadPdf(tester);
    expect(picker.fileName, 'pactus-search-brief.pdf');
    expect(
      repository.records['account-a-buying']!.note('search.weekly-routine'),
      'Review saved listings every Tuesday',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
