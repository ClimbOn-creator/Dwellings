import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/consulting_content.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';
import 'marketing_motion.dart';
import 'cal_booking_panel.dart';
import 'site_copy_text.dart';
import 'site_parallax_image.dart';

class ConsultingStory extends StatelessWidget {
  const ConsultingStory({super.key, required this.controller});
  final ScrollController controller;
  Widget _copy(
    String key,
    double size, {
    FontWeight weight = FontWeight.w400,
  }) => SiteCopyText(
    key,
    consultingCopy[key]!,
    style: TextStyle(
      fontFamily: 'PactInter',
      color: PactBrand.navy,
      fontSize: size,
      fontWeight: weight,
      height: size > 30 ? 1.12 : 1.65,
    ),
  );
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 800;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 24 : box.maxWidth * .09,
          180,
          compact ? 24 : box.maxWidth * .09,
          120,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MarketingReveal(
              controller: controller,
              child: _copy(
                'consulting.public.title',
                compact ? 44 : 76,
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            MarketingReveal(
              controller: controller,
              child: _copy('consulting.public.intro', 20),
            ),
            const SizedBox(height: 40),
            MarketingReveal(
              controller: controller,
              child: const CalBookingPanel(),
            ),
            const SizedBox(height: 96),
            for (var i = 0; i < 2; i++) ...[
              LayoutBuilder(
                builder: (context, inner) {
                  final photo = MarketingReveal(
                    controller: controller,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SiteParallaxImage(
                        controller: controller,
                        contentKey: 'image.consulting.public.$i',
                        asset: i == 0
                            ? 'assets/images/commercial-atrium.jpg'
                            : 'assets/images/hero-city.jpg',
                        maxTravel: 90,
                        scrollFactor: .2,
                        child: SizedBox(
                          key: ValueKey('consulting-photo-$i'),
                          height: compact ? 330 : 560,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  );
                  final words = Column(
                    key: ValueKey('consulting-copy-$i'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MarketingReveal(
                        controller: controller,
                        child: _copy(
                          'consulting.public.section.$i.title',
                          compact ? 30 : 38,
                          weight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),
                      MarketingReveal(
                        controller: controller,
                        child: _copy('consulting.public.section.$i.body', 18),
                      ),
                    ],
                  );
                  return compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [photo, const SizedBox(height: 36), words],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: photo),
                            const SizedBox(width: 64),
                            Expanded(flex: 6, child: words),
                          ],
                        );
                },
              ),
              const SizedBox(height: 120),
            ],
          ],
        ),
      );
    },
  );
}

/// Slowly drifts the same gradient through small, random directions. Reduced
/// motion, inactive routes and inline editing hold the background steady.
class DriftingConsultingGradient extends StatefulWidget {
  const DriftingConsultingGradient({super.key, required this.colours});
  final List<Color> colours;
  @override
  State<DriftingConsultingGradient> createState() =>
      _DriftingConsultingGradientState();
}

class _DriftingConsultingGradientState extends State<DriftingConsultingGradient>
    with SingleTickerProviderStateMixin {
  final _random = math.Random();
  Offset _from = Offset.zero, _to = const Offset(.13, -.08);
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..addStatusListener(_next);
  void _next(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _from = _to;
    _to = Offset(
      _random.nextDouble() * .36 - .18,
      _random.nextDouble() * .24 - .12,
    );
    _motion.duration = Duration(seconds: 18 + _random.nextInt(11));
    _motion.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    SiteContentService.editing.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        SiteContentService.editing.value ||
        !TickerMode.of(context)) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.forward();
    }
    setState(() {});
  }

  @override
  void dispose() {
    SiteContentService.editing.removeListener(_sync);
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) ||
        SiteContentService.editing.value)
      return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, _) {
          final drift = Offset.lerp(
            _from,
            _to,
            Curves.easeInOutSine.transform(_motion.value),
          )!;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(drift.dx, -1 + drift.dy),
                end: Alignment(-drift.dx, 1 + drift.dy),
                colors: widget.colours,
              ),
            ),
          );
        },
      ),
    );
  }
}
