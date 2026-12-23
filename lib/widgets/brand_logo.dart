import 'dart:math' as math;
import '../theme/pact_brand.dart';
import '../services/requested_logo_update.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../services/site_content_service.dart';
import 'site_inline_editor.dart';

const brandInk = Color(0xFF050510);
const brandPurple = Color(0xFF252525);
const brandLilac = Color(0xFF9B9B98);

/// Historical widget names and editor IDs remain stable across the rebrand.
class AffinityLogo extends StatelessWidget {
  const AffinityLogo({
    super.key,
    this.size = 44,
    this.showWordmark = true,
    this.dark,
  });
  final double size;
  final bool showWordmark;

  /// A light mark for a dark surface; a dark mark for a light surface.
  final bool? dark;
  @override
  Widget build(BuildContext context) => _PactLogo(
    contentKey: 'image.brand_logo.m1',
    // The supplied stacked logo is one complete mark, including on phones.
    width: size * (1778 / 683),
    height: size,
    light: dark,
  );
}

class AffinityFooterLogo extends StatelessWidget {
  const AffinityFooterLogo({super.key, this.width = 300, this.dark});
  final double width;
  final bool? dark;
  @override
  Widget build(BuildContext context) => _PactLogo(
    contentKey: 'image.brand_logo.m2',
    width: width,
    height: width * (683 / 1778),
    light: dark,
  );
}

class _PactLogo extends StatelessWidget {
  const _PactLogo({
    required this.contentKey,
    required this.width,
    required this.height,
    required this.light,
  });
  final String contentKey;
  final double width, height;
  final bool? light;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) {
      final url = SiteContentService.published(contentKey);
      Color resolve() => light == null
          ? pactLogoInkOn(_logoSurface(context))
          : light!
          ? Colors.white
          : PactBrand.navy;
      final artwork = _ContrastLogoInk(
        resolve: resolve,
        child: _PactArtwork(width: width, height: height),
      );
      final published =
          url == null ||
              RequestedLogoUpdate.usesRequestedArtwork(contentKey, url)
          ? null
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.contain,
              semanticLabel: 'Pact Financial',
              errorBuilder: (_, _, _) => artwork,
            );
      return SiteEditTarget(
        contentKey: contentKey,
        fallback: '',
        image: true,
        child: published == null
            ? artwork
            : url!.contains('/${RequestedLogoUpdate.filePrefix}')
            ? _ContrastLogoInk(resolve: resolve, child: published)
            : published,
      );
    },
  );
}

/// Choose the higher-contrast ink for the surrounding surface.
Color pactLogoInkOn(Color surface) {
  final luminance = surface.computeLuminance();
  final ink = PactBrand.navy.computeLuminance();
  final whiteContrast = 1.05 / (luminance + .05);
  final inkContrast =
      (math.max(luminance, ink) + .05) / (math.min(luminance, ink) + .05);
  return whiteContrast > inkContrast ? Colors.white : PactBrand.navy;
}

Color _logoSurface(BuildContext context) {
  Color? surface;
  Color? decorationColour(Decoration? decoration) {
    if (decoration is! BoxDecoration) return null;
    if (decoration.color case final colour? when colour.a > .95) return colour;
    final colours = decoration.gradient?.colors;
    if (colours == null || colours.isEmpty) return null;
    var colour = colours.first;
    for (var i = 1; i < colours.length; i++) {
      colour = Color.lerp(colour, colours[i], 1 / (i + 1))!;
    }
    return colour;
  }

  context.visitAncestorElements((element) {
    final widget = element.widget;
    final candidate = switch (widget) {
      ColoredBox() => widget.color,
      Container() => widget.color ?? decorationColour(widget.decoration),
      DecoratedBox() => decorationColour(widget.decoration),
      Material() => widget.color,
      Scaffold() =>
        widget.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      _ => null,
    };
    if (candidate != null && candidate.a > .95) {
      surface = candidate;
      return false;
    }
    return true;
  });
  return surface ?? Theme.of(context).scaffoldBackgroundColor;
}

/// Alpha cutout of the owner's supplied PACT FINANCIAL artwork.
/// Crop only empty margins in layout; preserve the source PNG and editor IDs.
class _PactArtwork extends StatelessWidget {
  const _PactArtwork({required this.width, required this.height});
  final double width, height;

  @override
  Widget build(BuildContext context) {
    const frame = Rect.fromLTRB(167, 11, 1945, 694);
    final scale = math.min(width / frame.width, height / frame.height);
    return Semantics(
      image: true,
      label: 'Pact Financial',
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: (width - frame.width * scale) / 2 - frame.left * scale,
                top: (height - frame.height * scale) / 2 - frame.top * scale,
                width: 2098 * scale,
                height: 749 * scale,
                child: Image.asset(
                  'assets/brand/pact-financial.png',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resolve during paint so an animated surface can change without rebuilding
/// a const logo. Source alpha keeps every surrounding pixel transparent.
class _ContrastLogoInk extends SingleChildRenderObjectWidget {
  const _ContrastLogoInk({required this.resolve, required super.child});
  final Color Function() resolve;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderContrastLogoInk(resolve);
  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderContrastLogoInk renderObject,
  ) {
    renderObject.resolve = resolve;
    renderObject.markNeedsPaint();
  }
}

class _RenderContrastLogoInk extends RenderProxyBox {
  _RenderContrastLogoInk(this.resolve);
  Color Function() resolve;
  @override
  bool get alwaysNeedsCompositing => child != null;
  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    layer = context.pushColorFilter(
      offset,
      ColorFilter.mode(resolve(), BlendMode.srcIn),
      super.paint,
      oldLayer: layer as ColorFilterLayer?,
    );
  }
}
