@TestOn('vm')
library;

import 'package:dwelling_iq/models/buyer_learning_report.dart';
import 'package:dwelling_iq/services/buyer_learning_report_pdf.dart';
import 'package:dwelling_iq/services/learning_profile_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('generates a report PDF with bundled fonts', () async {
    final report = BuyerReportData.fromProfile(
      BuyerReportSection.prepare,
      const LearningProfile(
        answers: {
          'prepare.industry-shortlist': {'value': 'Plumbing and HVAC'},
          'prepare.price-range': {
            'value': ['250k-to-499k'],
          },
        },
      ),
    );
    final bytes = await buildBuyerLearningReportPdf(
      report,
    ).timeout(const Duration(seconds: 8));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
