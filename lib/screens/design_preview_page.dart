import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
import '../widgets/site_inline_editor.dart';
import '../widgets/public_site_footer.dart';
import '../models/home_section_copy.dart';
import '../services/app_tunnel.dart';
import 'learning_dashboard_page.dart';
import 'public_help_page.dart';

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
      // The owner requires always-on motion for this preview. Keep the
      // override local; inline editing still holds content steady for selection.
      data: MediaQuery.of(context).copyWith(disableAnimations: editing),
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
    bool singleParagraph = false,
    TextAlign? textAlign,
  }) => SiteCopyText(
    id,
    _fallback(id),
    singleParagraph: singleParagraph,
    textAlign: textAlign,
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

  double _homeTitleSize(bool mobile) => mobile ? 36 : 46;
  double _homeBodySize(bool mobile) => mobile ? 18 : 20;

  LinearGradient get _homeFooterGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      _projectBottomColor(5),
      PactBrand.mint,
      PactBrand.coral,
      PactBrand.lilac,
      PactBrand.blueWash,
    ],
  );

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
                    _hero(margin, mobile),
                    if (widget.homeContent)
                      DecoratedBox(
                        key: const Key('home-content-gradient'),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              PactBrand.blueWash,
                              PactBrand.mint,
                              const Color(0xFFE9E3F4),
                              _homeFooterGradient.colors.first,
                            ],
                            stops: const [0, .33, .72, 1],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _introduction(margin, mobile),
                            _freeOfferings(margin, mobile),
                            _homeStory(margin, mobile),
                            Padding(
                              key: const Key('home-water-pledge'),
                              padding: EdgeInsets.fromLTRB(
                                margin,
                                mobile ? 40 : 58,
                                margin,
                                mobile ? 82 : 110,
                              ),
                              child: _copy(
                                'home.pledge.summary',
                                size: mobile ? 29 : 42,
                                weight: FontWeight.w700,
                                textAlign: TextAlign.center,
                                height: 1.12,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      _introduction(margin, mobile),
                      Column(
                        key: _gallery,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < designPreviewImages.length; i++)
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
                              _projectBottomColor(
                                designPreviewImages.length - 1,
                              ),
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
                    ],
                    PublicSiteFooter(
                      scrollController: _scroll,
                      horizontalPadding: margin,
                      background: widget.homeContent
                          ? _homeFooterGradient
                          : null,
                    ),
                  ],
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

  Widget _introduction(double margin, bool mobile) => Container(
    key: _intro,
    decoration: widget.homeContent
        ? null
        : BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                PactBrand.blueWash,
                PactBrand.mint,
                Color.lerp(PactBrand.mint, _sectionTints.first, .5)!,
              ],
            ),
          ),
    padding: EdgeInsets.symmetric(
      horizontal: margin,
      vertical: widget.homeContent ? (mobile ? 72 : 108) : (mobile ? 88 : 140),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _reveal(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: _copy(
              'footer.page.approach.headline',
              size: widget.homeContent
                  ? _homeTitleSize(mobile)
                  : (mobile ? 36 : 54),
              weight: FontWeight.w600,
              height: 1.08,
            ),
          ),
        ),
        const SizedBox(height: 30),
        _reveal(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: _copy(
              'footer.page.approach.intro',
              size: widget.homeContent
                  ? _homeBodySize(mobile)
                  : (mobile ? 18 : 22),
              color: _muted,
              height: widget.homeContent ? 1.5 : 1.35,
            ),
          ),
          delay: 100,
        ),
        const SizedBox(height: 56),
        _ArrowButton(
          label: 'preview.scroll',
          down: true,
          onTap: () => _jump(_gallery),
          iconOnly: true,
          dark: false,
        ),
      ],
    ),
  );

  void _openHomeLesson(LearningView view) {
    AppTunnelController.select(AppTunnel.learning);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'learning-dashboard'),
        builder: (_) => LearningDashboardPage(initialView: view),
      ),
    );
  }

  Widget _freeOfferings(double margin, bool mobile) {
    void open(AppNavigationDestination destination) =>
        AppNavigationMenuState.openDestination(context, destination);
    final offerings = <(String, VoidCallback)>[
      ('dashboard', () => open(AppNavigationDestination.learningDashboard)),
      ('discover', () => open(AppNavigationDestination.learningMap)),
      ('prepare', () => _openHomeLesson(LearningView.prepare)),
      ('search', () => _openHomeLesson(LearningView.search)),
      ('quiz', () => open(AppNavigationDestination.dealComparison)),
      ('resources', () => open(AppNavigationDestination.resources)),
      (
        'webinars',
        () => PublicHelpPage.open(context, PublicHelpTopic.webinars),
      ),
    ];
    final bubbleStyle = OutlinedButton.styleFrom(
      shape: const StadiumBorder(),
      foregroundColor: PactBrand.navy,
      backgroundColor: PactBrand.white,
      side: const BorderSide(color: Color(0xFFCBD2D8)),
      overlayColor: PactBrand.lilac,
      padding: EdgeInsets.symmetric(
        vertical: mobile ? 16 : 19,
        horizontal: mobile ? 25 : 32,
      ),
      minimumSize: Size(48, mobile ? 58 : 66),
    );
    final bubbleTextSize = mobile ? 19.0 : 21.0;
    return Container(
      key: _gallery,
      padding: EdgeInsets.fromLTRB(
        margin,
        mobile ? 46 : 62,
        margin,
        mobile ? 64 : 88,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: _reveal(
            Column(
              key: const Key('home-free-offerings'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: _copy(
                    'home.free.heading',
                    size: _homeTitleSize(mobile),
                    weight: FontWeight.w600,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 25),
                ValueListenableBuilder<int>(
                  valueListenable: SiteContentService.revision,
                  builder: (context, _, _) {
                    var extra = <({String label, Uri? url})>[];
                    try {
                      extra = parseHomeExtraOfferings(
                        SiteContentService.text(homeExtraOfferingsKey, ''),
                      );
                    } on FormatException {
                      // Keep the core offerings available when saved extras are invalid.
                    }
                    return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: mobile ? 12 : 16,
                      runSpacing: mobile ? 12 : 16,
                      children: [
                        for (final (id, onTap) in offerings)
                          OutlinedButton(
                            key: ValueKey('home-offering-$id'),
                            onPressed: onTap,
                            style: bubbleStyle,
                            child: _copy(
                              'home.free.$id',
                              size: bubbleTextSize,
                              weight: FontWeight.w600,
                            ),
                          ),
                        for (final offering in extra)
                          if (offering.url case final Uri url)
                            OutlinedButton(
                              onPressed: () async {
                                if (!await launchUrl(url) && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not open this link.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: bubbleStyle,
                              child: _extraLabel(
                                offering.label,
                                bubbleTextSize,
                              ),
                            )
                          else
                            Chip(
                              label: _extraLabel(
                                offering.label,
                                bubbleTextSize,
                              ),
                              shape: const StadiumBorder(),
                              backgroundColor: PactBrand.white,
                              side: const BorderSide(color: Color(0xFFCBD2D8)),
                              padding: EdgeInsets.symmetric(
                                vertical: mobile ? 14 : 17,
                                horizontal: mobile ? 20 : 27,
                              ),
                            ),
                      ],
                    );
                  },
                ),
                if (SiteContentService.editing.value &&
                    !SiteEditorReadOnly.of(context)) ...[
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => editSiteText(
                      context,
                      homeExtraOfferingsKey,
                      title: 'Edit extra bubbles',
                      instructions:
                          'Add one bubble per line. For a link, use Label | https://example.com.',
                      validate: (text) {
                        try {
                          parseHomeExtraOfferings(text);
                          return null;
                        } on FormatException catch (error) {
                          return error.message;
                        }
                      },
                    ),
                    child: const Text('Edit extra bubbles'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _extraLabel(String label, double size) => Text(
    label,
    style: TextStyle(
      color: PactBrand.navy,
      fontSize: size + 2,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _homeStory(double margin, bool mobile) {
    final story = _reveal(
      Column(
        key: const Key('home-story-copy'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: _copy(
              'preview.project.1.title',
              size: _homeTitleSize(mobile),
              weight: FontWeight.w600,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 16),
          _copy(
            'preview.project.1.body',
            size: _homeBodySize(mobile),
            height: 1.5,
            singleParagraph: true,
          ),
        ],
      ),
      delay: 140,
    );
    final collage = _reveal(
      const _HomeStoryCollage(key: Key('home-story-collage')),
    );
    return Container(
      padding: EdgeInsets.fromLTRB(
        margin,
        mobile ? 18 : 24,
        margin,
        mobile ? 30 : 46,
      ),
      child: LayoutBuilder(
        builder: (context, bounds) => bounds.maxWidth < 680
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [collage, const SizedBox(height: 24), story],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: collage),
                  const SizedBox(width: 52),
                  Expanded(flex: 7, child: story),
                ],
              ),
      ),
    );
  }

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

  Widget _project(int i, bool mobile, double margin) {
    final photo = KeyedSubtree(
      key: ValueKey('about-section-$i-media'),
      child: i == 2
          ? _teamPortraits()
          : _reveal(
              _HoverPhoto(
                scroll: _scroll,
                index: i,
                interactive: !widget.homeContent,
              ),
              fromX: i.isEven ? -48 : 48,
            ),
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
        _reveal(
          _copy(aboutSectionBodyIds[i], size: 19, color: _muted, height: 1.5),
        ),
        const SizedBox(height: 24),
        if (i == 3) ...[
          _reveal(_copy('about.story.pledge.note', size: 15, color: _forest)),
          const SizedBox(height: 14),
          _copy('about.story.photo.credit', size: 11, color: _muted),
        ] else if (i == 4)
          _approachDetails()
        else if (i == 6)
          _ArrowButton(label: 'preview.project.action', onTap: _dashboards),
      ],
    );
    return Container(
      key: _projects[i],
      padding: EdgeInsets.symmetric(
        horizontal: margin,
        vertical: mobile ? 64 : 112,
      ),
      decoration: BoxDecoration(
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

class _HomeStoryCollage extends StatelessWidget {
  const _HomeStoryCollage({super.key});

  static const _photos = [
    ('image.about.workshop', 'assets/images/pact-workshop.jpg'),
    ('image.design-preview.project.0', 'assets/images/hero-city.jpg'),
    ('image.about.river', 'assets/images/pact-river.jpg'),
    ('image.home.story.courtyard', 'assets/images/residential-courtyard.jpg'),
    ('image.design-preview.project.4', 'assets/images/commercial-atrium.jpg'),
    ('image.home.story.facade', 'assets/images/affinity-reflection-facade.jpg'),
    ('image.design-preview.project.5', 'assets/images/affinity-city-hero.jpg'),
  ];

  // Offsets, dimensions and rotations are relative to the collage width.
  static const _placements = [
    (Rect.fromLTWH(.052, .060, .56, .39), -.075),
    (Rect.fromLTWH(.654, .023, .29, .25), .082),
    (Rect.fromLTWH(.666, .322, .28, .27), -.063),
    (Rect.fromLTWH(.040, .505, .40, .28), .073),
    (Rect.fromLTWH(.515, .646, .426, .267), -.070),
    (Rect.fromLTWH(.106, .840, .35, .329), -.061),
    (Rect.fromLTWH(.501, .977, .43, .26), .078),
  ];

  Widget _photo(int index, double frame) => Container(
    key: ValueKey('home-story-photo-$index'),
    padding: EdgeInsets.all(frame),
    decoration: BoxDecoration(
      color: PactBrand.white,
      borderRadius: BorderRadius.circular(4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x30102332),
          blurRadius: 11,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: SiteImage(
      contentKey: _photos[index].$1,
      original: Image.asset(
        _photos[index].$2,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final width = bounds.maxWidth;
      final frame = width < 370 ? 4.0 : 6.0;
      return SizedBox(
        height: width * 1.29,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (index, (rect, angle)) in _placements.indexed)
              Positioned(
                left: width * rect.left,
                top: width * rect.top,
                width: width * rect.width,
                height: width * rect.height,
                child: Transform.rotate(
                  angle: angle,
                  child: _photo(index, frame),
                ),
              ),
          ],
        ),
      );
    },
  );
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
                    designPreviewCopy[widget.label]!,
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
