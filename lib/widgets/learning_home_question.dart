import 'package:flutter/material.dart';

import '../services/site_content_service.dart';
import '../models/learning_track_content.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';

/// Learning Home topic buttons share the sidebar's brand gradient.
class LearningHomeQuestion extends StatelessWidget {
  const LearningHomeQuestion({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LearningTrack? selected;
  final ValueChanged<LearningTrack> onSelected;
  static const _topics = [
    ('buying', 'Buying a Business'),
    ('succession', 'Succession'),
    ('transfer', 'Transfer'),
  ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteContentService.editing,
    builder: (context, editing, _) {
      final still = editing || MediaQuery.disableAnimationsOf(context);
      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 100),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: still ? 1 : 0, end: 1),
            duration: still ? Duration.zero : const Duration(milliseconds: 700),
            builder: (context, value, child) => Opacity(
              key: const ValueKey('learning-home-question-reveal'),
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - value)),
                child: Transform.scale(
                  scale: .94 + .06 * Curves.easeOutBack.transform(value),
                  child: child,
                ),
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.only(top: 12, bottom: 240),
              child: SiteCopyText(
                'learning.home.question',
                'What do you want to learn?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF172817),
                  height: 1.2,
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, bounds) {
              final compact = bounds.maxWidth < 600;
              return Row(
                children: [
                  for (var i = 0; i < _topics.length; i++) ...[
                    if (i > 0) SizedBox(width: compact ? 8 : 24),
                    Expanded(
                      child: _TopicPress(
                        still: still,
                        builder: (states) => Material(
                          color: Colors.transparent,
                          elevation: 2,
                          shadowColor: const Color(0x160F2418),
                          borderRadius: BorderRadius.circular(40),
                          child: Container(
                            key: ValueKey(
                              'learning-home-gradient-${_topics[i].$1}',
                            ),
                            decoration: BoxDecoration(
                              gradient: PactBrand.learningGradient,
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(
                                color: selected == LearningTrack.values[i]
                                    ? Colors.black
                                    : Colors.white.withValues(alpha: .8),
                                width: selected == LearningTrack.values[i]
                                    ? 1.5
                                    : 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(5),
                            child: TextButton(
                              statesController: states,
                              key: ValueKey(
                                'learning-home-topic-${_topics[i].$1}',
                              ),
                              onPressed: () =>
                                  onSelected(LearningTrack.values[i]),
                              isSemanticButton: true,
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.black,
                                overlayColor: Colors.black12,
                                minimumSize: const Size(0, 72),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: Semantics(
                                selected: selected == LearningTrack.values[i],
                                child: SiteCopyText(
                                  'learning.home.topic.${_topics[i].$1}',
                                  _topics[i].$2,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: compact ? 14 : 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      );
    },
  );
}

/// Shares the button's pressed state across pointer, touch and keyboard input.
class _TopicPress extends StatefulWidget {
  const _TopicPress({required this.still, required this.builder});
  final bool still;
  final Widget Function(WidgetStatesController) builder;

  @override
  State<_TopicPress> createState() => _TopicPressState();
}

class _TopicPressState extends State<_TopicPress> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Set<WidgetState>>(
        valueListenable: _states,
        child: widget.builder(_states),
        builder: (context, states, child) => AnimatedScale(
          scale: !widget.still && states.contains(WidgetState.pressed)
              ? .94
              : 1,
          duration: widget.still
              ? Duration.zero
              : const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: child,
        ),
      );
}
