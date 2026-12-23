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
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: PactBrand.white.withValues(alpha: .8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SiteCopyText(
                'consulting.booking.title',
                'Book a consultation',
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
                  'Choose an available time in our Cal.com calendar. Your confirmation email will include the details and links to cancel or reschedule.',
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
                    backgroundColor: PactBrand.lilac,
                    foregroundColor: PactBrand.navy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                  ),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const SiteCopyText(
                    'consulting.booking.action',
                    'Choose a time',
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
