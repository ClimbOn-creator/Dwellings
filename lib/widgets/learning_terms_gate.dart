import 'package:flutter/material.dart';

import '../models/footer_page_content.dart';
import '../models/learning_terms_content.dart';
import '../services/learning_terms_service.dart';
import 'home_brand_button.dart';

/// Mounted inside the Google account gate, separately for each signed-in user.
class LearningTermsGate extends StatefulWidget {
  const LearningTermsGate({
    super.key,
    required this.userId,
    required this.builder,
    this.readAcknowledgment = LearningTermsService.acknowledged,
    this.saveAcknowledgment = LearningTermsService.acknowledge,
  });

  final String userId;
  final WidgetBuilder builder;
  final Future<bool> Function(String) readAcknowledgment;
  final Future<void> Function(String) saveAcknowledgment;

  @override
  State<LearningTermsGate> createState() => _LearningTermsGateState();
}

class _LearningTermsGateState extends State<LearningTermsGate> {
  static const _red = Color(0xffbf1929);
  final _scroll = ScrollController();
  late Future<bool> _status;
  bool _accepted = false;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    _status = widget.readAcknowledgment(widget.userId);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _acknowledge() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.saveAcknowledgment(widget.userId);
      if (mounted) setState(() => _accepted = true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
    }
  }

  Widget _text(String value, {bool heading = false}) => Padding(
    padding: EdgeInsets.only(bottom: heading ? 7 : 12),
    child: Text(
      value,
      style: TextStyle(
        color: Colors.black,
        height: 1.5,
        fontWeight: heading ? FontWeight.w700 : FontWeight.normal,
      ),
    ),
  );

  Widget _documents() {
    final terms = FooterTopic.terms.content;
    return Scrollbar(
      controller: _scroll,
      thumbVisibility: true,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(22, 18, 26, 6),
        children: [
          _text('Terms of Service', heading: true),
          _text(terms.intro),
          for (final section in terms.sections) ...[
            _text(section.title, heading: true),
            _text(section.body),
            for (final point in section.points) _text('• $point'),
          ],
          for (final (question, answer) in terms.faqs) ...[
            _text(question, heading: true),
            _text(answer),
          ],
          const Divider(),
          _text('Privacy Policy', heading: true),
          for (final block in learningPrivacyPolicy)
            _text(block, heading: RegExp(r'^\d\. ').hasMatch(block)),
        ],
      ),
    );
  }

  Widget _button(String label, VoidCallback? action) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      shape: const RoundedRectangleBorder(),
    ),
    onPressed: action,
    child: Text(label),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _status,
    builder: (context, snapshot) {
      if (_accepted || snapshot.data == true) return widget.builder(context);

      final checking = snapshot.connectionState != ConnectionState.done;
      final checkFailed = !checking && snapshot.hasError;
      return Scaffold(
        backgroundColor: const Color(0xff515151),
        body: SafeArea(
          child: Dialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            shape: const RoundedRectangleBorder(),
            clipBehavior: Clip.antiAlias,
            constraints: const BoxConstraints(maxWidth: 640, maxHeight: 700),
            child: Column(
              children: [
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(12),
                  color: _red,
                  child: Semantics(
                    header: true,
                    child: const Text(
                      'Terms and Conditions',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: checking
                      ? const Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Checking your acknowledgment',
                          ),
                        )
                      : checkFailed
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'We couldn’t check your acknowledgment. Please try again.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : _documents(),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      if (_saveFailed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Semantics(
                            liveRegion: true,
                            child: const Text(
                              'We couldn’t save your acknowledgment. Please try again.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: _red),
                            ),
                          ),
                        ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (checkFailed)
                            _button('Try again', () {
                              setState(() {
                                _status = widget.readAcknowledgment(
                                  widget.userId,
                                );
                              });
                            })
                          else if (!checking)
                            _button(
                              _saving ? 'Saving…' : 'I understand',
                              _saving ? null : _acknowledge,
                            ),
                          _button(
                            'Leave dashboard',
                            () => HomeBrandButton.open(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
