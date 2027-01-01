import 'package:flutter/material.dart';
import '../models/home_pitch_content.dart';
import '../theme/pact_brand.dart';
import 'marketing_motion.dart';
import 'site_copy_text.dart';
import 'site_image.dart';

/// Retired standalone pitch layout; intentionally not mounted by public pages.
/// Slot IDs remain registered so earlier owner edits can still be recovered.
class HomePitchStory extends StatelessWidget {
  const HomePitchStory({super.key, required this.controller});
  final ScrollController controller;

  Widget _copy(String id, {double size = 18, bool heading = false}) =>
      SiteCopyText(
        id,
        homePitchCopy[id]!,
        style: TextStyle(
          fontFamily: 'PactInter',
          color: PactBrand.navy,
          fontSize: size,
          height: heading ? 1.12 : 1.55,
          fontWeight: heading ? FontWeight.w500 : FontWeight.w400,
        ),
      );

  Widget _section({
    required double margin,
    required List<Color> colours,
    required Widget child,
  }) => Container(
    padding: EdgeInsets.symmetric(horizontal: margin, vertical: 80),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colours,
      ),
    ),
    child: MarketingReveal(controller: controller, child: child),
  );

  Widget _panel(Widget child) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .7),
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );

  Widget _challenge(String role, IconData icon) => _panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: PactBrand.blue, size: 28),
        const SizedBox(height: 16),
        _copy('home.pitch.problem.$role.title', size: 24, heading: true),
        const SizedBox(height: 14),
        _copy('home.pitch.problem.$role.body'),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 800;
      final margin = box.maxWidth < 600 ? 24.0 : box.maxWidth * .09;
      final heading = compact ? 36.0 : 52.0;
      return Column(
        key: const ValueKey('home-pitch-story'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(
            margin: margin,
            colours: const [PactBrand.mint, PactBrand.blueWash],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _copy('home.pitch.problem.title', size: heading, heading: true),
                const SizedBox(height: 28),
                _copy('home.pitch.problem.body', size: 20),
                const SizedBox(height: 40),
                if (compact) ...[
                  _challenge('buyer', Icons.search_rounded),
                  const SizedBox(height: 16),
                  _challenge('seller', Icons.storefront_outlined),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _challenge('buyer', Icons.search_rounded),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 72,
                        ),
                        child: Icon(
                          Icons.sync_alt_rounded,
                          color: PactBrand.blue,
                          size: 32,
                        ),
                      ),
                      Expanded(
                        child: _challenge('seller', Icons.storefront_outlined),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                Center(
                  child: _copy(
                    'home.pitch.problem.bridge',
                    size: 21,
                    heading: true,
                  ),
                ),
              ],
            ),
          ),
          _section(
            margin: margin,
            colours: const [PactBrand.blueWash, PactBrand.lilac],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _copy(
                  'home.pitch.solution.title',
                  size: heading,
                  heading: true,
                ),
                const SizedBox(height: 28),
                _copy('home.pitch.solution.body', size: 20),
                const SizedBox(height: 40),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: GestureDetector(
                    key: const ValueKey('home-guided-path-image'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openPath(context),
                    child: _pathImage(),
                  ),
                ),
                const SizedBox(height: 16),
                _copy('home.pitch.path.caption', size: 15),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openPath(context),
                    icon: const Icon(Icons.zoom_in),
                    label: _copy('home.pitch.path.zoom', size: 15),
                  ),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, inner) {
                    final columns = compact ? 1 : 2;
                    final width =
                        (inner.maxWidth - (columns - 1) * 16) / columns;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (var i = 0; i < 7; i++)
                          SizedBox(
                            width: width,
                            child: _panel(
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${i + 1}'.padLeft(2, '0'),
                                    style: const TextStyle(
                                      fontFamily: 'PactInter',
                                      color: PactBrand.blue,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _copy(
                                          'home.pitch.path.$i.title',
                                          size: 21,
                                          heading: true,
                                        ),
                                        const SizedBox(height: 10),
                                        _copy(
                                          'home.pitch.path.$i.body',
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          _section(
            margin: margin,
            colours: const [PactBrand.lilac, PactBrand.mint],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _copy(
                  'home.pitch.workspaces.title',
                  size: heading,
                  heading: true,
                ),
                const SizedBox(height: 28),
                if (compact) ...[
                  _copy('home.pitch.workspaces.body', size: 20),
                  const SizedBox(height: 28),
                  _learningImage(),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _copy('home.pitch.workspaces.body', size: 20),
                      ),
                      const SizedBox(width: 48),
                      Expanded(flex: 5, child: _learningImage()),
                    ],
                  ),
                const SizedBox(height: 14),
                _copy('home.pitch.workspaces.caption', size: 15),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, inner) {
                    final columns = compact ? 1 : 2;
                    final width =
                        (inner.maxWidth - (columns - 1) * 16) / columns;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final (id, icon) in const [
                          ('learning', Icons.school_outlined),
                          ('buyer', Icons.search_rounded),
                          ('seller', Icons.storefront_outlined),
                          ('member', Icons.handshake_outlined),
                        ])
                          SizedBox(
                            width: width,
                            child: _panel(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(icon, color: PactBrand.blue, size: 28),
                                  const SizedBox(height: 16),
                                  _copy(
                                    'home.pitch.workspace.$id.title',
                                    size: 24,
                                    heading: true,
                                  ),
                                  const SizedBox(height: 14),
                                  _copy('home.pitch.workspace.$id.body'),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _learningImage() => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: AspectRatio(
      aspectRatio: 3 / 2,
      child: SiteImage(
        contentKey: 'image.home.pitch.learning',
        original: Image.asset(
          'assets/images/pactus-home-learning-resources.jpg',
          width: double.infinity,
          fit: BoxFit.contain,
          semanticLabel: 'Learning and preparation at a desk',
        ),
      ),
    ),
  );

  Widget _pathImage() => AspectRatio(
    aspectRatio: 1671 / 941,
    child: SiteImage(
      contentKey: 'image.home.pitch.guided_path',
      original: Image.asset(
        'assets/images/pactus-home-guided-path.jpg',
        width: double.infinity,
        fit: BoxFit.contain,
        semanticLabel:
            'Seven-stage guided acquisition path; explained in the text below',
      ),
    ),
  );

  void _openPath(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => Dialog.fullscreen(
      backgroundColor: Colors.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: .5,
              maxScale: 5,
              child: Center(child: _pathImage()),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    ),
  );
}
