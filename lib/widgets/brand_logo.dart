import 'dart:math' as math;
import '../theme/pact_brand.dart';
import '../services/requested_logo_update.dart';
import '../services/requested_pactus_logo_update.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../services/site_content_service.dart';
import 'site_inline_editor.dart';

const brandInk = Color(0xFF050510);
const brandPurple = Color(0xFF252525);
const brandLilac = Color(0xFF9B9B98);
const pactWordmarkAspectRatio = 2065 / 387;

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
    // Aspect ratio of the supplied PACTUS wordmark.
    width: size * pactWordmarkAspectRatio,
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
    height: width / pactWordmarkAspectRatio,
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
          : Colors.black;
      final artwork = _ContrastLogoInk(
        resolve: resolve,
        child: _PactArtwork(width: width, height: height),
      );
      final published = url == null
          ? null
          : contentKey == 'image.brand_logo.m1' &&
                Uri.tryParse(url)?.pathSegments.lastOrNull ==
                    '1798746441471000-367091062.png'
          ? _UploadedPactusWordmark(
              url: url,
              width: width,
              height: height,
              fallback: artwork,
            )
          : Image.network(
              url,
              width: width,
              height: height,
              fit: url.contains('/${RequestedPactusLogoUpdate.filePrefix}')
                  ? BoxFit.cover
                  : BoxFit.contain,
              filterQuality: FilterQuality.high,
              semanticLabel: 'Pactus',
              errorBuilder: (_, _, _) => artwork,
            );
      return SiteEditTarget(
        contentKey: contentKey,
        fallback: '',
        image: true,
        child: published == null
            ? artwork
            : (url!.contains('/${RequestedLogoUpdate.filePrefix}') ||
                  url.contains('/${RequestedPactusLogoUpdate.filePrefix}'))
            ? _ContrastLogoInk(resolve: resolve, child: published)
            : published,
      );
    },
  );
}

/// The published wordmark includes a transparent border around the artwork.
/// Keep its original pixels and fit the visible artwork to the header slot.
class _UploadedPactusWordmark extends StatelessWidget {
  const _UploadedPactusWordmark({
    required this.url,
    required this.width,
    required this.height,
    required this.fallback,
  });

  static const _source = Size(2172, 724);
  static const _artwork = Rect.fromLTRB(323, 130, 1850, 642);

  final String url;
  final double width, height;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / _artwork.width,
          constraints.maxHeight / _artwork.height,
        );
        return Image.network(
          url,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
          semanticLabel: 'Pactus',
          errorBuilder: (_, _, _) => fallback,
          frameBuilder: (context, child, frame, synchronous) => frame == null
              ? fallback
              : Stack(
                  children: [
                    Positioned(
                      left: -_artwork.left * scale,
                      top:
                          (constraints.maxHeight - _artwork.height * scale) /
                              2 -
                          _artwork.top * scale,
                      width: _source.width * scale,
                      height: _source.height * scale,
                      child: child,
                    ),
                  ],
                ),
        );
      },
    ),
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

/// Text wordmark fallback for the new brand. Uploaded owner logos still win.
/// Historical image slot IDs and original artwork remain recoverable.
class _PactArtwork extends StatelessWidget {
  const _PactArtwork({required this.width, required this.height});
  final double width, height;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Pactus',
    child: SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Image.asset(
          'assets/brand/pactus-wordmark.png',
          width: width,
          height: height,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          color: Colors.black,
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
    ),
  );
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
