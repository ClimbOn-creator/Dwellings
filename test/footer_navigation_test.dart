import 'package:dwelling_iq/screens/public_help_page.dart';
import 'package:dwelling_iq/screens/learning_dashboard_page.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'package:dwelling_iq/screens/tunnel_pages.dart';
import 'package:dwelling_iq/services/app_tunnel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dwelling_iq/models/footer_page_content.dart';
import 'package:dwelling_iq/screens/footer_information_page.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';
import 'package:dwelling_iq/screens/deal_rooms_page.dart';
import 'package:dwelling_iq/screens/member_deal_marketplace_page.dart';
import 'package:dwelling_iq/widgets/membership_footer.dart';
import 'package:dwelling_iq/widgets/app_navigation_menu.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTunnelController.select(AppTunnel.landing);
  });
  final connectFooter = find.byKey(const Key('public-site-footer'));
  final quickLinks = find.byKey(const Key('public-footer-quick-links'));

  Future<void> scrollToFooter(WidgetTester tester) async {
    await tester.ensureVisible(connectFooter);
    await tester.pumpAndSettle();
  }

  for (final width in [390.0, 1440.0]) {
    testWidgets('all Connect pages show responsive quick links at $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final topic in PublicHelpTopic.values) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(topic),
            home: PublicHelpPage(topic: topic),
          ),
        );
        await tester.pumpAndSettle();
        await scrollToFooter(tester);
        expect(quickLinks, findsOneWidget);
        final note = find.text('Pactus · Your path to business ownership.');
        expect(note, findsOneWidget);
        if (width > 970) {
          expect(
            tester.getTopLeft(quickLinks).dx,
            greaterThan(tester.getTopRight(note).dx),
          );
        } else {
          expect(
            tester.getTopLeft(quickLinks).dy,
            greaterThan(tester.getBottomRight(note).dy),
          );
        }
        expect(find.text('Terms of service'), findsOneWidget);
        for (final page in PublicHelpTopic.values) {
          expect(
            find.byKey(ValueKey('footer-connect-${page.name}')),
            findsOneWidget,
          );
        }
        for (final route in [
          'buyerDashboard',
          'sellerDashboard',
          'memberStudio',
          'learningDashboard',
        ]) {
          expect(
            find.byKey(ValueKey('footer-dashboard-$route')),
            findsOneWidget,
          );
        }
        final top = find.byKey(const Key('public-footer-back-to-top'));
        await tester.ensureVisible(top);
        await tester.tap(top);
        await tester.pumpAndSettle();
        final storyScroll = find
            .ancestor(of: connectFooter, matching: find.byType(Scrollable))
            .first;
        expect(tester.state<ScrollableState>(storyScroll).position.pixels, 0);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Connect footer opens Terms, another Connect page and Learning', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PublicHelpPage(topic: PublicHelpTopic.partners)),
    );
    await tester.pumpAndSettle();
    await scrollToFooter(tester);
    final terms = find.byKey(const Key('footer-link-terms'));
    await tester.ensureVisible(terms);
    await tester.tap(terms);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FooterInformationPage>(find.byType(FooterInformationPage))
          .topic,
      FooterTopic.terms,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    final advisory = find.byKey(const ValueKey('footer-connect-consultant'));
    await tester.ensureVisible(advisory);
    await tester.tap(advisory);
    await tester.pumpAndSettle();
    expect(
      tester.widget<PublicHelpPage>(find.byType(PublicHelpPage)).topic,
      PublicHelpTopic.consultant,
    );
    await scrollToFooter(tester);

    final learning = find.byKey(
      const ValueKey('footer-dashboard-learningDashboard'),
    );
    await tester.ensureVisible(learning);
    await tester.tap(learning);
    await tester.pumpAndSettle();
    expect(find.byType(LearningDashboardPage), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'About story shows the background film, pledge and editable team slots at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(
            home: FooterInformationPage(topic: FooterTopic.approach),
          ),
        );
        await tester.pumpAndSettle();
        final film = find.byKey(const Key('about-river-film'));
        final introduction = find
            .descendant(
              of: find.byKey(const Key('information-introduction')),
              matching: find.byType(Material),
            )
            .first;
        expect(
          tester.getTopLeft(film).dy,
          lessThan(tester.getTopLeft(introduction).dy),
        );
        final introTop = tester.getTopLeft(introduction).dy;
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(200);
        await tester.pump();
        expect(tester.getTopLeft(introduction).dy, closeTo(introTop - 200, 1));
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(0);
        await tester.pump();
        await tester.scrollUntilVisible(
          film,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await Scrollable.ensureVisible(tester.element(film), alignment: .4);
        await tester.pumpAndSettle();
        expect(find.text('Watch the river film'), findsNothing);
        expect(find.byType(Dialog), findsNothing);
        for (final text in [
          'Of our profits. For water conservation.',
          'Moose',
          'Karl',
          'Potato',
        ]) {
          await tester.scrollUntilVisible(
            find.text(text),
            400,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(text), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  testWidgets('Privacy page opens usage settings outside navigation menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FooterInformationPage(topic: FooterTopic.privacy),
      ),
    );
    await tester.pumpAndSettle();
    final settings = find.byKey(const Key('privacy-usage-settings'));
    await tester.scrollUntilVisible(
      settings,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(settings), alignment: .3);
    await tester.pumpAndSettle();
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Optional usage measurement'),
      ),
      findsOneWidget,
    );
    expect(find.text('No thanks'), findsOneWidget);
    expect(find.text('Allow usage counts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('only the four Pactus links open dedicated pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: MembershipFooter())),
      ),
    );
    expect(find.byKey(const Key('footer-link-directory')), findsNothing);
    expect(find.byKey(const Key('footer-link-buyer-leads')), findsNothing);
    for (final topic in FooterTopic.values.where(
      (topic) => topic.isInformationPage,
    )) {
      final link = find.byKey(Key('footer-link-${topic.slug}'));
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      if (topic == FooterTopic.approach) {
        expect(find.byType(DesignPreviewPage), findsOneWidget);
      } else {
        expect(
          tester
              .widget<FooterInformationPage>(find.byType(FooterInformationPage))
              .topic,
          topic,
        );
      }
      expect(find.text(topic.content.headline), findsOneWidget);
      expect(tester.takeException(), isNull, reason: topic.name);
      if (topic == FooterTopic.approach) {
        Navigator.of(tester.element(find.byType(DesignPreviewPage))).pop();
      } else {
        await tester.tap(find.byTooltip('Back'));
      }
      await tester.pumpAndSettle();
      expect(find.byType(FooterInformationPage), findsNothing);
      expect(find.byType(DesignPreviewPage), findsNothing);
    }
  });
  testWidgets(
    'every footer page fits a phone and section links scroll to content',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final topic in FooterTopic.values.where(
        (topic) => topic.isInformationPage,
      )) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(topic),
            home: FooterInformationPage(topic: topic),
          ),
        );
        await tester.pumpAndSettle();
        final section = find.byKey(const Key('footer-section-1'));
        await tester.scrollUntilVisible(
          section,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        // Keep section controls below the floating organizer.
        await Scrollable.ensureVisible(tester.element(section), alignment: .4);
        await tester.pumpAndSettle();
        await tester.tap(section);
        await tester.pumpAndSettle();
        final target = find.text(topic.content.sections[1].body);
        expect(tester.getTopLeft(target).dy, lessThan(844));
        await tester.drag(
          find.byType(CustomScrollView).first,
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: topic.name);
      }
    },
  );
  testWidgets(
    'footer-only topics are absent from dropdown and company email starts unpublished',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FooterInformationPage(topic: FooterTopic.contact),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Company email coming soon'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Company email coming soon'), findsOneWidget);
      expect(find.text('Email Pactus'), findsNothing);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 6000),
      );
      await tester.pumpAndSettle();
      final popup = find.byType(AppNavigationPill);
      for (final label in [
        'Blueprint',
        'Buyer readiness',
        'Expert directory',
        'Buyer leads',
        'Our approach',
        'Privacy',
        'Terms',
        'Contact',
      ]) {
        expect(
          find.descendant(of: popup, matching: find.text(label)),
          findsNothing,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('six tool links bypass the introduction pages', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const topics = [
      FooterTopic.blueprint,
      FooterTopic.readiness,
      FooterTopic.dealScreen,
      FooterTopic.pipeline,
      FooterTopic.memberStudio,
      FooterTopic.consulting,
    ];
    for (final topic in topics) {
      AppTunnelController.select(AppTunnel.landing);
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(topic),
          home: const Scaffold(
            body: SingleChildScrollView(child: MembershipFooter()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('footer-link-${topic.slug}')));
      await tester.pumpAndSettle();
      expect(
        find.byType(FooterInformationPage),
        findsNothing,
        reason: topic.name,
      );
      expect(
        find.byType(footerDestination(topic).runtimeType),
        findsOneWidget,
        reason: topic.name,
      );
      expect(tester.takeException(), isNull, reason: topic.name);
    }
  });
  test(
    'acquisition and professional destinations route directly to existing tools',
    () {
      expect(
        footerDestination(FooterTopic.blueprint),
        isA<AcquisitionBlueprintPage>(),
      );
      expect(
        footerDestination(FooterTopic.readiness),
        isA<BuyerReadinessPage>(),
      );
      expect(
        (footerDestination(FooterTopic.dealScreen) as DealRoomsPage)
            .initialView,
        BuyerDashboardView.dealScreen,
      );
      expect(
        footerToolDestination(FooterTopic.directory),
        isA<MemberDashboardPage>(),
      );
      expect(
        (footerToolDestination(FooterTopic.buyerLeads) as MemberDashboardPage)
            .initialView,
        MemberDashboardView.opportunities,
      );
      expect(
        footerDestination(FooterTopic.memberStudio),
        isA<MemberDashboardPage>(),
      );
      expect(footerDestination(FooterTopic.pipeline), isA<DealRoomsPage>());
      for (final topic in FooterTopic.values) {
        expect(FooterTopic.fromModule('footer-${topic.slug}'), topic);
      }
      expect(FooterTopic.fromModule('buyer-dashboard'), isNull);
    },
  );
}
