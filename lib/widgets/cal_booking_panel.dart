import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/cal_booking_config.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';

/// Hosted Cal.com handles the actual slot selection, confirmation and changes.
/// Opening a calendar never claims that a session was booked or completed.
class CalBookingPanel extends StatefulWidget {
  const CalBookingPanel({super.key, this.bookingUrl, this.openBooking});
  final String? bookingUrl;
  final Future<bool> Function(Uri)? openBooking;
  @override
  State<CalBookingPanel> createState() => _CalBookingPanelState();
}

class _CalBookingPanelState extends State<CalBookingPanel> {
  bool _opening = false;
  Future<void> _open(Uri event) async {
    setState(() => _opening = true);
    try {
      final opened =
          await (widget.openBooking?.call(event) ??
              launchUrl(
                event,
                mode: LaunchMode.externalApplication,
                webOnlyWindowName: '_blank',
              ));
      if (!opened) throw StateError('Calendar unavailable');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: SiteCopyText(
              'consulting.booking.open_error',
              'The calendar could not open. Please try again.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) => ValueListenableBuilder<bool>(
      valueListenable: SiteContentService.editing,
      builder: (context, editing, _) {
        final event = widget.bookingUrl == null
            ? CalBookingConfig.event
            : CalBookingConfig.parse(widget.bookingUrl!);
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
                FilledButton.icon(
                  key: const ValueKey('open-cal-booking'),
                  onPressed: _opening ? null : () => _open(event),
                  style: FilledButton.styleFrom(
                    backgroundColor: PactBrand.navy,
                    foregroundColor: PactBrand.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                  ),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const SiteCopyText(
                    'consulting.booking.action',
                    'Find a time with Daniela',
                  ),
                ),
                const SizedBox(height: 12),
                const SiteCopyText(
                  'consulting.booking.handoff',
                  'Opens our booking calendar in a new tab.',
                  style: TextStyle(fontSize: 14, color: PactBrand.navy),
                ),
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
                  'Cal.com event link · click the value below to edit',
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
