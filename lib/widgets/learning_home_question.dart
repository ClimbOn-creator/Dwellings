import 'package:flutter/material.dart';

import '../services/site_content_service.dart';
import '../models/learning_track_content.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';

/// One brand gradient spans the row; each raised button reveals its own slice.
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
                  fontFamily: 'PactInter',
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  fontVariations: [FontVariation('wght', 900)],
                  color: Color(0xFF172817),
                  height: 1.2,
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, bounds) {
              final compact = bounds.maxWidth < 600;
              final gap = compact ? 8.0 : 24.0;
              final buttonWidth =
                  (bounds.maxWidth - gap * (_topics.length - 1)) /
                  _topics.length;
              return Row(
                children: [
                  for (var i = 0; i < _topics.length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    Expanded(
                      child: _TopicPress(
                        still: still,
                        builder: (states) => Material(
                          color: Colors.transparent,
                          elevation: 0,
                          shadowColor: const Color(0x160F2418),
                          borderRadius: BorderRadius.circular(40),
                          child: Container(
                            key: ValueKey(
                              'learning-home-gradient-${_topics[i].$1}',
                            ),
                            decoration: BoxDecoration(
                              // All three shaders use the same row coordinates,
                              // including the gaps, rather than restarting colour.
                              gradient: LinearGradient(
                                colors: PactBrand.learningGradient.colors,
                                stops: PactBrand.learningGradient.stops,
                                begin: Alignment(
                                  -1 -
                                      2 * i * (buttonWidth + gap) / buttonWidth,
                                  0,
                                ),
                                end: Alignment(
                                  -1 +
                                      2 *
                                          (bounds.maxWidth -
                                              i * (buttonWidth + gap)) /
                                          buttonWidth,
                                  0,
                                ),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x295B5671),
                                  offset: Offset(0, 5),
                                  blurRadius: 0,
                                ),
                                BoxShadow(
                                  color: Color(0x24555169),
                                  offset: Offset(0, 12),
                                  blurRadius: 18,
                                  spreadRadius: -5,
                                ),
                                BoxShadow(
                                  color: Color(0x12000000),
                                  offset: Offset(0, 3),
                                  blurRadius: 5,
                                ),
                              ],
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
                            foregroundDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xAAFFFFFF),
                                  Color(0x22FFFFFF),
                                  Color(0x00FFFFFF),
                                  Color(0x12000000),
                                ],
                                stops: [0, .18, .55, 1],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: .45),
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
