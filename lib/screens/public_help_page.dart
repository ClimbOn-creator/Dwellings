import 'package:flutter/material.dart';
import '../theme/pact_brand.dart';
import '../widgets/app_navigation_menu.dart';
import '../widgets/home_brand_button.dart';

enum PublicHelpTopic { consultant, webinars }

/// Public page foundations; content will be supplied separately by the owner.
class PublicHelpPage extends StatelessWidget {
  const PublicHelpPage({super.key, required this.topic});
  final PublicHelpTopic topic;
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
            child: Container(
              key: ValueKey('public-help-${topic.name}-background'),
              height: MediaQuery.sizeOf(context).height * 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colours,
                ),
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
