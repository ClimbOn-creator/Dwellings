import 'package:flutter/material.dart';
import '../models/partner_content.dart';
import '../theme/pact_brand.dart';
import 'gentle_entrance.dart';
import 'site_copy_text.dart';
import 'site_parallax_image.dart';

class PartnerStory extends StatelessWidget {
  const PartnerStory({super.key, required this.controller});
  final ScrollController controller;

  Widget _copy(String key, double size) => GentleEntrance(
    controller: controller,
    delay: Duration(milliseconds: size > 30 ? 0 : 160),
    child: SiteCopyText(
      key,
      partnerCopy[key]!,
      style: TextStyle(
        fontFamily: 'PactInter',
        color: PactBrand.navy,
        fontSize: size,
        fontWeight: size > 30 ? FontWeight.w500 : FontWeight.w400,
        height: size > 30 ? 1.12 : 1.65,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 800;
      final words = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _copy('partners.public.section.title', compact ? 30 : 38),
          const SizedBox(height: 28),
          _copy('partners.public.section.body', 18),
        ],
      );
      final photo = GentleEntrance(
        controller: controller,
        picture: true,
        delay: const Duration(milliseconds: 180),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SiteParallaxImage(
            controller: controller,
            contentKey: 'image.partners.public.0',
            asset: 'assets/images/pact-watershed.jpg',
            maxTravel: 0,
            scrollFactor: 0,
            child: SizedBox(
              width: double.infinity,
              height: compact ? 330 : 560,
            ),
          ),
        ),
      );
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
            _copy('partners.public.title', compact ? 44 : 76),
            const SizedBox(height: 24),
            _copy('partners.public.intro', 20),
            const SizedBox(height: 96),
            if (compact) ...[
              photo,
              const SizedBox(height: 36),
              words,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: photo),
                  const SizedBox(width: 64),
                  Expanded(flex: 6, child: words),
                ],
              ),
            const SizedBox(height: 120),
            _copy('partners.public.close.title', compact ? 30 : 38),
            const SizedBox(height: 28),
            _copy('partners.public.close.body', 18),
          ],
        ),
      );
    },
  );
}
