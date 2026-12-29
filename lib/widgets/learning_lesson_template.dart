import 'package:flutter/material.dart';
import '../models/learning_curriculum.dart';
import '../models/learning_track_content.dart';
import '../services/learning_profile_service.dart';
import 'learning_question_bubble.dart';
import 'learning_reading_passage.dart';
import 'site_copy_text.dart';

/// Shared layout for every Learning stage. Private controls never use SiteCopyText.
class LearningLessonTemplate extends StatefulWidget {
  const LearningLessonTemplate({
    super.key,
    required this.track,
    required this.section,
    required this.lesson,
    required this.controller,
    required this.onNext,
    required this.onResources,
  });
  final LearningTrack track;
  final String section;
  final LearningLesson lesson;
  final LearningProfileController controller;
  final VoidCallback onNext, onResources;
  @override
  State<LearningLessonTemplate> createState() => _LearningLessonTemplateState();
}

class _LearningLessonTemplateState extends State<LearningLessonTemplate> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LearningLessonTemplate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.track != oldWidget.track ||
        widget.controller != oldWidget.controller) {
      _load();
    }
  }

  void _load() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.controller.load(widget.track);
  });
  Widget _text(
    String slot,
    String fallback, {
    double size = 16,
    bool bold = false,
  }) => SiteCopyText(
    slot,
    fallback,
    style: TextStyle(
      color: Colors.black,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      fontSize: size,
      height: 1.6,
    ),
  );
  String get _prefix =>
      'learning.curriculum.${widget.track.name}.${widget.section}.${widget.lesson.id}';
  String get _lessonKey => '${widget.section}.${widget.lesson.id}';

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      final track = widget.track;
      final p = c.profile(track);
      final enabled = c.ready(track) && !c.busy(track);
      final lesson = widget.lesson;
      final hasArticle =
          !lesson.overview ||
          (track == LearningTrack.buying && widget.section == 'discover');
      return Material(
        key: const Key('learning-reading-surface'),
        color: Colors.white,
        child: Scrollbar(
          controller: _scroll,
          child: SingleChildScrollView(
            controller: _scroll,
            key: ValueKey('learning-lesson-scroll-${track.name}-$_lessonKey'),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _text(
                          'learning.track.${track.name}.label',
                          track.label,
                          bold: true,
                        ),
                        TextButton.icon(
                          onPressed: () => _showProfile(context),
                          icon: const Icon(Icons.tune, color: Colors.black),
                          label: const Text(
                            'My learning profile',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    if (lesson.overview) ...[
                      _text(
                        'learning.track.${track.name}.${widget.section}.title',
                        learningTrackCopy['learning.track.${track.name}.${widget.section}.title'] ??
                            lesson.title,
                        size: 32,
                        bold: true,
                      ),
                      const SizedBox(height: 18),
                      _text(
                        'learning.track.${track.name}.${widget.section}.body',
                        learningTrackCopy['learning.track.${track.name}.${widget.section}.body'] ??
                            lesson.body,
                        size: 18,
                      ),
                      const SizedBox(height: 36),
                    ],
                    if (hasArticle) ...[
                      _text(
                        '$_prefix.title',
                        lesson.title,
                        size: lesson.overview ? 26 : 34,
                        bold: true,
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i <= lesson.prompts.length; i++) ...[
                        LearningReadingPassage(
                          key: ValueKey('learning-passage-$_lessonKey-$i'),
                          contentKey: '$_prefix.body',
                          fallback: lesson.body,
                          index: i,
                          count: lesson.prompts.length + 1,
                        ),
                        if (i < lesson.prompts.length) ...[
                          if (learningQuestionContext[lesson.prompts[i].id]
                              case final context?)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: _text(
                                'learning.question.${lesson.prompts[i].id}.context',
                                context,
                                size: 17,
                              ),
                            ),
                          _question(lesson.prompts[i], enabled, variant: i),
                        ],
                      ],
                      if (lesson.steps.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            for (var i = 0; i < lesson.steps.length; i++)
                              Container(
                                width: 310,
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8F8FA),
                                  border: Border.all(
                                    color: const Color(0xFFE8E7EE),
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${i + 1}'.padLeft(2, '0'),
                                      style: const TextStyle(
                                        color: Color(0xFF686079),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    _text(
                                      '$_prefix.step.$i',
                                      lesson.steps[i],
                                      bold: true,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (lesson.example != null) ...[
                        const SizedBox(height: 36),
                        Container(
                          padding: const EdgeInsets.only(left: 24),
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: Color(0xFFD9CFF1),
                                width: 3,
                              ),
                            ),
                          ),
                          child: _text(
                            '$_prefix.example',
                            lesson.example!,
                            size: 18,
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 28),
                    _text(
                      'learning.template.privacy',
                      'Your answers are private to your account. Every question is optional. Save to return later; you can change your answers at any time.',
                      size: 14,
                    ),
                    const SizedBox(height: 16),
                    if (!c.signedIn)
                      const Text(
                        'Sign in with Google to save answers.',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (c.busy(track)) const LinearProgressIndicator(),
                    if (c.error(track) != null)
                      _panel(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.error(track)!,
                              style: const TextStyle(color: Colors.black),
                            ),
                            if (!c.ready(track))
                              TextButton(
                                onPressed: () => c.load(track),
                                child: const Text('Retry loading'),
                              )
                            else
                              TextButton(
                                onPressed: () => _reload(context),
                                child: const Text(
                                  'Review saved version (replace this draft)',
                                ),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 28),
                    const Divider(color: Color(0xFFE6E5EC)),
                    const SizedBox(height: 20),
                    _text(
                      'learning.template.next',
                      'Your next step',
                      size: 24,
                      bold: true,
                    ),
                    const SizedBox(height: 12),
                    _text('$_prefix.next', lesson.nextStep, size: 18),
                    const SizedBox(height: 20),
                    LearningNoteField(
                      key: ValueKey(
                        '${c.repository.userId}-${track.name}-$_lessonKey',
                      ),
                      value: p.note('$_lessonKey.next_action'),
                      enabled: enabled,
                      onChanged: (value) => c.answer(
                        track,
                        '$_lessonKey.next_action',
                        value,
                        _lessonKey,
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Mark this lesson complete',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Progress only; this does not verify readiness.',
                      ),
                      value: p.completed.contains(_lessonKey),
                      onChanged: enabled
                          ? (v) => c.complete(track, _lessonKey, v ?? false)
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: enabled && c.dirty(track)
                              ? () => c.save(track)
                              : null,
                          child: const Text('Save answers'),
                        ),
                        if (c.dirty(track))
                          const Text(
                            'Unsaved changes — kept while you browse lessons.',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        else if (c.ready(track))
                          const Text('Your profile is up to date.'),
                        OutlinedButton(
                          onPressed: widget.onNext,
                          child: const Text('Next lesson →'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 64),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _question(LearningPrompt prompt, bool enabled, {int? variant}) {
    final c = widget.controller;
    final selected = c.profile(widget.track).choices(prompt.id);
    final shape =
        variant ??
        discoverLessons
            .expand((l) => l.prompts)
            .toList()
            .indexWhere((p) => p.id == prompt.id);
    return LayoutBuilder(
      builder: (context, bounds) => Align(
        alignment: shape.isEven ? Alignment.centerLeft : Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: bounds.maxWidth < 700 ? 1 : (shape % 3 == 1 ? .94 : 1),
          child: LearningQuestionBubble(
            key: ValueKey('learning-question-bubble-${prompt.id}'),
            variant: shape,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _text(
                  'learning.question.${prompt.id}.title',
                  prompt.title,
                  size: 23,
                  bold: true,
                ),
                const SizedBox(height: 6),
                Text(
                  prompt.limit == 1
                      ? 'Choose one, or skip.'
                      : 'Choose up to ${prompt.limit}, or skip.',
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (final choice in prompt.choices)
                      FilterChip(
                        key: ValueKey('answer-${prompt.id}-${choice.id}'),
                        label: _text(
                          'learning.question.${prompt.id}.option.${choice.id}',
                          choice.label,
                          size: 14,
                          bold: true,
                        ),
                        selected: selected.contains(choice.id),
                        backgroundColor: Colors.white.withValues(alpha: .76),
                        disabledColor: Colors.white.withValues(alpha: .6),
                        selectedColor: const Color(0xFFE4D9FA),
                        checkmarkColor: Colors.black,
                        side: BorderSide(
                          color: selected.contains(choice.id)
                              ? const Color(0xFF7F6D9E)
                              : const Color(0xFFCCC7D8),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        onSelected: enabled
                            ? (_) => c.answer(
                                widget.track,
                                prompt.id,
                                prompt.toggle(selected, choice.id),
                                _lessonKeyFor(prompt),
                              )
                            : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _lessonKeyFor(LearningPrompt prompt) {
    for (final lesson in discoverLessons) {
      if (lesson.prompts.any((q) => q.id == prompt.id)) {
        return 'discover.${lesson.id}';
      }
    }
    return _lessonKey;
  }

  Widget _panel(Widget child) => Material(
    color: Colors.white.withValues(alpha: .94),
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );

  Future<void> _reload(BuildContext context) async {
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load the saved version?'),
        content: const Text(
          'This replaces unsaved answers in this track with the last saved profile.',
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
    if (replace == true) {
      await widget.controller.load(widget.track, reload: true);
    }
  }

  Future<void> _showProfile(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: SizedBox(
        width: 760,
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final c = widget.controller;
            final p = c.profile(widget.track);
            final enabled = c.ready(widget.track) && !c.busy(widget.track);
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'My learning profile',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Close',
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Only you can access these answers in the app. They are not added to your public profile or sent to professionals. Saved lesson progress is separate from preferences.',
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Personalize my learning suggestions',
                            ),
                            subtitle: const Text(
                              'Use my preferences for learning suggestions. Save to confirm changes, or switch this off and save to opt out.',
                            ),
                            value: p.personalize,
                            onChanged: enabled
                                ? (v) => c.personalize(widget.track, v)
                                : null,
                          ),
                          if (p.personalize) ...[
                            const Text(
                              'Learning suggestion preview',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            Text(_suggestion(p)),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onResources();
                              },
                              child: const Text('Browse resources →'),
                            ),
                            const Text(
                              'Deal and professional ranking needs additional search criteria and verified catalogue information. These answers do not establish budget, financing or readiness.',
                            ),
                          ],
                          const Divider(height: 32),
                          const Text(
                            'Question library',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          if (widget.track == LearningTrack.buying)
                            for (final lesson in discoverLessons)
                              for (final prompt in lesson.prompts)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: _question(prompt, enabled),
                                )
                          else
                            const Text(
                              'Your next actions are saved in the lessons for this track. Buyer questions are kept in the Buying a Business track.',
                            ),
                          const SizedBox(height: 16),
                          Text(
                            '${p.completed.length} lessons marked complete. This is learning progress, not a readiness score.',
                          ),
                          if (c.error(widget.track) != null)
                            Text(c.error(widget.track)!),
                          Wrap(
                            spacing: 12,
                            children: [
                              FilledButton(
                                onPressed: enabled && c.dirty(widget.track)
                                    ? () => c.save(widget.track)
                                    : null,
                                child: const Text('Save profile'),
                              ),
                              TextButton(
                                onPressed: enabled
                                    ? () => _clearProfile(context)
                                    : null,
                                child: const Text(
                                  'Clear answers and turn off personalization',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
  String _suggestion(LearningProfile p) {
    if (p
        .choices('discover.ownership_models')
        .any((v) => v == 'absentee' || v == 'semi_absentee')) {
      return 'Revisit “Choose your role” to explore management and oversight, because you selected a less hands-on ownership model.';
    }
    if (p
        .choices('discover.acquisition_paths')
        .any(
          (v) => v == 'partners' || v == 'investors' || v == 'search_fund',
        )) {
      return 'Revisit “Explore how you could buy” and “Know who is on your side” to consider responsibilities and incentives, based on your selected acquisition pathways.';
    }
    if (p.choices('discover.opportunity_styles').contains('turnaround')) {
      return 'Explore Evaluate and Validate to organize the operational questions behind a turnaround, which you selected as an interest.';
    }
    return 'Start with your reasons, then choose your role. Add preferences to get a more specific learning suggestion; unknown answers stay unknown.';
  }

  Future<void> _clearProfile(BuildContext context) async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear answers for this track?'),
        content: const Text(
          'This removes your answers and next actions and turns off personalization. Lesson completion stays. Save the profile to confirm the change.',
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
    if (clear == true) widget.controller.clear(widget.track);
  }
}

class LearningNoteField extends StatefulWidget {
  const LearningNoteField({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });
  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;
  @override
  State<LearningNoteField> createState() => _LearningNoteFieldState();
}

class _LearningNoteFieldState extends State<LearningNoteField> {
  late final _text = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(covariant LearningNoteField oldWidget) {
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
    maxLines: 3,
    maxLength: 800,
    style: const TextStyle(color: Colors.black),
    decoration: const InputDecoration(
      labelText: 'My next action (optional)',
      hintText: 'A question to explore or a small action to take…',
      border: OutlineInputBorder(),
    ),
    onChanged: widget.onChanged,
  );
}
