import 'package:flutter/material.dart';

import '../models/buyer_learning_report.dart';
import '../services/learning_profile_service.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';

/// A live report built from the account's answers. Text and chart values are
/// derived locally and never written to the public copy catalog.
class BuyerLearningReport extends StatelessWidget {
  const BuyerLearningReport({
    super.key,
    required this.section,
    required this.profile,
  });

  final String section;
  final LearningProfile profile;

  Widget _askingPriceChart(List<BuyerReportPriceBand> bands) {
    return _panel([
      _heading('Asking-price range you selected'),
      const SizedBox(height: 14),
      Row(
        key: const Key('buyer-report-price-bands'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final band in bands)
            Expanded(
              child: Semantics(
                selected: band.selected,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: band.selected
                              ? PactBrand.blue
                              : PactBrand.blueWash,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const SizedBox(height: 12),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        band.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: PactBrand.navy,
                          fontSize: 12,
                          fontWeight: band.selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) {
      final report = BuyerReportData.fromProfile(
        BuyerReportSection.values.byName(section),
        profile,
      );
      return Column(
        key: const Key('buyer-learning-report'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: PactBrand.learningGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading(report.section.title, size: 25),
                const SizedBox(height: 8),
                Text(
                  report.introduction,
                  style: const TextStyle(color: PactBrand.navy, height: 1.45),
                ),
              ],
            ),
          ),
          if (report.hasResponses) ...[
            const SizedBox(height: 14),
            _panel([
              _heading('What you’ve specified'),
              const SizedBox(height: 4),
              const Text(
                'How much of this brief you’ve filled in',
                style: TextStyle(color: PactBrand.slate),
              ),
              for (final (index, group) in report.groups.indexed)
                _coverage(
                  group.label,
                  group.responses.length,
                  group.total,
                  PactBrand.learningReportChartColors[index],
                ),
            ]),
            if (report.priceBands.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _askingPriceChart(report.priceBands),
              ),
            for (final group in report.groups)
              if (group.responses.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: _panel([
                    _heading(group.label),
                    for (final response in group.responses) ...[
                      const SizedBox(height: 14),
                      _heading(response.label, size: 14),
                      const SizedBox(height: 4),
                      Text(
                        response.value,
                        style: const TextStyle(
                          color: PactBrand.slate,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ]),
                ),
          ],
        ],
      );
    },
  );

  Widget _heading(String text, {double size = 17}) => Text(
    text,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: PactBrand.navy,
    ),
  );

  Widget _panel(List<Widget> children) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: PactBrand.white,
      border: Border.all(color: const Color(0xFFD9E5E6)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _coverage(String label, int count, int total, Color ink) => Padding(
    padding: const EdgeInsets.only(top: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 8),
            Text('$count of $total'),
          ],
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: count / total,
            minHeight: 9,
            borderRadius: BorderRadius.circular(9),
            color: ink,
            backgroundColor: PactBrand.blueWash,
          ),
        ),
      ],
    ),
  );
}
