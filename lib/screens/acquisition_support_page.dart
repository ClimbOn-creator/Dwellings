import 'design_preview_page.dart';
import '../widgets/nova_panel.dart';
import '../services/nova_service.dart';
import '../widgets/flowing_color_banner.dart';
import '../widgets/acquisition_step_bar.dart';
import '../widgets/personal_motion.dart';
import '../widgets/site_text.dart';
import '../widgets/site_parallax_image.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/platform_side.dart';
import '../services/backend_service.dart';
import '../services/account_service.dart';
import '../services/site_content_service.dart';
import '../widgets/app_navigation_menu.dart';
import '../widgets/home_brand_button.dart';
import '../widgets/acquisition_editorial_header.dart';
import '../widgets/membership_footer.dart';
import '../widgets/fixed_editorial_background.dart';
import '../widgets/site_copy_text.dart';
import 'auth_page.dart';
import 'deal_rooms_page.dart';

const _ink = Color(0xFF050510);
const _green = Color(0xFF252525);
const _lime = Color(0xFF9B9B98);
const _line = Color(0xFF292944);
const _muted = Color(0xFFA5A5B5);
const _surface = Color(0xFF121225);
const _lilac = Color(0xFF9B9B98);
const _cream = Color(0xFFFFFFFF);

/// Existing Home routes now share the company story landing page.
class AcquisitionSupportPage extends StatelessWidget {
  const AcquisitionSupportPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const DesignPreviewPage(homeContent: true);
}

class AcquisitionBlueprintPage extends StatefulWidget {
  const AcquisitionBlueprintPage({super.key});
  @override
  State<AcquisitionBlueprintPage> createState() =>
      _AcquisitionBlueprintPageState();
}

class _AcquisitionBlueprintPageState extends State<AcquisitionBlueprintPage> {
  AcquisitionFoundation? value;
  final controllers = <String, TextEditingController>{};
  int _chapter = 0;

  @override
  void initState() {
    super.initState();
    AcquisitionFoundation.load().then((loaded) {
      for (final entry in loaded.blueprint.entries) {
        controllers[entry.key] = TextEditingController(text: '${entry.value}');
      }
      if (mounted) setState(() => value = loaded);
    });
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _updateDraft() async {
    final current = value!;
    current.blueprint.addAll({
      for (final entry in controllers.entries) entry.key: entry.value.text,
    });
    await current.save();
  }

  Future<void> _save() async {
    await _updateDraft();
    if (!mounted) return;
    if (BackendService.user == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const AuthPage()));
      if (!mounted || BackendService.user == null) return;
    }
    try {
      await value!.saveForAccount('blueprint');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: SiteText(
            templateValues: {'value1': '${error}'},
            contentKey: 'copy.acquisition_support_page.m13',
            literal: false,
            "Draft kept on this device. Cloud save failed: {{value1}}",
          ),
        ),
      );
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: SiteText(
            contentKey: 'copy.acquisition_support_page.m14',
            literal: true,
            'Step 1 saved to your profile.',
          ),
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const DealRoomsPage(
            initialSide: PlatformSide.business,
            initialView: BuyerDashboardView.dealScreen,
          ),
        ),
      );
    }
  }

  Future<void> _goStep(int step) async {
    if (step == 0) return;
    await _updateDraft();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DealRoomsPage(
          initialSide: PlatformSide.business,
          initialView: switch (step) {
            1 => BuyerDashboardView.dealScreen,
            2 => BuyerDashboardView.resources,
            _ => BuyerDashboardView.home,
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PersonalMotion(
    chapter: _chapter,
    builder: (context, scroll, toggle) => _ModuleScaffold(
      motionScroll: scroll,
      motionToggle: toggle,
      chapter: _chapter,
      kicker: 'PAGE 1 OF 4 · BLUEPRINT',
      title: SiteContentService.text(
        'blueprint.title',
        'Acquisition Blueprint',
      ),
      subtitle: SiteContentService.text(
        'blueprint.subtitle',
        'Define the acquisition you want before a compelling deal changes the rules.',
      ),
      currentStep: 0,
      onStepSelected: _goStep,
      child: value == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NovaPanel(
                  context: NovaContext(
                    area: 'learning',
                    label: 'Acquisition Blueprint',
                    lesson: 'blueprint',
                    facts: value!.toJson(),
                  ),
                ),

                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DealRoomsPage(
                        initialSide: PlatformSide.business,
                        startIntake: true,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add_link),
                  label: const SiteCopyText(
                    'blueprint.deal.intake',
                    'Already found a business? Add a deal from any source',
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    SiteText(
                      templateValues: {'value1': '${_chapter + 1}'},
                      contentKey: 'copy.acquisition_support_page.m15',
                      literal: false,
                      "QUESTION {{value1}} OF 4",
                      style: const TextStyle(
                        color: _lime,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const Spacer(),
                    SiteText(
                      contentKey: 'copy.acquisition_support_page.m16',
                      literal: false,
                      '${((_chapter + 1) / 4 * 100).round()}%',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (_chapter + 1) / 4,
                  minHeight: 3,
                  color: _green,
                  backgroundColor: _line,
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 480),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(.07, .02),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_chapter),
                    child: _chapterBody(),
                  ),
                ),
                const SizedBox(height: 22),
                _chapterActions(),
              ],
            ),
    ),
  );

  Widget _chapterBody() => switch (_chapter) {
    0 => _GuidedQuestion(
      plain: true,
      title: SiteContentService.text(
        'blueprint.q1_title',
        'What kind of owner do you want to become?',
      ),
      copy: SiteContentService.text(
        'blueprint.q1_body',
        'Start with the role and structure—not a price. You can revise this as your search becomes clearer.',
      ),
      children: [
        _dropdown('type', 'Acquisition structure', const [
          'Business acquisition',
          'Asset purchase',
          'Share purchase',
          'I’m not sure yet',
        ]),
        _dropdown('involvement', 'Your preferred role', const [
          'Owner-operator',
          'Strategic owner',
          'Investor with manager',
          'I’m not sure yet',
        ]),
      ],
    ),
    1 => _GuidedQuestion(
      plain: true,
      title: SiteContentService.text(
        'blueprint.q2_title',
        'What would feel like a natural fit?',
      ),
      copy: SiteContentService.text(
        'blueprint.q2_body',
        'Use plain language. A broad answer is useful; “local service businesses” is enough to begin.',
      ),
      children: [
        _input(
          'geography',
          'Where would you consider buying?',
          hint: 'A city, province, region, or remote',
        ),
        _input(
          'industries',
          'What businesses interest you?',
          hint: 'Industries, business models, or simply “open to ideas”',
        ),
      ],
    ),
    2 => _GuidedQuestion(
      plain: true,
      title: SiteContentService.text(
        'blueprint.q3_title',
        'Do you know your financial range?',
      ),
      copy: SiteContentService.text(
        'blueprint.q3_body',
        'These figures are optional planning estimates—not a test or lending approval. Leave them blank if you are still learning.',
      ),
      children: [
        _input(
          'minPrice',
          'Lower purchase range',
          unit: r'$ CAD',
          hint: 'Optional',
        ),
        _input(
          'maxPrice',
          'Upper purchase range',
          unit: r'$ CAD',
          hint: 'Optional',
        ),
        _input(
          'minReturn',
          'Minimum return or earnings yield',
          unit: '%',
          hint: 'Optional',
        ),
      ],
    ),
    _ => _GuidedQuestion(
      plain: true,
      title: SiteContentService.text(
        'blueprint.q4_title',
        'What should protect you from the wrong deal?',
      ),
      copy: SiteContentService.text(
        'blueprint.q4_body',
        'Name the risks you already know you do not want. If nothing comes to mind, uncertainty is a valid answer.',
      ),
      children: [
        _input(
          'limits',
          'Non-negotiables',
          hint: 'Examples: no turnaround, no heavy travel—or “not sure yet”',
          maxLines: 3,
        ),
        _input(
          'stretch',
          'Where could you be flexible?',
          hint: 'Optional',
          maxLines: 3,
        ),
      ],
    ),
  };

  Widget _chapterActions() => Wrap(
    alignment: WrapAlignment.end,
    spacing: 10,
    runSpacing: 10,
    children: [
      if (_chapter > 0)
        TextButton.icon(
          onPressed: () => setState(() => _chapter--),
          icon: const Icon(Icons.arrow_back),
          label: const SiteText(
            contentKey: 'copy.acquisition_support_page.6',
            literal: true,
            'Back',
          ),
        ),
      if (_chapter == 2)
        TextButton(
          onPressed: () {
            controllers['minPrice']?.clear();
            controllers['maxPrice']?.clear();
            controllers['minReturn']?.clear();
            setState(() => _chapter++);
          },
          child: const SiteText(
            contentKey: 'copy.acquisition_support_page.7',
            literal: true,
            'I DON’T KNOW YET',
          ),
        ),
      FilledButton.icon(
        onPressed: _chapter < 3
            ? () async {
                await _updateDraft();
                if (mounted) setState(() => _chapter++);
              }
            : _save,
        icon: Icon(_chapter < 3 ? Icons.arrow_forward : Icons.check_rounded),
        label: SiteText(
          contentKey: 'copy.acquisition_support_page.m17',
          literal: false,
          _chapter < 3 ? 'CONTINUE' : 'SAVE BLUEPRINT',
        ),
      ),
    ],
  );

  Widget _input(
    String key,
    String label, {
    String? unit,
    String? hint,
    int maxLines = 1,
  }) => _LabeledField(
    label: label,
    unit: unit,
    labelColor: _ink,
    child: TextField(
      controller: controllers[key],
      keyboardType: ['minPrice', 'maxPrice', 'minReturn'].contains(key)
          ? TextInputType.number
          : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        hint: siteInputCopy(
          hint,
          contentKey: 'copy.acquisition_support_page.field.dynamic1',
        ),
      ),
    ),
  );

  Widget _dropdown(String key, String label, List<String> options) {
    final current = controllers[key]?.text.trim() ?? '';
    return _LabeledField(
      label: label,
      labelColor: _ink,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < options.length; i++)
            SizedBox(
              width: 310,
              child: Semantics(
                selected: current == options[i],
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () =>
                      setState(() => controllers[key]?.text = options[i]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: current == options[i]
                          ? const Color(0xFFE1DCFF)
                          : const Color(0xFFF0EEF3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: current == options[i]
                            ? const Color(0xFF6A59D9)
                            : const Color(0xFFD6D2DC),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFAAA1B4)),
                          ),
                          child: Text(
                            String.fromCharCode(65 + i),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SiteText(
                            options[i],
                            contentKey: 'copy.acquisition_support_page.m18',
                            literal: false,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        if (current == options[i])
                          const Icon(
                            Icons.check,
                            size: 18,
                            color: Color(0xFF6554CF),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BuyerReadinessPage extends StatefulWidget {
  const BuyerReadinessPage({super.key});
  @override
  State<BuyerReadinessPage> createState() => _BuyerReadinessPageState();
}

class _BuyerReadinessPageState extends State<BuyerReadinessPage> {
  AcquisitionFoundation? value;
  final controllers = <String, TextEditingController>{};
  int _stage = 0;

  @override
  void initState() {
    super.initState();
    AcquisitionFoundation.load().then((loaded) {
      for (final key in ['equity', 'reserves', 'income', 'credit']) {
        controllers[key] = TextEditingController(
          text: '${loaded.readiness[key]}',
        );
      }
      if (mounted) setState(() => value = loaded);
    });
  }

  Future<void> _updateDraft() async {
    final current = value!;
    for (final entry in controllers.entries) {
      current.readiness[entry.key] = entry.value.text;
    }
    await current.save();
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    await _updateDraft();
    if (!mounted) return;
    if (BackendService.user == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const AuthPage()));
      if (!mounted || BackendService.user == null) return;
    }
    try {
      await value!.saveForAccount('readiness');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: SiteText(
              contentKey: 'copy.acquisition_support_page.m19',
              literal: true,
              'Step 2 saved to your profile.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: SiteText(
              templateValues: {'value1': '${error}'},
              contentKey: 'copy.acquisition_support_page.m20',
              literal: false,
              "Draft kept on this device. Cloud save failed: {{value1}}",
            ),
          ),
        );
      }
    }
  }

  Future<void> _goStep(int step) async {
    await _updateDraft();
    if (!mounted || step == 1) return;
    final page = switch (step) {
      0 => const AcquisitionBlueprintPage(),
      2 => const DealRoomsPage(
        initialSide: PlatformSide.business,
        initialView: BuyerDashboardView.dealScreen,
      ),
      _ => const DealRoomsPage(initialSide: PlatformSide.business),
    };
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    return _ModuleScaffold(
      kicker: 'PAGE 2 OF 4 · READINESS',
      title: SiteContentService.text('readiness.title', 'Buyer Readiness'),
      subtitle: SiteContentService.text(
        'readiness.subtitle',
        'Understand what you can execute now and your path to becoming transaction-ready.',
      ),
      currentStep: 1,
      onStepSelected: _goStep,
      child: current == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NovaPanel(
                  context: NovaContext(
                    area: 'learning',
                    label: 'Buyer Readiness',
                    lesson: 'readiness',
                    facts: current!.toJson(),
                  ),
                ),

                Row(
                  children: [
                    SiteText(
                      templateValues: {'value1': '${_stage + 1}'},
                      contentKey: 'copy.acquisition_support_page.m21',
                      literal: false,
                      "MOMENT {{value1}} OF 3",
                      style: const TextStyle(
                        color: _lime,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const Spacer(),
                    SiteText(
                      contentKey: 'copy.acquisition_support_page.m22',
                      literal: false,
                      '${((_stage + 1) / 3 * 100).round()}%',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (_stage + 1) / 3,
                  minHeight: 3,
                  color: _green,
                  backgroundColor: _line,
                ),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: KeyedSubtree(
                    key: ValueKey(_stage),
                    child: _readinessMoment(current),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    if (_stage > 0)
                      TextButton.icon(
                        onPressed: () => setState(() => _stage--),
                        icon: const Icon(Icons.arrow_back),
                        label: const SiteText(
                          contentKey: 'copy.acquisition_support_page.9',
                          literal: true,
                          'Back',
                        ),
                      ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _stage < 2
                          ? () async {
                              await _updateDraft();
                              if (mounted) setState(() => _stage++);
                            }
                          : _save,
                      icon: Icon(
                        _stage < 2 ? Icons.arrow_forward : Icons.check_rounded,
                      ),
                      label: SiteText(
                        contentKey: 'copy.acquisition_support_page.m23',
                        literal: false,
                        _stage < 2 ? 'CONTINUE' : 'SAVE READINESS',
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _readinessMoment(AcquisitionFoundation current) => switch (_stage) {
    0 => _GuidedQuestion(
      title: SiteContentService.text(
        'readiness.q1_title',
        'What capital could be available?',
      ),
      copy: SiteContentService.text(
        'readiness.q1_body',
        'A rough range is enough. Leave every field blank if you have not had this conversation yet.',
      ),
      children: [
        _readinessInput('equity', 'Cash or equity you might use'),
        _readinessInput('reserves', 'Capital you want untouched after closing'),
      ],
    ),
    1 => _GuidedQuestion(
      title: SiteContentService.text(
        'readiness.q2_title',
        'What supports the acquisition?',
      ),
      copy: SiteContentService.text(
        'readiness.q2_body',
        'These answers help frame—not approve—your capacity. “I’m not sure yet” is included on purpose.',
      ),
      children: [
        _readinessInput('income', 'Annual supporting income'),
        _LabeledField(
          label: 'How would you describe your credit?',
          labelColor: _ink,
          child: DropdownButtonFormField<String>(
            initialValue:
                const [
                  'Excellent',
                  'Good',
                  'Fair',
                  'Needs work',
                  'I’m not sure yet',
                ].contains(controllers['credit']?.text)
                ? controllers['credit']!.text
                : null,
            hint: const SiteText(
              contentKey: 'copy.acquisition_support_page.10',
              literal: true,
              'Choose what feels closest',
            ),
            items:
                const [
                      'Excellent',
                      'Good',
                      'Fair',
                      'Needs work',
                      'I’m not sure yet',
                    ]
                    .map(
                      (option) => DropdownMenuItem(
                        value: option,
                        child: SiteText(
                          contentKey: 'copy.acquisition_support_page.m24',
                          literal: false,
                          option,
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (selected) =>
                controllers['credit']?.text = selected ?? '',
          ),
        ),
      ],
    ),
    _ => _GuidedQuestion(
      title: SiteContentService.text(
        'readiness.q3_title',
        'What is already in motion?',
      ),
      copy: SiteContentService.text(
        'readiness.q3_body',
        'This is a planning checklist, not homework you must finish today. Select only what is genuinely underway.',
      ),
      children: [
        for (final item in const {
          'proof': 'Proof of funds',
          'tax': 'Tax returns or financial statements',
          'resume': 'Buyer résumé or operating story',
          'entity': 'Acquisition entity information',
          'lender': 'An introductory lender conversation',
        }.entries)
          CheckboxListTile(
            value: current.readiness[item.key] == true,
            title: SiteText(
              contentKey: 'copy.acquisition_support_page.m25',
              literal: false,
              item.value,
            ),
            activeColor: _green,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (checked) =>
                setState(() => current.readiness[item.key] = checked == true),
          ),
      ],
    ),
  };

  Widget _readinessInput(String key, String label) => _LabeledField(
    label: label,
    labelColor: _ink,
    unit: r'$ CAD',
    child: TextField(
      controller: controllers[key],
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        hint: SiteText(
          'Optional estimate',
          contentKey: 'copy.acquisition_support_page.field1',
          literal: true,
        ),
      ),
    ),
  );
}

// Retained temporarily for migration of earlier local Guide sessions.
// ignore: unused_element
class AcquisitionGuideSheet extends StatefulWidget {
  const AcquisitionGuideSheet({super.key, required this.foundation});
  final AcquisitionFoundation foundation;
  @override
  State<AcquisitionGuideSheet> createState() => _AcquisitionGuideSheetState();
}

class _AcquisitionGuideSheetState extends State<AcquisitionGuideSheet> {
  final input = TextEditingController();
  bool thinking = false;
  late final List<({bool user, String text})> messages;

  @override
  void initState() {
    super.initState();
    messages = [
      (
        user: false,
        text:
            'I want to understand you before I recommend anything. What outcome would make this acquisition successful three years after close?',
      ),
    ];
  }

  Future<void> _ask([String? prompt]) async {
    final question = (prompt ?? input.text).trim();
    if (question.isEmpty || thinking) return;
    final memory = List<String>.from(
      widget.foundation.readiness['guideMemory'] as List? ?? const [],
    )..add(question);
    widget.foundation.readiness['guideMemory'] = memory;
    await widget.foundation.save();
    setState(() {
      messages.add((user: true, text: question));
      input.clear();
      thinking = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    final lower = question.toLowerCase();
    String answer;
    if (memory.length == 1) {
      answer =
          'Got it. Now help me understand the constraint: how much capital must remain untouched after closing, and how involved do you want to be day to day?';
    } else if (memory.length == 2) {
      answer =
          'That changes the shape of a viable deal. One more thing before I form a view: which risk would you regret most—overpaying, operational complexity, unreliable earnings, or missing growth?';
    } else if (memory.length == 3) {
      answer =
          'I have enough context to start being useful. I’ll carry these priorities into your Blueprint, readiness actions, and future deal screens. Ask me about a target or opportunity and I’ll explain my reasoning—not just give a verdict.';
    } else if (lower.contains('next')) {
      answer = widget.foundation.readiness['proof'] != true
          ? 'Prepare proof of funds first, then validate debt capacity with a lender. Those two actions remove the biggest execution uncertainty.'
          : 'Your documentation is progressing. Screen a live opportunity and compare its price, economics, risk, and fit separately.';
    } else if (lower.contains('realistic') || lower.contains('afford')) {
      answer =
          'Your entered capital suggests an indicative acquisition capacity of ${_money(widget.foundation.capacity)}. Treat that as a planning range, not approval, until a lender validates leverage and debt service.';
    } else {
      answer =
          'A viable deal for you should fit ${_money(widget.foundation.minPrice)}–${_money(widget.foundation.maxPrice)}, meet at least ${widget.foundation.blueprint['minReturn']}% headline return, and respect this hard limit: ${widget.foundation.blueprint['limits']}.';
    }
    setState(() {
      messages.add((user: false, text: answer));
      thinking = false;
    });
  }

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: .88,
    child: Material(
      color: _ink,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.auto_awesome_rounded),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SiteText(
                        contentKey: 'copy.acquisition_support_page.m26',
                        literal: true,
                        'Acquisition Guide',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SiteText(
                        contentKey: 'copy.acquisition_support_page.m27',
                        literal: true,
                        'Personalized from your saved foundation',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _surface,
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SiteText(
                contentKey: 'copy.acquisition_support_page.m28',
                literal: false,
                widget.foundation.guideSummary,
                style: const TextStyle(color: _muted, height: 1.45),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  backgroundColor: _surface,
                  side: const BorderSide(color: _line),
                  label: const SiteText(
                    contentKey: 'copy.acquisition_support_page.11',
                    literal: true,
                    'Teach the Guide about me',
                    style: TextStyle(color: _lilac),
                  ),
                  onPressed: () => _ask(
                    'My main acquisition goal is long-term independence and durable cash flow.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  for (final message in messages)
                    Align(
                      alignment: message.user
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 620),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: message.user ? _green : _surface,
                          border: Border.all(color: _line),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SiteText(
                          contentKey: 'copy.acquisition_support_page.m29',
                          literal: false,
                          message.text,
                          style: TextStyle(color: Colors.white, height: 1.45),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (thinking)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _lilac,
                      ),
                    ),
                    SizedBox(width: 9),
                    SiteText(
                      contentKey: 'copy.acquisition_support_page.m30',
                      literal: true,
                      'Connecting this to your acquisition profile…',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    onSubmitted: _ask,
                    decoration: const InputDecoration(
                      hint: SiteText(
                        'Ask about your acquisition…',
                        contentKey: 'copy.acquisition_support_page.field2',
                        literal: true,
                      ),
                      hintStyle: TextStyle(color: _muted),
                      filled: true,
                      fillColor: _surface,
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: _green),
                  onPressed: thinking ? null : _ask,
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class AcquisitionFoundation {
  AcquisitionFoundation({
    required this.blueprint,
    required this.readiness,
    required this.dealScreen,
  });
  final Map<String, dynamic> blueprint;
  final Map<String, dynamic> readiness;
  final Map<String, dynamic> dealScreen;

  static const _key = 'acquisition_foundation_v1';
  static const _pendingKey = 'acquisition_foundation_pending_sync';
  static const _completedKey = 'acquisition_completed_modules';
  static final _defaults = {
    'blueprint': {
      'type': '',
      'geography': '',
      'minPrice': '',
      'maxPrice': '',
      'minReturn': '',
      'involvement': '',
      'industries': '',
      'limits': '',
      'stretch': '',
    },
    'readiness': {
      'equity': '',
      'reserves': '',
      'income': '',
      'credit': '',
      'proof': false,
      'tax': true,
      'resume': false,
      'entity': false,
      'lender': false,
    },
    'dealScreen': <String, dynamic>{},
  };

  static Future<AcquisitionFoundation> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    var data = raw == null
        ? jsonDecode(jsonEncode(_defaults)) as Map<String, dynamic>
        : jsonDecode(raw) as Map<String, dynamic>;
    const legacyBlueprint = {
      'type': 'Business Acquisition',
      'geography': 'British Columbia',
      'minPrice': '500000',
      'maxPrice': '2000000',
      'minReturn': '18',
      'involvement': 'Owner-operator',
      'industries': 'Home services, recurring revenue',
      'limits': 'No turnarounds; no single customer over 25%',
      'stretch': 'Adjacent industries with an experienced GM',
    };
    final blueprint = Map<String, dynamic>.from(data['blueprint'] as Map);
    final isLegacySeed = legacyBlueprint.entries.every(
      (entry) => '${blueprint[entry.key]}' == entry.value,
    );
    if (isLegacySeed) {
      data = jsonDecode(jsonEncode(_defaults)) as Map<String, dynamic>;
      await prefs.setString(_key, jsonEncode(data));
    }
    if (BackendService.user != null && prefs.getBool(_pendingKey) != true) {
      try {
        final cloud = await AccountService.loadAcquisitionFoundation();
        if (cloud != null && cloud.isNotEmpty) {
          data = cloud;
          if (cloud['completedModules'] is List)
            await prefs.setStringList(
              _completedKey,
              List<String>.from(cloud['completedModules'] as List),
            );
          await prefs.setString(_key, jsonEncode(data));
        }
      } catch (_) {
        // The local draft remains available if the profile migration is pending.
      }
    }
    final blueprintData = data['blueprint'] is Map
        ? Map<String, dynamic>.from(data['blueprint'] as Map)
        : Map<String, dynamic>.from(_defaults['blueprint']! as Map);
    final readinessData = data['readiness'] is Map
        ? Map<String, dynamic>.from(data['readiness'] as Map)
        : Map<String, dynamic>.from(_defaults['readiness']! as Map);
    final dealData = data['dealScreen'] is Map
        ? Map<String, dynamic>.from(data['dealScreen'] as Map)
        : <String, dynamic>{};
    final foundation = AcquisitionFoundation(
      blueprint: blueprintData,
      readiness: readinessData,
      dealScreen: dealData,
    );
    if (BackendService.user != null && prefs.getBool(_pendingKey) == true) {
      try {
        await foundation.syncPendingToAccount();
      } catch (_) {}
    }
    return foundation;
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(toJson()));
    await prefs.setBool(_pendingKey, true);
  }

  Map<String, dynamic> toJson() => {
    'blueprint': blueprint,
    'readiness': readiness,
    'dealScreen': dealScreen,
  };

  Future<void> saveForAccount(String module) async {
    await save();
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getStringList(_completedKey) ?? <String>[];
    if (!completed.contains(module)) completed.add(module);
    await prefs.setStringList(_completedKey, completed);
    await syncPendingToAccount();
  }

  Future<void> syncPendingToAccount() async {
    if (BackendService.user == null) throw StateError('Sign in required.');
    final prefs = await SharedPreferences.getInstance();
    await AccountService.saveAcquisitionFoundation(
      toJson(),
      completedModules: prefs.getStringList(_completedKey) ?? const [],
    );
    await prefs.setBool(_pendingKey, false);
  }

  double get minPrice => double.tryParse('${blueprint['minPrice']}') ?? 0;
  double get maxPrice => double.tryParse('${blueprint['maxPrice']}') ?? 0;
  double get capacity =>
      ((double.tryParse('${readiness['equity']}') ?? 0) +
          (double.tryParse('${readiness['reserves']}') ?? 0) * .5) *
      4;
  int get blueprintScore =>
      ((blueprint.values.where((value) => '$value'.trim().isNotEmpty).length /
                  blueprint.length) *
              100)
          .round();
  int get readinessScore {
    var score = 30;
    for (final key in ['proof', 'tax', 'resume', 'entity', 'lender']) {
      if (readiness[key] == true) score += 10;
    }
    final credit = '${readiness['credit']}'.toLowerCase();
    score += credit.contains('excellent')
        ? 20
        : credit.contains('good')
        ? 14
        : 7;
    return score.clamp(0, 100);
  }

  String get guideSummary =>
      'You are targeting ${blueprint['type'].toString().toLowerCase()} opportunities in ${blueprint['geography']}, between ${_money(minPrice)} and ${_money(maxPrice)}. ${readiness['proof'] == true ? 'Your documentation is progressing well.' : 'Proof of funds is your clearest readiness gap.'}';
}

class _ModuleScaffold extends StatelessWidget {
  const _ModuleScaffold({
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.currentStep,
    required this.onStepSelected,
    this.motionScroll,
    this.motionToggle,
    this.chapter = 0,
  });
  final int chapter;
  final ScrollController? motionScroll;
  final Widget? motionToggle;
  final String kicker, title, subtitle;
  final Widget child;
  final int currentStep;
  final ValueChanged<int> onStepSelected;
  @override
  Widget build(BuildContext context) => motionScroll != null
      ? _studio(context)
      : Scaffold(
          backgroundColor: motionScroll == null ? _cream : Colors.transparent,
          appBar: AppBar(
            toolbarHeight: 78,
            backgroundColor: const Color(0xFFF7F5F0),
            surfaceTintColor: Colors.transparent,
            foregroundColor: _ink,
            title: const HomeBrandButton(size: 58, dark: false),
            actions: [
              if (motionToggle != null) motionToggle!,
              const AppNavigationMenu(side: PlatformSide.business, dark: false),
              const SizedBox(width: 12),
            ],
          ),
          body: _backdrop(
            context,
            SingleChildScrollView(
              controller: motionScroll,
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 80),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: AcquisitionEditorialHeader(
                                studio: motionScroll != null,
                                steps: currentStep == 0
                                    ? const [
                                        "Questionnaire",
                                        "Deal screen",
                                        "Resources",
                                        "Buyer dashboard",
                                      ]
                                    : null,
                                currentStep: currentStep,
                                onSelected: onStepSelected,
                                kicker: kicker,
                                title: title,
                                subtitle: subtitle,
                                accent: currentStep == 0
                                    ? const Color(0xFF244E43)
                                    : const Color(0xFF40556D),
                              ),
                            ),
                            const SizedBox(height: 28),
                            child,
                          ],
                        ),
                      ),
                    ),
                  ),
                  const MembershipFooter(),
                ],
              ),
            ),
          ),
        );
  Widget _studio(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 72,
      title: const HomeBrandButton(size: 48, dark: false),
      actions: [motionToggle!, const AppNavigationMenu(dark: false)],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: AcquisitionStepBar(
            steps: currentStep == 0
                ? const [
                    "Questionnaire",
                    "Deal screen",
                    "Resources",
                    "Buyer dashboard",
                  ]
                : null,
            currentStep: currentStep,
            onSelected: onStepSelected,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: EditableColorCover(
                      wash: const Color(0xDDF0EDF4),
                      contentKey:
                          'image.acquisition_module.$currentStep.background',
                      original: AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 650),
                        color: const [
                          Color(0xFFF0EDF4),
                          Color(0xFFEBEFF8),
                          Color(0xFFF2ECF2),
                          Color(0xFFF0F0E8),
                        ][chapter],
                      ),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      controller: motionScroll,
                      padding: EdgeInsets.symmetric(
                        horizontal: box.maxWidth < 650 ? 22 : 64,
                        vertical: box.maxWidth < 650 ? 30 : 50,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 740),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SiteText(
                                title,
                                contentKey:
                                    'copy.acquisition_editorial_header.m2',
                                literal: false,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF62596D),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SiteText(
                                subtitle,
                                contentKey:
                                    'copy.acquisition_editorial_header.m3',
                                literal: false,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF756D7D),
                                ),
                              ),
                              const SizedBox(height: 38),
                              child,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
  Widget _backdrop(BuildContext context, Widget child) => motionScroll == null
      ? FixedEditorialBackground(
          contentKey: 'image.acquisition_module.$currentStep.background',
          imagePath: 'assets/images/commercial-atrium.jpg',
          wash: _cream,
          washOpacity: .34,
          child: child,
        )
      : SiteParallaxImage(
          controller: motionScroll!,
          contentKey: 'image.acquisition_module.$currentStep.background',
          asset: 'assets/images/affinity-reflection-facade.jpg',
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 650),
            color: [
              const Color(0xDDE0EEE8),
              const Color(0xDDE0EAF4),
              const Color(0xDDEBE2F1),
              const Color(0xDDF0E9DC),
            ][chapter],
            child: child,
          ),
        );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.unit,
    this.labelColor = const Color(0xFFE2E2EA),
  });
  final String label;
  final String? unit;
  final Color labelColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: SiteText(
              contentKey: 'copy.acquisition_support_page.m31',
              literal: false,
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (unit != null)
            SiteText(
              contentKey: 'copy.acquisition_support_page.m32',
              literal: false,
              unit!,
              style: const TextStyle(
                color: _green,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}

class _GuidedQuestion extends StatelessWidget {
  const _GuidedQuestion({
    required this.title,
    this.plain = false,
    required this.copy,
    required this.children,
  });

  final bool plain;
  final String title;
  final String copy;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: plain
        ? EdgeInsets.zero
        : const EdgeInsets.symmetric(horizontal: 34, vertical: 40),
    decoration: plain
        ? null
        : BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFD5E3DF)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x16234F48),
                blurRadius: 36,
                offset: Offset(0, 16),
              ),
            ],
          ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SiteText(
          contentKey: 'copy.acquisition_support_page.m33',
          literal: false,
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 32,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: 12),
        SiteText(
          contentKey: 'copy.acquisition_support_page.m34',
          literal: false,
          copy,
          style: const TextStyle(color: Color(0xFF626270), height: 1.55),
        ),
        const SizedBox(height: 28),
        Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFFAF9F6),
              hintStyle: const TextStyle(color: Color(0xFF898995)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFD8DDE8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFD8DDE8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: _green, width: 2),
              ),
            ),
            textTheme: Theme.of(
              context,
            ).textTheme.apply(bodyColor: _ink, displayColor: _ink),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: _ink),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1) const SizedBox(height: 18),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

String _money(num value) =>
    '\$${value.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
