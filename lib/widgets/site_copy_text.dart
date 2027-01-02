import 'site_inline_editor.dart';
import 'package:flutter/material.dart';

import '../services/site_content_service.dart';

class SiteCopyText extends StatelessWidget {
  const SiteCopyText(
    this.contentKey,
    this.fallback, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.singleParagraph = false,
  });

  final String contentKey;
  final String fallback;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool singleParagraph;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (_, _, _) {
      final text = SiteContentService.text(contentKey, fallback);
      return SiteEditTarget(
        contentKey: contentKey,
        fallback: fallback,
        child: Text(
          singleParagraph ? text.replaceAll(RegExp(r'\s*\n\s*'), ' ') : text,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        ),
      );
    },
  );
}
