import 'package:flutter/material.dart';
import '../theme/pact_brand.dart';
import '../widgets/consulting_story.dart';
import '../widgets/webinar_story.dart';
import '../widgets/app_navigation_menu.dart';
import '../widgets/home_brand_button.dart';

enum PublicHelpTopic { consultant, webinars }

/// Public page foundations; content will be supplied separately by the owner.
class PublicHelpPage extends StatefulWidget {
  const PublicHelpPage({super.key, required this.topic});
  final PublicHelpTopic topic;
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
    final colours = topic == PublicHelpTopic.consultant
        ? const [
            PactBrand.coral,
            PactBrand.lilac,
            PactBrand.blueWash,
            PactBrand.mint,
            PactBrand.coral,
          ]
        : const [
            PactBrand.mint,
            PactBrand.coral,
            PactBrand.lilac,
            PactBrand.blueWash,
            PactBrand.mint,
          ];
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Container(
              key: ValueKey('public-help-${topic.name}-background'),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colours,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: DriftingConsultingGradient(colours: colours),
                    ),
                  ),
                  if (topic == PublicHelpTopic.consultant)
                    ConsultingStory(controller: _scroll)
                  else
                    WebinarStory(
                      controller: _scroll,
                      onConsulting: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PublicHelpPage(
                            topic: PublicHelpTopic.consultant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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
