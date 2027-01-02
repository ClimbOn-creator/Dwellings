import 'package:flutter/material.dart';

import '../models/design_preview_content.dart';
import '../models/footer_page_content.dart';
import '../screens/footer_information_page.dart';
import '../screens/public_help_page.dart';
import '../theme/pact_brand.dart';
import 'app_navigation_menu.dart';
import 'home_brand_button.dart';
import 'site_copy_text.dart';
import 'site_text.dart';

/// Shared footer for the public story and Connect pages.
class PublicSiteFooter extends StatelessWidget {
  const PublicSiteFooter({
    super.key,
    required this.scrollController,
    this.horizontalPadding,
    this.currentTopic,
    this.background,
  });

  final ScrollController scrollController;
  final double? horizontalPadding;
  final PublicHelpTopic? currentTopic;
  final Gradient? background;

  static const _dashboards = [
    (AppNavigationDestination.buyerDashboard, 'Buyer dashboard'),
    (AppNavigationDestination.sellerDashboard, 'Seller dashboard'),
    (AppNavigationDestination.memberStudio, 'Member dashboard'),
    (AppNavigationDestination.learningDashboard, 'Learning dashboard'),
  ];
  static const _linkStyle = TextStyle(color: Colors.black, fontSize: 13);

  void _backToTop(BuildContext context) {
    if (!scrollController.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      scrollController.jumpTo(0);
    } else {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _openInformation(BuildContext context, FooterTopic topic) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => footerDestination(topic)));
  }

  Widget _link({
    required Widget label,
    required VoidCallback? onPressed,
    required Key key,
  }) => TextButton(
    key: key,
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: Colors.black,
      alignment: Alignment.centerLeft,
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(vertical: 8),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: label,
  );

  Widget _column(String id, String heading, List<Widget> links) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SiteCopyText(
        'public.footer.$id',
        heading,
        style: _linkStyle.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      ...links,
    ],
  );

  Widget _quickLinks(BuildContext context) => LayoutBuilder(
    key: const Key('public-footer-quick-links'),
    builder: (context, bounds) {
      const gap = 16.0;
      final count = bounds.maxWidth >= 450
          ? 3
          : (bounds.maxWidth >= 260 ? 2 : 1);
      final width = (bounds.maxWidth - gap * (count - 1)) / count;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SiteCopyText(
            'public.footer.quickLinks',
            'Quick links',
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: gap,
            runSpacing: 16,
            children: [
              SizedBox(
                width: width,
                child: _column('pages', 'Pages', [
                  _link(
                    key: const Key('footer-link-home'),
                    onPressed: () => HomeBrandButton.open(context),
                    label: const SiteCopyText(
                      'navigation.home',
                      'Home',
                      style: _linkStyle,
                    ),
                  ),
                  _link(
                    key: const Key('footer-link-approach'),
                    onPressed: () =>
                        _openInformation(context, FooterTopic.approach),
                    label: const SiteCopyText(
                      'public.footer.about',
                      'About us',
                      style: _linkStyle,
                    ),
                  ),
                  for (final topic in [
                    FooterTopic.contact,
                    FooterTopic.privacy,
                    FooterTopic.terms,
                  ])
                    _link(
                      key: Key('footer-link-${topic.slug}'),
                      onPressed: () => _openInformation(context, topic),
                      label: topic == FooterTopic.terms
                          ? const SiteCopyText(
                              'copy.membership_footer.m4.9435adcc',
                              'Terms of service',
                              style: _linkStyle,
                            )
                          : SiteText(
                              topic.content.label,
                              contentKey: 'copy.membership_footer.m4',
                              style: _linkStyle,
                            ),
                    ),
                ]),
              ),
              SizedBox(
                width: width,
                child: _column('connect', 'Connect', [
                  for (final topic in PublicHelpTopic.values)
                    _link(
                      key: ValueKey('footer-connect-${topic.name}'),
                      onPressed: topic == currentTopic
                          ? null
                          : () => PublicHelpPage.open(context, topic),
                      label: Semantics(
                        selected: topic == currentTopic,
                        child: SiteCopyText(
                          'navigation.help.${topic.name}',
                          topic.label,
                          style: _linkStyle,
                        ),
                      ),
                    ),
                ]),
              ),
              SizedBox(
                width: width,
                child: _column('dashboards', 'Dashboards', [
                  for (final (destination, label) in _dashboards)
                    _link(
                      key: ValueKey('footer-dashboard-${destination.name}'),
                      onPressed: () => AppNavigationMenuState.openDestination(
                        context,
                        destination,
                      ),
                      label: SiteCopyText(
                        'navigation.${destination.name}',
                        label,
                        style: _linkStyle,
                      ),
                    ),
                ]),
              ),
            ],
          ),
        ],
      );
    },
  );

  Widget _identity(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const HomeBrandButton(size: 44, dark: false),
      const SizedBox(height: 28),
      SiteCopyText(
        'preview.footer.note',
        designPreviewCopy['preview.footer.note']!,
        style: const TextStyle(
          color: Colors.black,
          fontFamily: 'PactInter',
          fontSize: 14,
        ),
      ),
      const SizedBox(height: 24),
      TextButton(
        key: const Key('public-footer-back-to-top'),
        onPressed: () => _backToTop(context),
        style: TextButton.styleFrom(
          backgroundColor: PactBrand.coral,
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SiteCopyText(
                'preview.top',
                designPreviewCopy['preview.top']!,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 18),
            const Icon(Icons.north_east, color: PactBrand.blue, size: 20),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth >= 970;
      final inset = horizontalPadding ?? (wide ? bounds.maxWidth * .09 : 24.0);
      return Container(
        key: const Key('public-site-footer'),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient:
              background ??
              const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PactBrand.blueWash, PactBrand.white],
              ),
        ),
        padding: EdgeInsets.fromLTRB(inset, wide ? 64 : 42, inset, 48),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: _identity(context)),
                  const SizedBox(width: 24),
                  Expanded(flex: 6, child: _quickLinks(context)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _identity(context),
                  const SizedBox(height: 32),
                  _quickLinks(context),
                ],
              ),
      );
    },
  );
}
