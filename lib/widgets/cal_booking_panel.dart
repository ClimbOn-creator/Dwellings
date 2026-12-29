import 'package:flutter/material.dart';
import '../services/cal_booking_config.dart';
import '../models/consulting_package_content.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';
import 'site_copy_text.dart';
import 'consultation_booking_controls.dart';

const _packages = [
  (
    id: 'introduction',
    title: 'consulting.packages.introduction.title',
    price: 'consulting.packages.introduction.price',
    summary: 'consulting.packages.introduction.summary',
    details: 'consulting.packages.introduction.details',
    tint: PactBrand.mint,
  ),
  (
    id: 'follow_up',
    title: 'consulting.follow_up.title',
    price: 'consulting.packages.follow_up.availability',
    summary: 'consulting.follow_up.details',
    details: 'consulting.packages.follow_up.details',
    tint: PactBrand.lilac,
  ),
  (
    id: 'acquisition',
    title: 'consulting.packages.acquisition.title',
    price: 'consulting.packages.acquisition.availability',
    summary: 'consulting.packages.acquisition.summary',
    details: 'consulting.packages.acquisition.details',
    tint: PactBrand.blueWash,
  ),
];

Widget _packageCopy(String key, {double size = 16, FontWeight? weight}) =>
    SiteCopyText(
      key,
      consultingPackageCopy[key]!,
      style: TextStyle(
        fontFamily: 'PactInter',
        color: PactBrand.navy,
        fontSize: size,
        fontWeight: weight,
        height: 1.5,
      ),
    );

Future<void> _openBooking(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
            const _BookingDetails(),
          ],
        ),
      ),
    ),
  ),
);

/// Package comparison followed by one clear invitation to book a conversation.
class CalBookingPanel extends StatelessWidget {
  const CalBookingPanel({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final compact = bounds.maxWidth < 900;
      final cards = [
        for (final package in _packages)
          _PackageCard(
            id: package.id,
            title: package.title,
            price: package.price,
            summary: package.summary,
            details: package.details,
            tint: package.tint,
            stretch: !compact,
          ),
      ];
      return Column(
        key: const ValueKey('consulting-package-comparison'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SiteCopyText(
            'consulting.booking.title',
            'Let’s talk about your next step.',
            style: TextStyle(
              fontFamily: 'PactInter',
              fontSize: 36,
              color: PactBrand.navy,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 24),
          const SiteCopyText(
            'consulting.booking.intro',
            'Start with a free 30-minute introduction. Then explore a follow-up advisory package or have Pactus lead your business acquisition. We’ll discuss the right fit, scope and availability together.',
            style: TextStyle(
              fontFamily: 'PactInter',
              fontSize: 18,
              color: PactBrand.navy,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          if (compact)
            for (final card in cards) ...[card, const SizedBox(height: 20)]
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 20),
                    Expanded(child: cards[i]),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 40),
          FilledButton(
            key: const ValueKey('consulting-chat-button'),
            onPressed: () => _openBooking(context),
            style: FilledButton.styleFrom(
              backgroundColor: PactBrand.navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: SiteCopyText(
              'consulting.packages.chat',
              consultingPackageCopy['consulting.packages.chat']!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'PactInter',
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.id,
    required this.title,
    required this.price,
    required this.summary,
    required this.details,
    required this.tint,
    required this.stretch,
  });
  final String id, title, price, summary, details;
  final Color tint;
  final bool stretch;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey('consulting-package-$id'),
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withValues(alpha: .96), tint],
      ),
      border: Border.all(
        color: id == 'follow_up' ? PactBrand.blue : Colors.white,
        width: id == 'follow_up' ? 1.5 : 1,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _packageCopy(title, size: 23, weight: FontWeight.w600),
        const SizedBox(height: 20),
        _packageCopy(price, size: 21, weight: FontWeight.w600),
        const SizedBox(height: 24),
        _packageCopy(summary),
        const SizedBox(height: 28),
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3, right: 10),
                  child: Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: PactBrand.blue,
                  ),
                ),
                Expanded(
                  child: _packageCopy('consulting.packages.$id.feature.$i'),
                ),
              ],
            ),
          ),
        if (stretch) const Spacer(),
        const SizedBox(height: 20),
        OutlinedButton(
          key: ValueKey('consulting-explore-$id'),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: _packageCopy(title, size: 24, weight: FontWeight.w600),
              content: SingleChildScrollView(child: _packageCopy(details)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            foregroundColor: PactBrand.navy,
            side: const BorderSide(color: PactBrand.navy),
          ),
          child: _packageCopy(
            'consulting.packages.explore',
            weight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// Public invitation; all booking actions use the authenticated server gate.
class _BookingDetails extends StatelessWidget {
  const _BookingDetails();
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
                  'Start with a free 30-minute introduction. Then explore a follow-up advisory package or have Pactus lead your business acquisition. We’ll discuss the right fit, scope and availability together.',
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
