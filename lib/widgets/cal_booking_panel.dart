import 'package:flutter/material.dart';
import '../services/cal_booking_config.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';
import 'consultation_booking_controls.dart';

/// Public invitation; all booking actions use the authenticated server gate.
class CalBookingPanel extends StatelessWidget {
  const CalBookingPanel({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) => ValueListenableBuilder<bool>(
      valueListenable: SiteContentService.editing,
      builder: (context, editing, _) {
        final event = CalBookingConfig.event;
        return Container(
          key: const ValueKey('cal-booking-panel'),
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 600 ? 28 : 56,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PactBrand.white.withValues(alpha: .94),
                PactBrand.blueWash.withValues(alpha: .88),
                PactBrand.lilac.withValues(alpha: .55),
              ],
            ),
            border: Border.all(color: PactBrand.white.withValues(alpha: .8)),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SiteCopyText(
                'consulting.booking.title',
                'Let’s talk about your next step.',
                style: TextStyle(
                  fontFamily: 'PactInter',
                  fontSize: 30,
                  color: PactBrand.navy,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              if (event != null) ...[
                const SiteCopyText(
                  'consulting.booking.intro',
                  'You don’t need to have it all figured out. Set aside 30 minutes with Daniela to share your questions, explore your options and find a clearer way forward. Choose a time that works for you below.',
                  style: TextStyle(
                    fontFamily: 'PactInter',
                    fontSize: 18,
                    height: 1.6,
                    color: PactBrand.navy,
                  ),
                ),
                const SizedBox(height: 24),
                const ConsultationBookingControls(),
              ] else
                const SiteCopyText(
                  'consulting.booking.pending',
                  'Online appointments will be available here soon.',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.6,
                    color: PactBrand.navy,
                  ),
                ),
              if (editing) ...[
                const SizedBox(height: 24),
                const Text(
                  'Calendar reference · booking is controlled by the private server gate',
                  style: TextStyle(color: PactBrand.navy),
                ),
                const SiteCopyText(
                  CalBookingConfig.contentKey,
                  CalBookingConfig.bundledUrl,
                  style: TextStyle(fontSize: 16, color: PactBrand.navy),
                ),
                if (event == null)
                  const Text(
                    'Use the consultant’s full event link: https://cal.com/username/event',
                    style: TextStyle(color: PactBrand.navy),
                  ),
              ],
            ],
          ),
        );
      },
    ),
  );
}
