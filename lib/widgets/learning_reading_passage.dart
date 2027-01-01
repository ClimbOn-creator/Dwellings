import 'package:flutter/material.dart';
import '../services/site_content_service.dart';
import 'site_inline_editor.dart';

/// Display portions of one permanent published body slot between questions.
/// The complete saved value stays authoritative; no generated fragment IDs.
class LearningReadingPassage extends StatelessWidget {
  const LearningReadingPassage({
    super.key,
    required this.contentKey,
    required this.fallback,
    required this.index,
    required this.count,
  });
  final String contentKey, fallback;
  final int index, count;

  static List<String> divide(String value, int count) {
    final chunks = List.filled(count, '');
    final sentences = <String>[];
    var start = 0;
    for (final boundary in RegExp(
      r'[.!?](?:\s+|$)|\n\s*\n',
    ).allMatches(value)) {
      sentences.add(value.substring(start, boundary.end));
      start = boundary.end;
    }
    if (start < value.length) sentences.add(value.substring(start));
    if (sentences.isEmpty) {
      chunks.first = value;
      return chunks;
    }
    for (var i = 0; i < sentences.length; i++) {
      final slot = i * count ~/ sentences.length;
      chunks[slot] += sentences[i];
    }
    return chunks;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) {
      final passage = divide(
        SiteContentService.text(contentKey, fallback),
        count,
      )[index];
      if (passage.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
        child: SiteEditTarget(
          contentKey: contentKey,
          fallback: fallback,
          child: Text(
            passage,
            style: const TextStyle(
              color: Color(0xFF20242B),
              fontSize: 18,
              fontWeight: FontWeight.w500,
              height: 1.9,
            ),
          ),
        ),
      );
    },
  );
}
