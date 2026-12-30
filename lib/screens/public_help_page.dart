import 'package:flutter/material.dart';
import '../theme/pact_brand.dart';
import '../widgets/consulting_story.dart';
import '../widgets/webinar_story.dart';
import '../widgets/app_navigation_menu.dart';
import '../widgets/home_brand_button.dart';
import '../widgets/partner_story.dart';
import '../services/app_tunnel.dart';
import '../services/nova_training_controller.dart';
import '../widgets/calculator_help_sidebar.dart';
import '../widgets/public_site_footer.dart';

enum PublicHelpTopic {
  consultant('Advisory services'),
  webinars('Webinars'),
  partners('Partner with us');

  const PublicHelpTopic(this.label);
  final String label;
}

/// Public page foundations; content will be supplied separately by the owner.
class PublicHelpPage extends StatefulWidget {
  const PublicHelpPage({super.key, required this.topic});
  final PublicHelpTopic topic;
  static void open(BuildContext context, PublicHelpTopic topic) {
    NovaTrainingController.instance.pause();
    CalculatorHelpController.instance.close();
    AppTunnelController.select(AppTunnel.landing);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: 'public-${topic.name}'),
        builder: (_) => PublicHelpPage(topic: topic),
      ),
    );
  }

  @override
  State<PublicHelpPage> createState() => _PublicHelpPageState();
}

class _PublicHelpPageState extends State<PublicHelpPage> {
  final _scroll = ScrollController();
  PublicHelpTopic get topic => widget.topic;
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colours = switch (topic) {
      PublicHelpTopic.consultant => const [
        PactBrand.coral,
        PactBrand.lilac,
        PactBrand.blueWash,
        PactBrand.mint,
        PactBrand.coral,
      ],
      PublicHelpTopic.webinars => const [
        PactBrand.mint,
        PactBrand.coral,
        PactBrand.lilac,
        PactBrand.blueWash,
        PactBrand.mint,
      ],
      PublicHelpTopic.partners => const [
        PactBrand.lilac,
        PactBrand.blueWash,
        PactBrand.mint,
        PactBrand.coral,
        PactBrand.lilac,
      ],
    };
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  key: ValueKey('public-help-${topic.name}-background'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: colours,
                    ),
                  ),
                  child: switch (topic) {
                    PublicHelpTopic.consultant => ConsultingStory(
                      controller: _scroll,
                    ),
                    PublicHelpTopic.webinars => WebinarStory(
                      controller: _scroll,
                    ),
                    PublicHelpTopic.partners => PartnerStory(
                      controller: _scroll,
                    ),
                  },
                ),
                PublicSiteFooter(
                  scrollController: _scroll,
                  currentTopic: topic,
                ),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 20,
            left: MediaQuery.sizeOf(context).width < 700 ? 12 : 36,
            child: const HomeBrandButton(size: 38, dark: false),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 20,
            right: 12,
            child: AppNavigationMenu(
              guidePage: 'public-${topic.name}',
              dark: false,
              showPrivateUpdates: false,
            ),
          ),
        ],
      ),
    );
  }
}
