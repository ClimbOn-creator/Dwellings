import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/design_preview_content.dart';
import '../theme/pact_brand.dart';
import '../models/about_story_content.dart';
import '../models/footer_page_content.dart';
import '../services/site_content_service.dart';
import '../widgets/app_navigation_menu.dart';
import '../widgets/home_brand_button.dart';
import '../widgets/navigation_organizer.dart';
import '../widgets/site_copy_text.dart';
import '../widgets/site_parallax_image.dart';
import '../widgets/site_image.dart';
import '../widgets/public_site_footer.dart';
import '../models/home_section_copy.dart';
import '../services/app_tunnel.dart';
import 'learning_dashboard_page.dart';

const _forest = PactBrand.navy;
const _muted = PactBrand.navy;
const _accents = [
  PactBrand.blue,
  PactBrand.coral,
  PactBrand.blue,
  PactBrand.blue,
  PactBrand.coral,
];
// The hero and introduction start blue → green, then this cycle continues.
const _sectionTints = [
  PactBrand.coral,
  PactBrand.lilac,
  PactBrand.blueWash,
  PactBrand.mint,
  PactBrand.coral,
  PactBrand.lilac,
  PactBrand.blueWash,
];
const _homeStorySummaries = [
  'home.story.purposeSummary',
  'home.story.originSummary',
  'home.story.teamSummary',
  'home.story.pledgeSummary',
  'home.story.approachSummary',
  'home.story.communitySummary',
];

/// About Pactus, retaining the approved animation design and published slot IDs.
class DesignPreviewPage extends StatelessWidget {
  const DesignPreviewPage({
    super.key,
    this.openDashboardMenu = false,
    this.homeContent = false,
  });
  final bool openDashboardMenu;
  final bool homeContent;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteContentService.editing,
    builder: (context, editing, _) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations:
            editing || (homeContent && MediaQuery.disableAnimationsOf(context)),
      ),
      child: _DesignPreviewBody(
        openDashboardMenu: openDashboardMenu,
        homeContent: homeContent,
      ),
    ),
  );
}

class _DesignPreviewBody extends StatefulWidget {
  const _DesignPreviewBody({
    required this.openDashboardMenu,
    required this.homeContent,
  });
  final bool openDashboardMenu;
  final bool homeContent;
  @override
  State<_DesignPreviewBody> createState() => _DesignPreviewBodyState();
}

class _DesignPreviewBodyState extends State<_DesignPreviewBody> {
  final _scroll = ScrollController();
  final _navigation = GlobalKey<AppNavigationMenuState>();
  final _intro = GlobalKey();
  final _gallery = GlobalKey();
  final _projects = List.generate(
    designPreviewImages.length,
    (_) => GlobalKey(),
  );
  void _jump(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      alignment: .12,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
    );
  }

  void _dashboards() => _navigation.currentState?.openDashboardMenu();

  void _openLearning(LearningView section) {
    AppTunnelController.select(AppTunnel.learning);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'learning-dashboard'),
        builder: (_) => LearningDashboardPage(initialView: section),
      ),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  String _fallback(String id) {
    if (widget.homeContent && homeSectionCopy.containsKey(id)) {
      return homeSectionCopy[id]!;
    }
    final about = FooterTopic.approach.content;
    if (id == 'footer.page.approach.headline') return about.headline;
    if (id == 'footer.page.approach.intro') return about.intro;
    final section = RegExp(
      r'^footer\.page\.approach\.section\.(\d+)\.(title|body|point\.(\d+))$',
    ).firstMatch(id);
    if (section != null) {
      final content = about.sections[int.parse(section[1]!)];
      if (section[2] == 'title') return content.title;
      if (section[2] == 'body') return content.body;
      return content.points[int.parse(section[3]!)];
    }
    return (aboutStoryCopy[id] ?? designPreviewCopy[id])!;
  }

  Widget _copy(
    String id, {
    double size = 18,
    Color color = _forest,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  }) => SiteCopyText(
    id,
    _fallback(id),
    style: TextStyle(
      fontFamily: 'PactInter',
      fontSize: widget.homeContent && size >= 15 && size <= 24
          ? size + 2
          : size,
      color: widget.homeContent ? const Color(0xFF101010) : color,
      fontWeight: weight,
      height: height,
      letterSpacing: size > 30 ? -size * .045 : -.3,
    ),
  );

  Widget _reveal(Widget child, {int delay = 0, double fromX = 0}) =>
      _Reveal(scroll: _scroll, delay: delay, fromX: fromX, child: child);

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      textTheme: Theme.of(context).textTheme.apply(fontFamily: 'PactInter'),
    ),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, bounds) {
          final mobile = bounds.maxWidth < 600;
          final projectIndices = [
            for (var i = 0; i < designPreviewImages.length; i++)
              if (!widget.homeContent || i != 6) i,
          ];
          final margin = mobile ? 24.0 : bounds.maxWidth * .09;
          final logoLeft = mobile
              ? 12.0
              : bounds.maxWidth < 900
              ? 16.0
              : 36.0;
          return Stack(
            children: [
              SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.homeContent) ...[
                      _homeHero(margin, mobile),
                      _learningBanner(margin),
                    ] else
                      _hero(margin, mobile),
                    Container(
                      key: _intro,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            PactBrand.blueWash,
                            PactBrand.mint,
                            Color.lerp(
                              PactBrand.mint,
                              _sectionTints.first,
                              .5,
                            )!,
                          ],
                        ),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: margin,
                        vertical: widget.homeContent
                            ? (mobile ? 54 : 76)
                            : (mobile ? 88 : 140),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _reveal(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 850),
                              child: _copy(
                                'footer.page.approach.headline',
                                size: mobile ? 36 : 54,
                                weight: FontWeight.w600,
                                height: 1.08,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 650),
                            child: widget.homeContent
                                ? _homeDetails(
                                    'home.story.overview',
                                    _copy('footer.page.approach.intro'),
                                  )
                                : _reveal(
                                    _copy(
                                      'footer.page.approach.intro',
                                      size: mobile ? 18 : 22,
                                      color: _muted,
                                    ),
                                    delay: 100,
                                  ),
                          ),
                          SizedBox(height: widget.homeContent ? 20 : 56),
                          _ArrowButton(
                            label: 'preview.scroll',
                            down: true,
                            onTap: () => _jump(_gallery),
                            iconOnly: true,
                            dark: false,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      key: _gallery,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final i in projectIndices)
                          _project(i, mobile, margin),
                      ],
                    ),
                    Container(
                      key: const Key('preview-close-section'),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _projectBottomColor(projectIndices.last),
                            PactBrand.mint,
                            PactBrand.coral,
                            PactBrand.lilac,
                            PactBrand.blueWash,
                          ],
                        ),
                      ),
                      padding: EdgeInsets.fromLTRB(margin, 100, margin, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _reveal(
                            _copy(
                              'preview.close.eyebrow',
                              size: 13,
                              color: _forest,
                            ),
                          ),
                          const SizedBox(height: 38),
                          _reveal(
                            _copy(
                              'preview.close.title',
                              size: mobile ? 52 : 100,
                              height: 1.02,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 48),
                          _ArrowButton(
                            label: 'preview.close.action',
                            onTap: _dashboards,
                            dark: false,
                          ),
                        ],
                      ),
                    ),
                    PublicSiteFooter(
                      scrollController: _scroll,
                      horizontalPadding: margin,
                    ),
                  ],
                ),
              ),
              if (widget.homeContent)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: MediaQuery.paddingOf(context).top + 86,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [PactBrand.white, Color(0x00FFFFFF)],
                          stops: [0.68, 1],
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + 20,
                left: logoLeft,
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, _) {
                    final progress =
                        (_scroll.hasClients ? _scroll.offset / 500 : 0.0).clamp(
                          0.0,
                          1.0,
                        );
                    final shift = math.min(14.0, logoLeft - 8.0);
                    final wide = math.max(
                      0.0,
                      (bounds.maxWidth - organizerWidth(bounds.maxWidth)) / 2 -
                          logoLeft -
                          6,
                    );
                    final compact = math.min(
                      wide * .8,
                      mobile ? wide : margin - (logoLeft - shift) - 9,
                    );
                    return Transform.translate(
                      offset: Offset(-shift * progress, 0),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: wide + (compact - wide) * progress,
                        ),
                        child: HomeBrandButton(
                          key: const Key('home-scrolling-logo'),
                          size: 52 - 14 * progress,
                          dark: false,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + 20,
                right: mobile ? 12 : 30,
                child: AppNavigationMenu(
                  key: _navigation,
                  dark: false,
                  openDashboardMenu: widget.openDashboardMenu,
                  guidePage: 'landing',
                  organizerPalette: const NavigationOrganizerPalette(),
                  showPrivateUpdates: false,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _homeHero(double margin, bool mobile) {
    final viewport = MediaQuery.sizeOf(context);
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 82),
      child: DecoratedBox(
        key: const Key('home-full-width-banner'),
        decoration: const BoxDecoration(color: PactBrand.navy),
        child: Stack(
          children: [
            Positioned.fill(
              child: SiteParallaxImage(
                controller: _scroll,
                contentKey: 'image.home.ownership_banner',
                asset: 'assets/images/commercial-atrium.jpg',
                maxTravel: 35,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: mobile
                          ? Alignment.bottomCenter
                          : Alignment.centerLeft,
                      end: mobile ? Alignment.topCenter : Alignment.centerRight,
                      colors: const [
                        Color(0xFF102332),
                        Color(0xED152E3D),
                        Color(0x48245157),
                        Color(0x18DDD4F0),
                      ],
                      stops: mobile
                          ? const [0, .35, .70, 1]
                          : const [0, .40, .76, 1],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                margin,
                mobile ? 155 : 120,
                margin,
                mobile ? 50 : 110,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: mobile ? double.infinity : viewport.width * .52,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: _reveal(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final id in [
                              'preview.hero.first',
                              'preview.hero.second',
                            ])
                              SiteCopyText(
                                id,
                                _fallback(id),
                                style: TextStyle(
                                  color: PactBrand.white,
                                  fontSize: mobile
                                      ? 44
                                      : (viewport.width * .061).clamp(48, 94),
                                  fontWeight: FontWeight.w600,
                                  height: 1.02,
                                  letterSpacing: -2.6,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _reveal(
                      SiteCopyText(
                        'home.banner.summary',
                        _fallback('home.banner.summary'),
                        style: const TextStyle(
                          color: Color(0xFFE4EFEB),
                          fontSize: 19,
                          height: 1.35,
                        ),
                      ),
                      delay: 80,
                    ),
                    const SizedBox(height: 30),
                    _reveal(
                      Wrap(
                        spacing: 14,
                        runSpacing: 12,
                        children: [
                          _ArrowButton(
                            label: 'home.banner.learning',
                            onTap: () => _openLearning(LearningView.home),
                            dark: false,
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: PactBrand.white,
                              minimumSize: const Size(0, 50),
                            ),
                            onPressed: () => _jump(_projects[1]),
                            icon: const Icon(Icons.south_rounded, size: 17),
                            label: SiteCopyText(
                              'home.banner.story',
                              _fallback('home.banner.story'),
                            ),
                          ),
                        ],
                      ),
                      delay: 150,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _learningBanner(double margin) => Container(
    key: const Key('home-learning-banner'),
    padding: EdgeInsets.symmetric(horizontal: margin, vertical: 48),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [PactBrand.blueWash, PactBrand.lilac, PactBrand.mint],
      ),
      border: Border(bottom: BorderSide(color: Color(0x24102332))),
    ),
    child: LayoutBuilder(
      builder: (context, bounds) {
        const paths = [
          (LearningView.discover, Icons.explore_outlined, 'discover'),
          (LearningView.prepare, Icons.checklist_outlined, 'prepare'),
          (LearningView.search, Icons.manage_search_outlined, 'search'),
        ];
        final cardWidth = bounds.maxWidth < 520
            ? bounds.maxWidth
            : (bounds.maxWidth - 28) / 3;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: _copy(
                'home.learningPaths.heading',
                size: 34,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 14,
              runSpacing: 12,
              children: [
                for (var i = 0; i < paths.length; i++)
                  SizedBox(
                    width: cardWidth,
                    child: _reveal(
                      OutlinedButton(
                        onPressed: () => _openLearning(paths[i].$1),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          foregroundColor: PactBrand.navy,
                          backgroundColor: const Color(0xF4FFFFFF),
                          side: const BorderSide(color: Color(0x27102332)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(paths[i].$2, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    paths[i].$1.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  _copy(
                                    'home.learningPaths.${paths[i].$3}',
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 17),
                          ],
                        ),
                      ),
                      delay: i * 90,
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );

  Widget _homeDetails(String summary, Widget details) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _copy(summary, size: 17, height: 1.45),
      if (SiteContentService.editing.value)
        details
      else
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          maintainState: true,
          title: _copy(
            'home.story.readMore',
            size: 14,
            weight: FontWeight.w600,
          ),
          children: [details],
        ),
    ],
  );

  Widget _hero(double margin, bool mobile) {
    final viewport = MediaQuery.sizeOf(context);
    final height = math.max(mobile ? 680.0 : 740.0, viewport.height * .92);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [PactBrand.white, PactBrand.blueWash],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _scroll,
                builder: (context, _) => CustomPaint(
                  painter: _LandingRulePainter(
                    offset: MediaQuery.disableAnimationsOf(context)
                        ? 0
                        : (_scroll.hasClients ? _scroll.offset * .13 : 0),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                margin,
                mobile ? 190 : 210,
                margin,
                70,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _reveal(
                    _copy(
                      'preview.hero.first',
                      size: mobile
                          ? 49
                          : (viewport.width * .077).clamp(64, 126),
                      color: _forest,
                      weight: FontWeight.w600,
                      height: 1.06,
                    ),
                    delay: 120,
                  ),
                  _reveal(
                    _copy(
                      'preview.hero.second',
                      size: mobile
                          ? 49
                          : (viewport.width * .077).clamp(64, 126),
                      color: _forest,
                      weight: FontWeight.w600,
                      height: 1.06,
                    ),
                    delay: 260,
                  ),
                  SizedBox(height: mobile ? 72 : 86),
                  _reveal(
                    _ArrowButton(
                      label: 'preview.scroll',
                      down: true,
                      onTap: () => _jump(_intro),
                    ),
                    delay: 400,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _approachDetails() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < FooterTopic.approach.content.sections.length; i++)
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child: _reveal(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _copy(
                  'footer.page.approach.section.$i.title',
                  size: 24,
                  weight: FontWeight.w600,
                ),
                const SizedBox(height: 12),
                _copy('footer.page.approach.section.$i.body', color: _muted),
                const SizedBox(height: 16),
                for (
                  var j = 0;
                  j < FooterTopic.approach.content.sections[i].points.length;
                  j++
                )
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _copy(
                      'footer.page.approach.section.$i.point.$j',
                      size: 14,
                      color: _forest,
                    ),
                  ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _teamPortraits() => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth < 480;
      return Wrap(
        spacing: 18,
        runSpacing: 28,
        children: [
          for (var i = 0; i < 3; i++)
            SizedBox(
              width: narrow ? box.maxWidth : (box.maxWidth - 36) / 3,
              child: _reveal(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: AspectRatio(
                        aspectRatio: .8,
                        child: SiteParallaxImage(
                          controller: _scroll,
                          contentKey: 'image.about.team.$i',
                          asset: 'assets/images/pact-team-$i.png',
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _copy(
                      'about.story.team.$i.name',
                      size: 23,
                      weight: FontWeight.w600,
                    ),
                    const SizedBox(height: 6),
                    _copy('about.story.team.$i.role', size: 14, color: _muted),
                  ],
                ),
                delay: i * 100,
              ),
            ),
        ],
      );
    },
  );

  Color _projectBottomColor(int index) => Color.lerp(
    _sectionTints[index],
    index == _sectionTints.length - 1
        ? PactBrand.mint
        : _sectionTints[index + 1],
    .5,
  )!;

  Widget _storyCollage(Widget workshop) => LayoutBuilder(
    key: const Key('home-story-collage'),
    builder: (context, box) {
      const photos = [
        ('city', 'assets/images/hero-city.jpg'),
        ('river', 'assets/images/pact-river.jpg'),
        ('courtyard', 'assets/images/residential-courtyard.jpg'),
        ('facade', 'assets/images/affinity-reflection-facade.jpg'),
      ];
      final tileWidth = (box.maxWidth - 10) / 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          workshop,
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < photos.length; i++)
                SizedBox(
                  width: tileWidth,
                  child: _reveal(
                    AspectRatio(
                      aspectRatio: i < 2 ? 1.6 : 2,
                      child: SiteParallaxImage(
                        controller: _scroll,
                        contentKey: 'image.home.story.${photos[i].$1}',
                        asset: photos[i].$2,
                        maxTravel: 18,
                        scrollFactor: i.isEven ? .10 : .06,
                        child: const SizedBox.expand(),
                      ),
                    ),
                    delay: i * 55,
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );

  Widget _project(int i, bool mobile, double margin) {
    final artwork = _reveal(
      _HoverPhoto(scroll: _scroll, index: i, interactive: !widget.homeContent),
      fromX: i.isEven ? -48 : 48,
    );
    final photo = KeyedSubtree(
      key: ValueKey('about-section-$i-media'),
      child: switch (i) {
        2 => _teamPortraits(),
        1 when widget.homeContent => _storyCollage(artwork),
        _ => artwork,
      },
    );
    final words = Column(
      key: ValueKey('about-section-$i-copy'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _reveal(
          Container(height: 4, width: 72, color: _accents[i % _accents.length]),
        ),
        const SizedBox(height: 24),
        if (i == 3) ...[
          _reveal(
            _copy(
              'about.story.pledge.amount',
              size: 82,
              color: _forest,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        _reveal(
          _copy(
            aboutSectionHeadingIds[i],
            size: mobile ? 38 : 52,
            color: _forest,
            height: 1.08,
            weight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        if (widget.homeContent)
          _homeDetails(
            _homeStorySummaries[i],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _copy(aboutSectionBodyIds[i], size: 19, height: 1.5),
                if (i == 4) _approachDetails(),
              ],
            ),
          )
        else
          _reveal(
            _copy(aboutSectionBodyIds[i], size: 19, color: _muted, height: 1.5),
          ),
        const SizedBox(height: 24),
        if (i == 3) ...[
          _reveal(_copy('about.story.pledge.note', size: 15, color: _forest)),
          const SizedBox(height: 14),
          _copy('about.story.photo.credit', size: 11, color: _muted),
        ] else if (i == 4 && !widget.homeContent)
          _approachDetails()
        else if (i == 6)
          _ArrowButton(label: 'preview.project.action', onTap: _dashboards),
      ],
    );
    return Container(
      key: _projects[i],
      padding: EdgeInsets.symmetric(
        horizontal: margin,
        vertical: widget.homeContent ? (mobile ? 44 : 70) : (mobile ? 64 : 112),
      ),
      decoration: BoxDecoration(
        border: widget.homeContent
            ? const Border(top: BorderSide(color: Color(0x17102332)))
            : null,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(
              i == 0 ? PactBrand.mint : _sectionTints[i - 1],
              _sectionTints[i],
              .5,
            )!,
            _sectionTints[i],
            _projectBottomColor(i),
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          if (bounds.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [photo, const SizedBox(height: 32), words],
            );
          }
          final media = Expanded(
            flex: widget.homeContent ? 5 : 6,
            child: photo,
          );
          final copy = Expanded(flex: widget.homeContent ? 6 : 5, child: words);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: i.isEven
                ? [media, const SizedBox(width: 64), copy]
                : [copy, const SizedBox(width: 64), media],
          );
        },
      ),
    );
  }
}

/// Viewport-triggered entrances, with final content immediately available to
/// editors. Public preview motion is always enabled by the owner.
class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.scroll,
    required this.child,
    this.delay = 0,
    this.fromX = 0,
  });
  final ScrollController scroll;
  final Widget child;
  final int delay;
  final double fromX;
  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1250 + widget.delay),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _shown = false;
  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_check);
    SiteContentService.editing.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        SiteContentService.editing.value) {
      _shown = true;
      _motion.value = 1;
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top + box.size.height < 0 || top > MediaQuery.sizeOf(context).height) {
      if (_shown) {
        _shown = false;
        _motion.value = 0;
      }
      return;
    }
    if (_shown) return;
    if (top <
        View.of(context).physicalSize.height /
            View.of(context).devicePixelRatio *
            .92) {
      _shown = true;
      _motion.forward();
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_check);
    SiteContentService.editing.removeListener(_check);
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _motion,
    child: widget.child,
    builder: (context, child) {
      final value = Curves.easeOutQuart.transform(
        ((_motion.value - widget.delay / (1250 + widget.delay)) /
                (1250 / (1250 + widget.delay)))
            .clamp(0.0, 1.0),
      );
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(widget.fromX * (1 - value), (1 - value) * 46),
          child: Transform.scale(scale: .975 + value * .025, child: child),
        ),
      );
    },
  );
}

class _HoverPhoto extends StatefulWidget {
  const _HoverPhoto({
    required this.scroll,
    required this.index,
    this.interactive = true,
  });
  final bool interactive;
  final ScrollController scroll;
  final int index;
  @override
  State<_HoverPhoto> createState() => _HoverPhotoState();
}

class _HoverPhotoState extends State<_HoverPhoto> {
  bool _hover = false;
  String get _slot => switch (widget.index) {
    1 => 'image.about.workshop',
    3 => 'image.about.river',
    6 => 'image.about.watershed',
    _ => 'image.design-preview.project.${widget.index}',
  };
  String get _asset => switch (widget.index) {
    1 => 'assets/images/pact-workshop.jpg',
    3 => 'assets/images/pact-river.jpg',
    _ => designPreviewImages[widget.index],
  };

  void _expand() => showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close image',
    barrierColor: const Color(0xF5F8F7F4),
    transitionDuration: const Duration(milliseconds: 420),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: .94, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => SafeArea(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: InteractiveViewer(
                  child: SiteImage(
                    contentKey: _slot,
                    original: Image.asset(_asset, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 16,
              child: IconButton(
                key: const ValueKey('landing-close-image'),
                tooltip: 'Close image',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('landing-photo-${widget.index}'),
        onTap: widget.interactive && !SiteContentService.editing.value
            ? _expand
            : null,
        child: Semantics(
          label: widget.interactive ? 'View image' : 'Pactus story photograph',
          child: AspectRatio(
            aspectRatio: widget.interactive ? 1.25 : 1.35,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: _PreviewMotion(
                scale:
                    widget.interactive &&
                        _hover &&
                        !MediaQuery.disableAnimationsOf(context) &&
                        !SiteContentService.editing.value
                    ? 1.045
                    : 1,
                duration: const Duration(milliseconds: 750),
                child: SiteParallaxImage(
                  controller: widget.scroll,
                  contentKey: _slot,
                  asset: _asset,
                  maxTravel: 70,
                  scrollFactor: .16,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ArrowButton extends StatefulWidget {
  const _ArrowButton({
    required this.label,
    required this.onTap,
    this.down = false,
    this.iconOnly = false,
    this.dark = true,
  });
  final String label;
  final VoidCallback onTap;
  final bool down, iconOnly, dark;
  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> {
  bool _hover = false;
  final _states = WidgetStatesController();
  @override
  void initState() {
    super.initState();
    _states.addListener(_changed);
  }

  void _changed() => setState(() {});
  @override
  void dispose() {
    _states.removeListener(_changed);
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: TextButton(
      statesController: _states,
      onPressed: widget.onTap,
      style: TextButton.styleFrom(
        foregroundColor: _forest,
        backgroundColor: widget.down ? PactBrand.lilac : PactBrand.coral,
        overlayColor: PactBrand.lilac,
        shape: const StadiumBorder(),
        padding: EdgeInsets.symmetric(
          vertical: 14,
          horizontal: widget.iconOnly ? 14 : 22,
        ),
        minimumSize: const Size(48, 48),
        alignment: Alignment.centerLeft,
      ),
      child: _PreviewMotion(
        scale: _states.value.contains(WidgetState.pressed) ? .94 : 1,
        duration: const Duration(milliseconds: 120),
        child: Semantics(
          label: widget.iconOnly ? designPreviewCopy[widget.label] : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!widget.iconOnly) ...[
                Flexible(
                  child: SiteCopyText(
                    widget.label,
                    (homeSectionCopy[widget.label] ??
                        designPreviewCopy[widget.label])!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
              ],
              _PreviewMotion(
                offset: _hover && !MediaQuery.disableAnimationsOf(context)
                    ? (widget.down ? const Offset(0, 6) : const Offset(6, 0))
                    : Offset.zero,
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  widget.down ? Icons.south : Icons.north_east,
                  size: widget.iconOnly ? 30 : 20,
                  color: PactBrand.blue,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LandingRulePainter extends CustomPainter {
  const _LandingRulePainter({required this.offset});
  final double offset;
  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width < 600 ? 24.0 : size.width * .09;
    final right = size.width - left;
    final y = size.height - 48;
    canvas.drawLine(
      Offset(left, y),
      Offset(right, y),
      Paint()
        ..color = PactBrand.lilac
        ..strokeWidth = 1,
    );
    final length = (right - left) * .12;
    final start = left + offset.clamp(0.0, right - left - length);
    canvas.drawLine(
      Offset(start, y),
      Offset(start + length, y),
      Paint()
        ..color = PactBrand.blue
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_LandingRulePainter oldDelegate) =>
      oldDelegate.offset != offset;
}

/// Preserve full durations even when the platform advertises reduced motion;
/// inline editing can still hold the preview steady for selecting saved copy.
class _PreviewMotion extends StatefulWidget {
  const _PreviewMotion({
    required this.child,
    this.offset = Offset.zero,
    this.scale = 1,
    this.duration = const Duration(milliseconds: 300),
  });
  final Widget child;
  final Offset offset;
  final double scale;
  final Duration duration;
  @override
  State<_PreviewMotion> createState() => _PreviewMotionState();
}

class _PreviewMotionState extends State<_PreviewMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    animationBehavior: AnimationBehavior.preserve,
  )..value = 1;
  Offset _fromOffset = Offset.zero;
  double _fromScale = 1;
  double get _progress => Curves.easeOutCubic.transform(_controller.value);
  Offset get _offset => Offset.lerp(_fromOffset, widget.offset, _progress)!;
  double get _scale => _fromScale + (widget.scale - _fromScale) * _progress;

  @override
  void didUpdateWidget(_PreviewMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.offset != widget.offset || oldWidget.scale != widget.scale) {
      final value = _progress;
      _fromOffset = Offset.lerp(_fromOffset, oldWidget.offset, value)!;
      _fromScale += (oldWidget.scale - _fromScale) * value;
      _controller.duration = widget.duration;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Transform.translate(
      offset: _offset,
      child: Transform.scale(scale: _scale, child: child),
    ),
  );
}
