import 'package:flutter/material.dart';

import '../models/buyer_learning_report.dart';
import '../models/learning_track_content.dart';
import '../services/learning_profile_service.dart';
import '../theme/pact_brand.dart';
import '../widgets/buyer_learning_report.dart';
import '../widgets/buyer_report_download_button.dart';
import '../widgets/google_account_gate.dart';

class MyLearningProfilePage extends StatelessWidget {
  const MyLearningProfilePage({super.key});

  @override
  Widget build(BuildContext context) =>
      GoogleAccountGate(builder: (_) => const LearningReportsLibrary());
}

/// Reopens reports from the account's saved answers, including reports saved
/// before PDF downloads were introduced.
class LearningReportsLibrary extends StatefulWidget {
  const LearningReportsLibrary({
    super.key,
    this.repository,
    this.embedded = false,
  });

  final LearningProfileRepository? repository;
  final bool embedded;

  @override
  State<LearningReportsLibrary> createState() => _LearningReportsLibraryState();
}

class _LearningReportsLibraryState extends State<LearningReportsLibrary> {
  static const _track = LearningTrack.buying;
  late final _controller = LearningProfileController(
    widget.repository ?? SupabaseLearningProfileRepository(),
  );
  late final _owner = _controller.repository.userId;
  BuyerReportSection? _selected;

  @override
  void initState() {
    super.initState();
    _controller.load(_track);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.embedded
      ? _library()
      : Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          appBar: AppBar(
            title: const Text('My Learning Profile'),
            backgroundColor: Colors.white,
          ),
          body: _library(),
        );

  Widget _library() => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      if (_owner == null || _controller.repository.userId != _owner) {
        return const Center(
          child: Text('Sign in to view your Learning reports.'),
        );
      }
      if (_controller.busy(_track)) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_controller.error(_track) != null) {
        return Center(
          child: TextButton(
            onPressed: () => _controller.load(_track),
            child: const Text('Could not load your reports. Try again'),
          ),
        );
      }
      final profile = _controller.profile(_track);
      final selected = _selected;
      final content = Column(
        key: ValueKey(selected),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (selected == null) ...[
            Text('Reports', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            for (final section in BuyerReportSection.values)
              _entry(BuyerReportData.fromProfile(section, profile)),
          ] else ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _selected = null),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to reports'),
                ),
                BuyerReportDownloadButton(
                  section: selected,
                  profile: profile,
                  ownerId: _owner,
                  accountId: () => _controller.repository.userId,
                ),
              ],
            ),
            const SizedBox(height: 10),
            BuyerLearningReport(section: selected.name, profile: profile),
          ],
        ],
      );
      if (widget.embedded) return content;
      return SingleChildScrollView(
        key: ValueKey(selected),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: content,
          ),
        ),
      );
    },
  );

  Widget _entry(BuyerReportData report) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Card(
      color: PactBrand.white,
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: Text(report.section.title),
        subtitle: Text(
          report.available
              ? report.section.label
              : '${report.section.label} • Available after you save responses',
        ),
        trailing: report.available ? const Icon(Icons.chevron_right) : null,
        enabled: report.available,
        onTap: report.available
            ? () => setState(() => _selected = report.section)
            : null,
      ),
    ),
  );
}
