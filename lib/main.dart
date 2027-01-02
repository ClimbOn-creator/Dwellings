import 'services/requested_pactus_logo_update.dart';
import 'screens/webinar_admin_page.dart';
import 'screens/public_help_page.dart';
import 'screens/design_preview_page.dart';
import 'widgets/dashboard_coming_soon.dart';
import 'widgets/workspace_destination.dart';
import 'widgets/workspace_role_gate.dart';
import 'screens/pact_web_messages.dart';
import 'widgets/app_display_scale.dart';
import 'screens/dashboard_showcase_page.dart';
import 'widgets/affinity_button_gradients.dart';
import 'screens/company_data_page.dart';
import 'services/usage_analytics_service.dart';
import 'widgets/company_data_access.dart';
import 'screens/tunnel_pages.dart';
import 'screens/buyer_resources_page.dart';
import 'services/app_tunnel.dart';
import 'widgets/calculator_help_sidebar.dart';
import 'widgets/nova_training_host.dart';
import 'models/footer_page_content.dart';
import 'screens/footer_information_page.dart';
import 'screens/assistant_workspace_page.dart';
import 'screens/transaction_learning_page.dart';
import 'screens/learning_dashboard_page.dart';
import 'widgets/site_inline_editor.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/platform_side.dart';
import 'screens/deal_rooms_page.dart';
import 'screens/seller_dashboard_page.dart';
import 'screens/member_deal_marketplace_page.dart';
import 'screens/content_studio_page.dart';
import 'screens/notification_center_page.dart';
import 'screens/professional_onboarding_page.dart';
import 'screens/acquisition_support_page.dart';
import 'services/backend_service.dart';
import 'services/site_content_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendService.initialize();
  await UsageAnalyticsService.initialize();
  final preferences = await SharedPreferences.getInstance();
  await preferences.setBool('affinity.landing.motion', true);
  await SiteContentService.initialize();
  await RequestedPactusLogoUpdate.publishIfNeeded();
  await AcquisitionFoundation.load();
  runApp(const AffinityApp());
}

class AffinityApp extends StatelessWidget {
  const AffinityApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF090909);
    const blue = Color(0xFF252525);
    const paper = Color(0xFFF7F7F7);
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, surface: paper)
          .copyWith(
            primary: const Color(0xFF252525),
            secondary: const Color(0xFF6C6A66),
          ),
      scaffoldBackgroundColor: paper,
      textTheme: GoogleFonts.spaceGroteskTextTheme(),
    );
    return MaterialApp(
      navigatorKey: novaNavigatorKey,
      navigatorObservers: [
        siteEditorRouteObserver,
        CalculatorHelpRouteObserver(),
        UsageNavigationObserver(),
      ],
      builder: (context, child) => AppDisplayScale(
        child: NovaTrainingHost(
          navigatorKey: novaNavigatorKey,
          child: CalculatorHelpHost(
            child: UsagePrivacyHost(
              child: WorkspaceRoleGate(
                child: SiteEditorShell(child: child ?? const SizedBox.shrink()),
              ),
            ),
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
      title: 'Pactus',
      theme: AffinityButtonGradients.apply(
        base.copyWith(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _AffinityPageTransitionsBuilder(),
              TargetPlatform.iOS: _AffinityPageTransitionsBuilder(),
              TargetPlatform.macOS: _AffinityPageTransitionsBuilder(),
              TargetPlatform.windows: _AffinityPageTransitionsBuilder(),
              TargetPlatform.linux: _AffinityPageTransitionsBuilder(),
              TargetPlatform.fuchsia: _AffinityPageTransitionsBuilder(),
            },
          ),
          textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD9D9D9)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
      home: _initialPage(),
    );
  }

  Widget _initialPage() {
    final module =
        Uri.base.queryParameters['module'] ?? BackendService.pendingAuthModule;
    BackendService.pendingAuthModule = null;
    if (module == 'messages')
      return PactWebMessagesPage(threadId: Uri.base.queryParameters['thread']);
    AppTunnelController.select(AppTunnelController.forModule(module));
    final footerTopic = FooterTopic.fromModule(module);
    if (footerTopic != null) return footerDestination(footerTopic);

    return switch (module) {
      'webinar-admin' => const WebinarAdminPage(),
      'learning-dashboard' => const LearningDashboardPage(),
      'learning-prepare' => const LearningDashboardPage(
        initialView: LearningView.prepare,
      ),
      'learning-search' => const LearningDashboardPage(
        initialView: LearningView.search,
      ),
      'learning-seminars' => const LearningDashboardPage(
        initialView: LearningView.seminars,
      ),
      'buyer-pipeline' => const DealRoomsPage(
        initialView: BuyerDashboardView.pipeline,
      ),
      'learning-transaction-room' || 'learning-pipeline' =>
        const LearningDashboardPage(initialView: LearningView.room),
      'learning-quiz' => const LearningDashboardPage(
        initialView: LearningView.quiz,
      ),
      'acquisition-journey' || 'learning-map' => const LearningDashboardPage(
        initialView: LearningView.discover,
      ),
      'business' => const AcquisitionSupportPage(),
      'property' => const AcquisitionSupportPage(),
      'business-calculator' => const DealRoomsPage(
        initialSide: PlatformSide.business,
        initialView: BuyerDashboardView.dealScreen,
      ),
      'property-calculator' => const AcquisitionSupportPage(),
      'network' => const AcquisitionSupportPage(),
      'resources' => const BuyerResourcesPage(),
      'seller-posts' => const SellerPostsPage(),
      'consultant' || 'public-consultant' => const PublicHelpPage(
        topic: PublicHelpTopic.consultant,
      ),
      'webinars' || 'public-webinars' => const PublicHelpPage(
        topic: PublicHelpTopic.webinars,
      ),
      'partner-with-us' || 'public-partners' => const PublicHelpPage(
        topic: PublicHelpTopic.partners,
      ),
      'about-us' || 'design-preview' => const DesignPreviewPage(),
      'dashboards' || 'dashboard' => const DashboardShowcasePage(),
      'member-pricing' => const MemberPricingPage(),
      'member-marketing' => const MemberMarketingPage(),
      'seller-transaction-room' => const TransactionLearningPage(),
      'document-guides' => const TransactionLearningPage(),
      'transaction-room' => const TransactionLearningPage(),
      'buyer-learning' => const AcquisitionBlueprintPage(),
      'seller-learning' => const SellerDashboardPage(
        initialView: SellerDashboardView.plan,
        learning: true,
      ),
      'member-onboarding' => const MemberDashboardPage(
        initialView: MemberDashboardView.profile,
      ),
      'buyer-dashboard' => const DealRoomsPage(
        initialSide: PlatformSide.business,
      ),
      'seller-dashboard' ||
      'succession-transfer' => const SellerDashboardPage(),
      'deal-rooms' => const DealRoomsPage(initialSide: PlatformSide.business),
      'deal-comparison' => const LearningDashboardPage(
        initialView: LearningView.quiz,
      ),
      'bulletin-board' ||
      'businesses-for-sale' => const BusinessSaleBulletinPage(),
      'member-studio' || 'member-dashboard' => const MemberDashboardPage(),
      'member-roi' => const MemberDashboardPage(
        initialView: MemberDashboardView.roi,
      ),
      'personal-consulting' => const PersonalizedConsultingPage(),
      'owner-data' => const CompanyDataPage(),
      'content-studio' => const ContentStudioPage(),
      'notifications' => const NotificationCenterPage(),
      'professional-onboarding' => const ProfessionalOnboardingPage(),
      'landing' => const AcquisitionSupportPage(),
      'acquisition-support' => const AcquisitionSupportPage(),
      _ => Builder(
        builder: (context) {
          final role = WorkspaceRoleScope.of(context);
          if (role == null) return const AcquisitionSupportPage();
          if (!privateDashboardsAvailable) return const LearningDashboardPage();
          return workspaceHome(role);
        },
      ),
    };
  }
}

class _AffinityPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AffinityPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
