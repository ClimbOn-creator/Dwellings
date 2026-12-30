import '../models/discover_question_references.dart';
import 'package:flutter/material.dart';
import '../models/discover_question_journey.dart';
import '../models/learning_track_content.dart';
import '../services/site_content_service.dart';
import '../services/learning_profile_service.dart';
import 'site_copy_text.dart';

const _ink = Color(0xFF133036);
const _teal = Color(0xFF104D59);
const _wash = Color(0xFFE5F1F2);
const _coral = Color(0xFFFFE7DE);

/// Question-led Discover. Only explicit profile answers enter the profile store.
/// Practice, hover, help and feedback remain transient and account-scoped.
class DiscoverQuestionJourney extends StatefulWidget {
  const DiscoverQuestionJourney({
    super.key,
    required this.controller,
    required this.screenId,
    required this.onNavigate,
    required this.onPrepare,
  });
  final LearningProfileController controller;
  final String screenId;
  final ValueChanged<String> onNavigate;
  final VoidCallback onPrepare;
  @override
  State<DiscoverQuestionJourney> createState() =>
      _DiscoverQuestionJourneyState();
}

class _DiscoverQuestionJourneyState extends State<DiscoverQuestionJourney> {
  final _scroll = ScrollController();
  final _practice = <String, String>{};
  final _sort = <String, Map<String, String>>{};
  final _recent = <String, String>{};
  String? _hovered, _focused, _owner, _limitMessage;
  DiscoverQuestion get q => discoverQuestion(widget.screenId);
  DiscoverStop? get _stop => discoverStop(widget.screenId);
  bool _editingProfile = false;

  List<String> get _pageIds => [
    for (final stop in discoverStops) stop.id,
    'summary',
  ];

  LearningProfileController get c => widget.controller;
  static const track = LearningTrack.buying;

  @override
  void initState() {
    super.initState();
    _owner = c.repository.userId;
    c.addListener(_profileChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) c.load(track);
    });
  }

  void _profileChanged() {
    if (_owner != c.repository.userId) {
      _owner = c.repository.userId;
      _practice.clear();
      _sort.clear();
      _recent.clear();
      _hovered = null;
      _focused = null;
      _limitMessage = null;
    }
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant DiscoverQuestionJourney oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != c) {
      oldWidget.controller.removeListener(_profileChanged);
      c.addListener(_profileChanged);
      _profileChanged();
    }
    if (oldWidget.screenId != widget.screenId) {
      _editingProfile =
          oldWidget.screenId == 'summary' &&
          _stop == null &&
          widget.screenId != 'summary';
      _hovered = null;
      _focused = null;
      _limitMessage = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    c.removeListener(_profileChanged);
    _scroll.dispose();
    super.dispose();
  }

  Widget copy(
    String key,
    String fallback, {
    double size = 16,
    bool bold = false,
    Color color = _ink,
  }) => SiteCopyText(
    key,
    fallback,
    style: TextStyle(
      color: color,
      fontSize: size,
      height: 1.55,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    ),
  );

  List<String> get _selected => q.kind == DiscoverQuestionKind.profile
      ? c.profile(track).choices(q.profileKey!)
      : [?_practice[q.id]];

  void _select(DiscoverAnswer answer) {
    if (q.kind == DiscoverQuestionKind.profile) {
      if (!c.ready(track) || c.busy(track)) return;
      final old = _selected;
      final next = q.prompt.toggle(old, answer.id);
      setState(() {
        _recent[q.id] = answer.id;
        _limitMessage =
            old.length >= q.limit &&
                !old.contains(answer.id) &&
                next.length == old.length &&
                next.every(old.contains)
            ? 'You have chosen ${q.limit}. Remove one before adding another.'
            : null;
      });
      c.answer(track, q.profileKey!, next, q.sourceLesson);
    } else {
      setState(() {
        _practice[q.id] = answer.id;
        _recent[q.id] = answer.id;
      });
    }
  }

  Future<void> _continue() async {
    if (c.busy(track)) return;
    final id = widget.screenId;
    final owner = c.repository.userId;
    if (c.ready(track)) {
      c.complete(track, 'discover.journey.$id', true);
      if (c.dirty(track) && !await c.save(track)) return;
    } else if (_needsProfile) {
      return;
    }
    if (!mounted || owner != c.repository.userId || widget.screenId != id) {
      return;
    }
    if (id == 'summary') {
      widget.onPrepare();
    } else if (_editingProfile) {
      widget.onNavigate('summary');
    } else {
      final pages = _navigationIds;
      widget.onNavigate(pages[pages.indexOf(id) + 1]);
    }
  }

  bool get _needsProfile =>
      _stop == null &&
      (q.kind == DiscoverQuestionKind.profile ||
          q.kind == DiscoverQuestionKind.reflection);

  List<String> get _navigationIds => _stop != null || q.id == 'summary'
      ? _pageIds
      : [for (final question in discoverQuestions) question.id];

  Widget _title() {
    if (_stop case final stop?) {
      return copy(
        'learning.discover.stop.${stop.id}.title',
        stop.title,
        size: 30,
        bold: true,
      );
    }
    if (q.kind == DiscoverQuestionKind.summary) {
      return copy(
        'learning.discover.summary.title',
        'That’s Discover. Here is what you know about yourself so far.',
        size: 30,
        bold: true,
      );
    }
    return copy(q.questionCopyKey, q.question, size: 30, bold: true);
  }

  @override
  Widget build(BuildContext context) => Material(
    key: const Key('learning-reading-surface'),
    color: Colors.white,
    child: LayoutBuilder(
      builder: (context, bounds) {
        final inset = bounds.maxWidth < 600 ? 20.0 : 36.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Scrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  key: const Key('discover-question-scroll'),
                  padding: EdgeInsets.symmetric(
                    horizontal: inset,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _title()),
                              if (q.kind != DiscoverQuestionKind.summary) ...[
                                const SizedBox(width: 16),
                                IconButton.filled(
                                  key: const Key('discover-reading-help'),
                                  tooltip: 'Read the relevant article',
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFFFC643D),
                                    foregroundColor: _ink,
                                  ),
                                  onPressed: _openHelp,
                                  icon: const Icon(
                                    Icons.question_mark,
                                    size: 26,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (_stop == null && q.helper.isNotEmpty)
                            copy(
                              '${q.copyPrefix}.helper',
                              q.helper,
                              color: const Color(0xFF546B70),
                            ),
                          if (_stop == null &&
                              q.kind == DiscoverQuestionKind.profile &&
                              q.limit > 1 &&
                              q.helper.isEmpty)
                            Text(
                              'Choose up to ${q.limit}. You can skip or change this later.',
                              style: const TextStyle(color: _ink),
                            ),
                          const SizedBox(height: 24),
                          if (c.busy(track)) const LinearProgressIndicator(),
                          if (c.error(track) case final error?) ...[
                            _notice(error),
                            if (!c.ready(track))
                              TextButton(
                                onPressed: () => c.load(track),
                                child: const Text('Retry loading answers'),
                              )
                            else
                              TextButton(
                                onPressed: _reload,
                                child: const Text('Review saved version'),
                              ),
                          ],
                          if (_stop case final stop?)
                            _stopQuestions(stop)
                          else if (q.kind == DiscoverQuestionKind.summary)
                            _summary()
                          else if (q.kind == DiscoverQuestionKind.reflection)
                            _reflection()
                          else if (q.kind == DiscoverQuestionKind.sort)
                            _sorting()
                          else ...[
                            _answers(),
                            if (_limitMessage case final message?)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: _notice(message),
                              ),
                            const SizedBox(height: 22),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 120),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: _explanation(),
                                ),
                              ),
                            ),
                          ],
                          if (_stop == null &&
                              q.always.isNotEmpty &&
                              (q.kind != DiscoverQuestionKind.sort ||
                                  _sort[q.id]?.length == q.answers.length))
                            Padding(
                              padding: const EdgeInsets.only(top: 22),
                              child: copy('${q.copyPrefix}.always', q.always),
                            ),
                          const SizedBox(height: 24),
                          if (_stop == null)
                            const Text(
                              'Profile answers are private and optional. Quick checks are for learning, not a readiness score.',
                              style: TextStyle(
                                color: Color(0xFF546B70),
                                fontSize: 13,
                              ),
                            ),
                          if (c.dirty(track))
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: c.busy(track)
                                    ? null
                                    : () => c.save(track),
                                child: const Text('Save answers'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _navigationFooter(inset),
          ],
        );
      },
    ),
  );

  Widget _stopQuestions(DiscoverStop stop) {
    final responseKey = stop.responseKey;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        copy('${stop.copyPrefix}.prompt', stop.prompt, size: 23, bold: true),
        const SizedBox(height: 16),
        _PrivateReflection(
          key: ValueKey((c.repository.userId, responseKey)),
          value: c.profile(track).note(responseKey),
          hint: 'Write a private response (optional)',
          enabled: c.ready(track) && !c.busy(track),
          onChanged: (value) => c.answer(
            track,
            responseKey,
            value,
            'discover.journey.${stop.id}',
          ),
        ),
        if (stop.check case final check?) ...[
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'Quick check',
            style: TextStyle(color: _teal, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          copy(
            '${stop.copyPrefix}.check.question',
            check.question,
            size: 19,
            bold: true,
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            key: ValueKey('discover-stop-check-${stop.id}'),
            tilePadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: const Text('Show suggested answer'),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: copy(
                  '${stop.copyPrefix}.check.feedback',
                  check.feedback,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _navigationFooter(double inset) {
    final pages = _navigationIds;
    final index = pages.indexOf(widget.screenId);
    return DecoratedBox(
      key: const Key('discover-navigation-footer'),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFD9E5E6))),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset, vertical: 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: _editingProfile
                      ? () => widget.onNavigate('summary')
                      : index > 0
                      ? () => widget.onNavigate(pages[index - 1])
                      : null,
                  child: const Text('Back'),
                ),
                if (widget.screenId != 'summary')
                  IconButton(
                    tooltip: 'My learning profile',
                    onPressed: () => widget.onNavigate('summary'),
                    icon: const Icon(Icons.tune, color: _teal),
                  ),
                Flexible(
                  flex: 3,
                  child: FilledButton(
                    key: const Key('discover-continue'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onPressed:
                        c.busy(track) || (_needsProfile && !c.ready(track))
                        ? null
                        : _continue,
                    child: Text(
                      q.kind == DiscoverQuestionKind.summary
                          ? 'Continue to Prepare'
                          : _editingProfile
                          ? 'Save and return'
                          : 'Continue',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _answers() => LayoutBuilder(
    builder: (context, bounds) {
      final cards = q.id == 'meet-buyers';
      final columns = cards
          ? (bounds.maxWidth >= 640 ? 3 : 1)
          : (bounds.maxWidth >= 580 ? 2 : 1);
      final width = (bounds.maxWidth - 12 * (columns - 1)) / columns;
      if (cards && columns == 3) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _answerTile(q.answers[i], true)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _answerTile(q.answers.last, false),
          ],
        );
      }
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (var i = 0; i < q.answers.length; i++)
            SizedBox(
              width: cards && i == 3 ? bounds.maxWidth : width,
              child: _answerTile(q.answers[i], cards && i < 3),
            ),
        ],
      );
    },
  );

  Widget _answerTile(DiscoverAnswer answer, bool buyerCard) {
    final selected = _selected.contains(answer.id);
    final enabled =
        q.kind != DiscoverQuestionKind.profile ||
        (c.ready(track) && !c.busy(track));
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = answer.id),
      onExit: (_) => setState(() {
        if (_hovered == answer.id) _hovered = null;
      }),
      child: Focus(
        onFocusChange: (focus) => setState(() {
          if (focus) {
            _focused = answer.id;
          } else if (_focused == answer.id) {
            _focused = null;
          }
        }),
        child: Semantics(
          selected: selected,
          child: Material(
            color: selected || buyerCard ? _wash : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(buyerCard ? 18 : 12),
              side: BorderSide(
                color: selected ? _teal : const Color(0xFFBED4D8),
                width: selected ? 2 : 1.4,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('discover-answer-${q.id}-${answer.id}'),
              onTap: enabled ? () => _select(answer) : null,
              child: Padding(
                padding: EdgeInsets.all(buyerCard ? 18 : 16),
                child: buyerCard
                    ? _buyer(answer)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (q.kind != DiscoverQuestionKind.explore) ...[
                            Icon(
                              selected
                                  ? Icons.check_circle
                                  : (q.limit > 1 &&
                                            q.kind ==
                                                DiscoverQuestionKind.profile
                                        ? Icons.check_box_outline_blank
                                        : Icons.radio_button_unchecked),
                              color: _teal,
                              size: 21,
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: copy(
                              q.choiceCopyKey(answer),
                              answer.label,
                              bold: selected,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buyer(DiscoverAnswer answer) {
    final name = switch (answer.id) {
      'johnny' => 'Johnny',
      'sarah' => 'Sarah',
      _ => 'David',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 116,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            switch (answer.id) {
              'johnny' => Icons.plumbing,
              'sarah' => Icons.laptop_mac,
              _ => Icons.factory,
            },
            size: 74,
            color: _teal,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: const TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        // The complete label stays under its permanent choice slot.
        copy(q.choiceCopyKey(answer), answer.label, size: 15),
        const SizedBox(height: 12),
        copy(
          '${q.copyPrefix}.explanation.${answer.id}',
          answer.explanation,
          size: 14,
        ),
      ],
    );
  }

  Widget _explanation() {
    final id = _hovered ?? _focused ?? _recent[q.id] ?? _selected.firstOrNull;
    final options = q.answers.where((a) => a.id == id);
    if (options.isEmpty) return const SizedBox.shrink();
    final answer = options.first;
    final committed = _practice[q.id] == answer.id;
    final heading = q.kind == DiscoverQuestionKind.quickCheck && committed
        ? (answer.correct ? 'That’s right' : 'Not quite')
        : answer.label;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('discover-answer-explanation'),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: _coral,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (q.kind == DiscoverQuestionKind.quickCheck && committed)
              Text(
                heading,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              )
            else
              copy(q.choiceCopyKey(answer), heading, size: 18, bold: true),
            const SizedBox(height: 8),
            copy(
              '${q.copyPrefix}.explanation.${answer.id}',
              answer.explanation,
            ),
          ],
        ),
      ),
    );
  }

  Widget _reflection() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _reflectionField(
        'discover.personal_limits',
        'limits',
        'What are you not willing to contribute to a business?',
        'For example: weekends, or relocating my family.',
      ),
      const SizedBox(height: 24),
      _reflectionField(
        'discover.three_year_picture',
        'future',
        'How do you see yourself 3 years from now?',
        'A sentence is enough.',
      ),
    ],
  );
  Widget _reflectionField(
    String id,
    String slot,
    String title,
    String hint,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      copy('learning.discover.reflection.$slot.title', title, bold: true),
      const SizedBox(height: 10),
      _PrivateReflection(
        key: ValueKey('${c.repository.userId}-$id'),
        value: c.profile(track).note(id),
        hint: SiteContentService.text(
          'learning.discover.reflection.$slot.hint',
          hint,
        ),
        enabled: c.ready(track) && !c.busy(track),
        onChanged: (value) =>
            c.answer(track, id, value, 'discover.journey.limits-future'),
      ),
      if (c.profile(track).note(id).isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: copy(
            'learning.discover.reflection.$slot.feedback',
            slot == 'limits'
                ? 'Knowing your limits is a good starting point. Use them to rule out businesses that would not fit you.'
                : 'Keep this picture in mind. You can shape what you buy and how you run it so that it moves you in this direction.',
          ),
        ),
    ],
  );

  Widget _sorting() {
    final values = _sort[q.id] ?? const <String, String>{};
    return Column(
      children: [
        for (final answer in q.answers) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                copy(q.choiceCopyKey(answer), answer.label, bold: true),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    for (final value in ['strength', 'challenge'])
                      ChoiceChip(
                        key: ValueKey('discover-sort-${answer.id}-$value'),
                        label: Text(
                          value == 'strength' ? 'Strength' : 'Challenge',
                        ),
                        selected: values[answer.id] == value,
                        selectedColor: _wash,
                        onSelected: (_) => setState(() {
                          _sort.putIfAbsent(q.id, () => {})[answer.id] = value;
                        }),
                      ),
                  ],
                ),
                if (values.containsKey(answer.id))
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _coral,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            values[answer.id] == answer.sort
                                ? 'That’s right'
                                : 'More often a ${answer.sort}',
                            style: const TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          copy(
                            '${q.copyPrefix}.explanation.${answer.id}',
                            answer.explanation,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFD9E5E6)),
        ],
      ],
    );
  }

  Widget _summary() {
    final p = c.profile(track);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Tap a line to change it. Unanswered questions stay optional.',
          style: TextStyle(color: _ink),
        ),
        const SizedBox(height: 18),
        for (final screen in discoverQuestions.where(
          (s) =>
              s.profileKey != null || s.kind == DiscoverQuestionKind.reflection,
        ))
          ListTile(
            key: ValueKey('discover-summary-${screen.id}'),
            contentPadding: EdgeInsets.zero,
            title: screen.profileLabel.isEmpty
                ? const Text(
                    'My limits and my 3-year picture',
                    style: TextStyle(color: _ink, fontWeight: FontWeight.bold),
                  )
                : copy(
                    '${screen.copyPrefix}.profileLabel',
                    screen.profileLabel,
                    bold: true,
                  ),
            subtitle: Text(
              _summaryValue(screen, p),
              style: const TextStyle(color: Color(0xFF546B70)),
            ),
            trailing: const Icon(Icons.edit_outlined, color: _teal, size: 20),
            onTap: () => widget.onNavigate(screen.id),
          ),
        for (final stop in discoverStops)
          if (p.note(stop.responseKey).trim().isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: copy('${stop.copyPrefix}.prompt', stop.prompt, bold: true),
              subtitle: Text(p.note(stop.responseKey)),
              trailing: const Icon(Icons.edit_outlined, color: _teal, size: 20),
              onTap: () => widget.onNavigate(stop.id),
            ),
        const Divider(height: 36),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Personalize my learning suggestions'),
          subtitle: const Text(
            'Opt in to use my stated preferences. Answers are not shared with professionals.',
          ),
          value: p.personalize,
          onChanged: c.ready(track) && !c.busy(track)
              ? (v) => c.personalize(track, v)
              : null,
        ),
        TextButton(
          onPressed: c.ready(track) && !c.busy(track) ? _clear : null,
          child: const Text(
            'Clear profile answers and turn off personalization',
          ),
        ),
      ],
    );
  }

  String _summaryValue(DiscoverQuestion screen, LearningProfile profile) {
    final value = screen.kind == DiscoverQuestionKind.reflection
        ? [
            if (profile.note('discover.personal_limits').isNotEmpty)
              'Limits: ${profile.note('discover.personal_limits')}',
            if (profile.note('discover.three_year_picture').isNotEmpty)
              '3-year picture: ${profile.note('discover.three_year_picture')}',
          ].join('\n')
        : profile
              .choices(screen.profileKey!)
              .map(
                (id) =>
                    screen.answers
                        .where((a) => a.id == id)
                        .firstOrNull
                        ?.label ??
                    'Previously saved preference',
              )
              .join(', ');
    return value.isEmpty ? 'Not answered yet' : value;
  }

  Widget _notice(String text) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _coral,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(text, style: const TextStyle(color: _ink)),
  );

  Future<void> _reload() async {
    final reload = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load saved answers?'),
        content: const Text(
          'Your current draft will be replaced by the saved version.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep draft'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Load saved answers'),
          ),
        ],
      ),
    );
    if (reload == true && mounted) await c.load(track, reload: true);
  }

  Future<void> _clear() async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear answers for Buying a Business?'),
        content: const Text(
          'This clears profile answers and notes and turns off personalization. Lesson progress stays. Save to confirm.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear answers'),
          ),
        ],
      ),
    );
    if (clear == true && mounted) {
      _recent.clear();
      c.clear(track);
    }
  }

  void _openHelp() {
    final question = q;
    final stop = _stop;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close article',
      barrierColor: const Color(0x700C252B),
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      pageBuilder: (context, _, _) => SafeArea(
        minimum: const EdgeInsets.fromLTRB(44, 12, 12, 12),
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Material(
              key: const Key('discover-reading-overlay'),
              elevation: 18,
              shadowColor: const Color(0x70133036),
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: _DiscoverArticlePanel(
                question: question,
                stop: stop,
                onClose: () => Navigator.pop(context),
                copy: copy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _CopyBuilder =
    Widget Function(
      String key,
      String fallback, {
      double size,
      bool bold,
      Color color,
    });

class _DiscoverArticlePanel extends StatefulWidget {
  const _DiscoverArticlePanel({
    super.key,
    required this.question,
    required this.stop,
    required this.onClose,
    required this.copy,
  });
  final DiscoverQuestion question;
  final DiscoverStop? stop;
  final VoidCallback onClose;
  final _CopyBuilder copy;
  @override
  State<_DiscoverArticlePanel> createState() => _DiscoverArticlePanelState();
}

class _DiscoverArticlePanelState extends State<_DiscoverArticlePanel> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final inset = MediaQuery.sizeOf(context).width < 600 ? 22.0 : 36.0;
    return Material(
      color: const Color(0xFFF1F8F8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 8, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Read and explore',
                    style: TextStyle(
                      color: _teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('discover-close-article'),
                  tooltip: 'Close article',
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                key: const Key('discover-article-scroll'),
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(inset, 12, inset, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.stop case final stop?)
                      _stopArticle(stop)
                    else
                      _fullArticle(q),

                    if (q.id == 'meet-buyers') ...[
                      const SizedBox(height: 32),
                      const Divider(),
                      const SizedBox(height: 24),
                      widget.copy(
                        'learning.track.buying.discover.title',
                        learningTrackCopy['learning.track.buying.discover.title']!,
                        size: 22,
                        bold: true,
                      ),
                      const SizedBox(height: 12),
                      widget.copy(
                        'learning.track.buying.discover.body',
                        learningTrackCopy['learning.track.buying.discover.body']!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stopArticle(DiscoverStop stop) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      widget.copy(
        'learning.discover.stop.${stop.id}.title',
        stop.title,
        size: 28,
        bold: true,
      ),
      for (final topic in discoverQuestions.where(
        (topic) =>
            topic.stopId == stop.id &&
            topic.kind != DiscoverQuestionKind.summary,
      )) ...[
        const SizedBox(height: 24),
        Text(topic.number, style: const TextStyle(color: _teal)),
        widget.copy(
          '${topic.copyPrefix}.screenTitle',
          topic.title,
          size: 22,
          bold: true,
        ),
        const SizedBox(height: 12),
        _topicReading(topic),
      ],
    ],
  );

  Widget _topicReading(DiscoverQuestion topic) {
    final prefix = 'learning.curriculum.buying.discover.${topic.articleId}';
    final reference = discoverQuestionReferences[topic.id];
    final article = topic.article;
    final hasPublishedArticle = [
      '$prefix.title',
      '$prefix.body',
      '$prefix.example',
      for (var i = 0; i < article.steps.length; i++) '$prefix.step.$i',
    ].any((key) => SiteContentService.published(key) != null);
    if (reference == null || hasPublishedArticle) {
      return _fullArticle(topic);
    }
    return widget.copy('${topic.copyPrefix}.reference', reference);
  }

  Widget _fullArticle(DiscoverQuestion question) {
    final article = question.article;
    final prefix = 'learning.curriculum.buying.discover.${article.id}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.copy('$prefix.title', article.title, size: 24, bold: true),
        const SizedBox(height: 18),
        widget.copy('$prefix.body', article.body),
        if (article.example case final example?) ...[
          const SizedBox(height: 24),
          widget.copy('$prefix.example', example),
        ],
        for (var i = 0; i < article.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: widget.copy('$prefix.step.$i', article.steps[i], bold: true),
          ),
      ],
    );
  }
}

class _PrivateReflection extends StatefulWidget {
  const _PrivateReflection({
    super.key,
    required this.value,
    required this.hint,
    required this.enabled,
    required this.onChanged,
  });
  final String value, hint;
  final bool enabled;
  final ValueChanged<String> onChanged;
  @override
  State<_PrivateReflection> createState() => _PrivateReflectionState();
}

class _PrivateReflectionState extends State<_PrivateReflection> {
  late final _text = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(covariant _PrivateReflection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_text.text != widget.value) _text.text = widget.value;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    enabled: widget.enabled,
    maxLength: 800,
    minLines: 3,
    maxLines: 5,
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      hintText: widget.hint,
      border: const OutlineInputBorder(),
    ),
  );
}
