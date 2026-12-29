import 'dashboard_coming_soon.dart';
import '../services/site_content_service.dart';
import 'navigation_organizer.dart';
import '../screens/public_help_page.dart';
import '../theme/pact_brand.dart';
import 'home_brand_button.dart';
import '../screens/company_data_page.dart';
import 'company_data_access.dart';
import '../screens/assistant_workspace_page.dart';
import '../screens/transaction_learning_page.dart';
import '../screens/learning_dashboard_page.dart';
import '../services/app_tunnel.dart';
import '../screens/tunnel_pages.dart';
import '../screens/member_deal_marketplace_page.dart';
import 'nova_page_resolver.dart';
import 'nova_character.dart';
import 'calculator_help_sidebar.dart';
import '../services/nova_training_controller.dart';
import '../services/pika_visibility.dart';
import '../screens/buyer_resources_page.dart';
import '../screens/seller_dashboard_page.dart';
import '../screens/deal_rooms_page.dart';
import 'site_text.dart';
import 'site_copy_text.dart';
import 'package:flutter/material.dart';

import '../models/platform_side.dart';
import '../services/account_service.dart';
import '../services/backend_service.dart';
import '../screens/auth_page.dart';
import '../screens/profile_page.dart';
import '../screens/notification_center_page.dart';
import '../services/member_beta_service.dart';
import 'profile_photo.dart';

enum AppNavigationDestination {
  resources,
  sellerDashboard,
  buyerDashboard,
  transactionRoom,
  dealComparison,
  memberStudio,
  profile,
  businessesForSale,
  sellerPosts,
  memberPricing,
  memberMarketing,
  learningDashboard,
  learningSeminars,
  learningMap,
  consulting,
  companyData,
  usagePrivacy,
}

List<AppNavigationDestination> destinationsForTunnel(AppTunnel tunnel) =>
    switch (tunnel) {
      AppTunnel.landing => [
        AppNavigationDestination.buyerDashboard,
        AppNavigationDestination.sellerDashboard,
        AppNavigationDestination.memberStudio,
        AppNavigationDestination.learningDashboard,
      ],
      AppTunnel.buyer => [
        AppNavigationDestination.buyerDashboard,
        AppNavigationDestination.resources,
        AppNavigationDestination.transactionRoom,
        AppNavigationDestination.businessesForSale,
        AppNavigationDestination.consulting,
      ],
      AppTunnel.seller => [
        AppNavigationDestination.sellerDashboard,
        AppNavigationDestination.transactionRoom,
        AppNavigationDestination.sellerPosts,
        AppNavigationDestination.consulting,
      ],
      AppTunnel.learning => [
        AppNavigationDestination.learningDashboard,
        AppNavigationDestination.learningMap,
        AppNavigationDestination.transactionRoom,
        AppNavigationDestination.profile,
        AppNavigationDestination.consulting,
      ],
      AppTunnel.member => [
        AppNavigationDestination.memberPricing,
        AppNavigationDestination.memberStudio,
        AppNavigationDestination.profile,
        AppNavigationDestination.memberMarketing,
      ],
    };

class AppNavigationMenu extends StatefulWidget {
  const AppNavigationMenu({
    super.key,
    this.side = PlatformSide.business,
    this.dark = true,
    this.onSideChanged,
    this.onMessages,
    this.guidePage,
    this.showPrivateUpdates = true,
    this.openDashboardMenu = false,
    this.beforeProfile,
    this.showOrganizer = true,
    this.organizerPalette = const NavigationOrganizerPalette(),
  });

  // Kept while older callers are migrated to the single acquisition app.
  final VoidCallback? onMessages;
  final String? guidePage;
  final bool showPrivateUpdates;
  final bool openDashboardMenu;
  final Widget? beforeProfile;
  final bool showOrganizer;
  final NavigationOrganizerPalette organizerPalette;
  final PlatformSide side;
  final bool dark;
  final ValueChanged<PlatformSide>? onSideChanged;

  @override
  State<AppNavigationMenu> createState() => AppNavigationMenuState();
}

class AppNavigationMenuState extends State<AppNavigationMenu> {
  final _organizerPortal = OverlayPortalController();
  final _organizerKey = GlobalKey<NavigationOrganizerState>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.showOrganizer) _organizerPortal.show();
    });
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationCenterPage()),
    );
    if (mounted) {
      setState(() {});
    }
  }

  String _label(AppNavigationDestination destination) => switch (destination) {
    AppNavigationDestination.companyData => 'Company data · owners only',
    AppNavigationDestination.usagePrivacy => 'Usage privacy',
    AppNavigationDestination.consulting => 'Personal consulting',
    AppNavigationDestination.resources => 'Resources',
    AppNavigationDestination.sellerDashboard => 'Seller dashboard',
    AppNavigationDestination.buyerDashboard => 'Buyer dashboard',
    AppNavigationDestination.transactionRoom => 'Transaction Room',
    AppNavigationDestination.dealComparison => 'Deal comparison quiz',
    AppNavigationDestination.memberStudio => 'Member dashboard',
    AppNavigationDestination.businessesForSale => 'Businesses for sale',
    AppNavigationDestination.sellerPosts => 'My posts & analytics',
    AppNavigationDestination.memberPricing => 'Pricing',
    AppNavigationDestination.memberMarketing => 'Marketing',
    AppNavigationDestination.learningDashboard => 'Learning dashboard',
    AppNavigationDestination.learningSeminars => 'Seminars',
    AppNavigationDestination.learningMap => 'Discover',
    AppNavigationDestination.profile => 'My profile',
  };

  Widget _page(
    BuildContext context,
    AppNavigationDestination destination,
  ) => switch (destination) {
    AppNavigationDestination.companyData => const CompanyDataPage(),
    AppNavigationDestination.usagePrivacy => const SizedBox.shrink(),
    AppNavigationDestination.learningDashboard => const LearningDashboardPage(),
    AppNavigationDestination.learningSeminars => const LearningDashboardPage(
      initialView: LearningView.seminars,
    ),
    AppNavigationDestination.learningMap => const LearningDashboardPage(
      initialView: LearningView.discover,
    ),
    AppNavigationDestination.consulting => const PersonalizedConsultingPage(),
    AppNavigationDestination.resources => const BuyerResourcesPage(),
    AppNavigationDestination.sellerDashboard => const SellerDashboardPage(),
    AppNavigationDestination.buyerDashboard => const DealRoomsPage(
      initialSide: PlatformSide.business,
    ),
    AppNavigationDestination.transactionRoom => const TransactionLearningPage(),
    AppNavigationDestination.dealComparison => const LearningDashboardPage(
      initialView: LearningView.quiz,
    ),
    AppNavigationDestination.businessesForSale =>
      const BusinessSaleBulletinPage(),
    AppNavigationDestination.sellerPosts => const SellerPostsPage(),
    AppNavigationDestination.memberPricing => const MemberPricingPage(),
    AppNavigationDestination.memberMarketing => const MemberMarketingPage(),
    AppNavigationDestination.memberStudio => const MemberDashboardPage(),
    AppNavigationDestination.profile =>
      BackendService.user == null
          ? AuthPage(
              onAuthenticated: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => _profilePage()),
              ),
            )
          : _profilePage(),
  };

  Widget _profilePage() => const ProfilePage();

  void _open(BuildContext context, AppNavigationDestination destination) {
    if (destination == AppNavigationDestination.usagePrivacy) {
      showUsagePrivacy(context);
      return;
    }
    _organizerKey.currentState?.close();
    if ({
      AppNavigationDestination.buyerDashboard,
      AppNavigationDestination.sellerDashboard,
      AppNavigationDestination.memberStudio,
      AppNavigationDestination.learningDashboard,
    }.contains(destination)) {
      final tunnel = switch (destination) {
        AppNavigationDestination.buyerDashboard => AppTunnel.buyer,
        AppNavigationDestination.sellerDashboard => AppTunnel.seller,
        AppNavigationDestination.memberStudio => AppTunnel.member,
        AppNavigationDestination.learningDashboard => AppTunnel.learning,
        _ => AppTunnel.landing,
      };
      AppTunnelController.select(tunnel);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: destination == AppNavigationDestination.companyData
              ? 'owner-data'
              : destination.name,
        ),
        builder: (_) => _page(context, destination),
      ),
    );
  }

  String _guidePage() {
    final controller = NovaTrainingController.instance;
    final page = widget.guidePage ?? novaGuidePageFor(context);
    return page == 'buyer/dealScreen'
        ? '$page/${controller.calculatorMode}'
        : page;
  }

  void _showPika() {
    CalculatorHelpController.instance.close();
    NovaTrainingController.instance.startPage(_guidePage());
  }

  bool _dashboardComingSoon(AppNavigationDestination destination) =>
      !privateDashboardsAvailable &&
      (destination == AppNavigationDestination.buyerDashboard ||
          destination == AppNavigationDestination.sellerDashboard);

  void openDashboardMenu() => _organizerKey.currentState?.toggleMenu();

  Widget _organizer() => NavigationOrganizer(
    key: _organizerKey,
    palette: widget.organizerPalette,
    initiallyOpen: widget.openDashboardMenu,
    compactTrailingSpace: widget.beforeProfile == null ? 0 : 112,
    activeTab:
        const {
          'landing',
          'about-us',
          'design-preview',
          'dashboards',
        }.contains(_guidePage())
        ? 0
        : _guidePage().startsWith('public-')
        ? 2
        : 1,
    onDashboard: openDashboardMenu,
    onHome: () => HomeBrandButton.open(context),
    onAbout: () => HomeBrandButton.open(context),
    help: [
      for (final topic in PublicHelpTopic.values)
        TextButton(
          key: ValueKey('help-${topic.name}'),
          style: TextButton.styleFrom(
            foregroundColor: PactBrand.navy,
            alignment: Alignment.centerLeft,
            minimumSize: const Size(0, 52),
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 700 ? 12 : 16,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(36),
            ),
          ),
          onPressed: () {
            _organizerKey.currentState?.close();
            NovaTrainingController.instance.pause();
            CalculatorHelpController.instance.close();
            AppTunnelController.select(AppTunnel.landing);
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                settings: RouteSettings(name: 'public-${topic.name}'),
                builder: (_) => PublicHelpPage(topic: topic),
              ),
            );
          },
          child: _DropdownTitle(
            child: SiteCopyText(
              'navigation.help.${topic.name}',
              switch (topic) {
                PublicHelpTopic.consultant => 'Advisory services',
                PublicHelpTopic.webinars => 'Webinars',
                PublicHelpTopic.partners => 'Partner with us',
              },
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: MediaQuery.sizeOf(context).width < 700 ? 14 : 16,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: PactBrand.navy,
              ),
            ),
          ),
        ),
    ],
    dashboards: [
      for (final (destination, description) in const [
        (
          AppNavigationDestination.buyerDashboard,
          'Track private deals and build your team.',
        ),
        (
          AppNavigationDestination.sellerDashboard,
          'Plan your succession or business transfer.',
        ),
        if (privateDashboardsAvailable)
          (
            AppNavigationDestination.memberStudio,
            'Your professional profile and deal workspace.',
          ),
        (
          AppNavigationDestination.learningDashboard,
          'Learn, compare opportunities and explore events.',
        ),
      ])
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppNavigationPill(
              destination: destination,
              label: _label(destination),
              descriptionContentKey:
                  'navigation.organizer.${destination.name}.description',
              description: description,
              selected: false,
              onPressed: _dashboardComingSoon(destination)
                  ? null
                  : () => _open(context, destination),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).width < 700 ? 68 : 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _DropdownTitle(
                    child: SiteCopyText(
                      'navigation.${destination.name}',
                      _label(destination),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: MediaQuery.sizeOf(context).width < 700
                            ? 14
                            : 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_dashboardComingSoon(destination))
              SizedBox(
                height: 36,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.sizeOf(context).width < 700
                        ? 12
                        : 16,
                  ),
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      dashboardComingSoon,
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ),
            for (final link in switch (destination) {
              _ when _dashboardComingSoon(destination) =>
                <AppNavigationDestination>[],
              AppNavigationDestination.buyerDashboard => [
                AppNavigationDestination.resources,
                AppNavigationDestination.businessesForSale,
                AppNavigationDestination.transactionRoom,
              ],
              AppNavigationDestination.sellerDashboard => [
                AppNavigationDestination.sellerPosts,
              ],
              AppNavigationDestination.memberStudio => [
                AppNavigationDestination.memberPricing,
                AppNavigationDestination.memberMarketing,
              ],
              AppNavigationDestination.learningDashboard => [
                AppNavigationDestination.learningMap,
              ],
              _ => <AppNavigationDestination>[],
            })
              TextButton(
                key: ValueKey('navigation-${link.name}'),
                onPressed: () {
                  AppTunnelController.select(switch (destination) {
                    AppNavigationDestination.buyerDashboard => AppTunnel.buyer,
                    AppNavigationDestination.sellerDashboard =>
                      AppTunnel.seller,
                    AppNavigationDestination.memberStudio => AppTunnel.member,
                    _ => AppTunnel.learning,
                  });
                  _open(context, link);
                },
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  foregroundColor: PactBrand.navy,
                  minimumSize: const Size(0, 36),
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.sizeOf(context).width < 700
                        ? 12
                        : 16,
                    vertical: 4,
                  ),
                  overlayColor: PactBrand.lilac,
                ),
                child: _DropdownTitle(
                  child: SiteText(
                    contentKey: 'copy.app_navigation_menu.m2',
                    literal: false,
                    _label(link),
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ),
          ],
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent != false) {
      NovaTrainingController.instance.currentPage = _guidePage();
    }
    final compact = MediaQuery.sizeOf(context).width < 700;
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showOrganizer)
          SizedBox(
            width: compact
                ? 0
                : organizerWidth(MediaQuery.sizeOf(context).width),
          ),
        const SizedBox(width: 8),
        if (!compact && pikaAllowedOnPage(_guidePage()))
          ListenableBuilder(
            listenable: NovaTrainingController.instance,
            builder: (context, _) =>
                (!NovaTrainingController.instance.hosted ||
                    !NovaTrainingController.instance.docked)
                ? IconButton(
                    key: const Key('pebble_page_help'),
                    tooltip: 'Pika · guide to this page',
                    onPressed: () {
                      NovaTrainingController.instance.restoreDock();
                      _showPika();
                    },
                    icon: const NovaCharacter(size: 32),
                  )
                : const SizedBox.shrink(),
          ),
        if (!compact &&
            widget.showPrivateUpdates &&
            BackendService.user != null)
          FutureBuilder<int>(
            future: MemberBetaService.unreadCount(),
            builder: (context, snapshot) => Badge(
              isLabelVisible: (snapshot.data ?? 0) > 0,
              label: SiteText(
                contentKey: 'copy.app_navigation_menu.m1',
                literal: false,
                '${snapshot.data ?? 0}',
              ),
              child: IconButton(
                tooltip: 'Private updates',
                onPressed: _openNotifications,
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: widget.dark ? Colors.white : const Color(0xFF161616),
                ),
              ),
            ),
          ),
        if (widget.beforeProfile case final action?) action,
        if (BackendService.user == null)
          IconButton(
            tooltip: 'Sign in',
            onPressed: () => _open(context, AppNavigationDestination.profile),
            icon: Icon(
              Icons.person_outline_rounded,
              size: 36,
              color: widget.dark ? Colors.white : const Color(0xFF161616),
            ),
          )
        else
          FutureBuilder<AccountProfile?>(
            future: AccountService.loadProfile(),
            builder: (context, snapshot) => Tooltip(
              message: 'My profile',
              child: Semantics(
                button: true,
                label: 'Open my profile',
                child: InkWell(
                  onTap: () => _open(context, AppNavigationDestination.profile),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 50,
                    height: 50,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.dark
                            ? Colors.white.withValues(alpha: .55)
                            : const Color(0xFFD2D0C9),
                      ),
                    ),
                    child: ProfilePhoto(
                      size: 44,
                      photoUrl: snapshot.data?.photoUrl ?? '',
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (!widget.showOrganizer) return actions;
    return OverlayPortal(
      controller: _organizerPortal,
      overlayChildBuilder: (_) =>
          current ? _organizer() : const SizedBox.shrink(),
      child: actions,
    );
  }
}

/// One shared, text-first label for every navigation dropdown option.
class _DropdownTitle extends StatelessWidget {
  const _DropdownTitle({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: child),
      const SizedBox(width: 6),
      const ExcludeSemantics(
        child: Icon(
          Icons.arrow_forward_rounded,
          size: 14,
          color: PactBrand.navy,
        ),
      ),
    ],
  );
}

/// A direct destination in the shared, horizontally scrollable top bar.
class AppNavigationPill extends StatelessWidget {
  const AppNavigationPill({
    super.key,
    this.destination,
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.child,
    this.descriptionContentKey,
    this.description,
  });
  final AppNavigationDestination? destination;
  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget child;
  final String? descriptionContentKey, description;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SiteContentService.revision,
    builder: (context, _, _) => Semantics(
      selected: selected,
      button: true,
      enabled: onPressed != null,
      child: Tooltip(
        message: descriptionContentKey == null
            ? label
            : SiteContentService.text(
                descriptionContentKey!,
                description ?? label,
              ),
        excludeFromSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('navigation-${destination?.name ?? 'home'}'),
            borderRadius: BorderRadius.circular(36),
            hoverColor: PactBrand.blueWash,
            focusColor: PactBrand.lilac,
            splashColor: PactBrand.lilac,
            onTap: onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width < 700 ? 12 : 16,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                color: selected ? PactBrand.lilac : Colors.transparent,
                borderRadius: BorderRadius.circular(36),
              ),
              child: DefaultTextStyle(
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: PactBrand.navy,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                child: IconTheme(
                  data: const IconThemeData(size: 18, color: PactBrand.blue),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
