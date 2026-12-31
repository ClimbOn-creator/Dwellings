import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/buyer_learning_report.dart';
import '../services/buyer_learning_report_pdf.dart';
import '../services/learning_profile_service.dart';

class BuyerReportDownloadButton extends StatefulWidget {
  const BuyerReportDownloadButton({
    super.key,
    required this.section,
    required this.profile,
    required this.ownerId,
    required this.accountId,
    this.enabled = true,
    this.saveResponses,
  });

  final BuyerReportSection section;
  final LearningProfile profile;
  final String? ownerId;
  final String? Function() accountId;
  final bool enabled;
  final Future<bool> Function()? saveResponses;

  @override
  State<BuyerReportDownloadButton> createState() =>
      _BuyerReportDownloadButtonState();
}

class _BuyerReportDownloadButtonState extends State<BuyerReportDownloadButton> {
  bool _exporting = false;

  Future<void> _download() async {
    final account = widget.ownerId;
    if (account == null || widget.accountId() != account || _exporting) return;
    final report = BuyerReportData.fromProfile(widget.section, widget.profile);
    final save = widget.saveResponses;
    setState(() => _exporting = true);
    try {
      if (save != null && !await save()) return;
      if (!mounted || widget.accountId() != account) return;
      final bytes = await buildBuyerLearningReportPdf(report);
      if (!mounted || widget.accountId() != account) return;
      await FilePicker.platform.saveFile(
        dialogTitle: 'Save learning report',
        fileName: 'pactus-${report.section.fileSlug}.pdf',
        bytes: bytes,
      );
    } catch (_) {
      if (mounted && widget.accountId() == account) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not download your report. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed:
        widget.enabled &&
            !_exporting &&
            widget.ownerId != null &&
            widget.accountId() == widget.ownerId
        ? _download
        : null,
    icon: const Icon(Icons.download_outlined),
    label: Text(_exporting ? 'Preparing PDF…' : 'Download PDF'),
  );
}
