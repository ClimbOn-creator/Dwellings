import 'dart:async';
import '../services/site_content_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'site_copy_text.dart';
import '../theme/pact_brand.dart';

double organizerWidth(double screenWidth) => screenWidth < 700
    ? (screenWidth * (screenWidth < 360 ? .58 : .60)).clamp(186.0, 280.0)
    : screenWidth < 900
    ? 388
    : 420;

/// Shared PACTUS palette, with optional page-specific colour overrides.
class NavigationOrganizerPalette {
  const NavigationOrganizerPalette({
    this.active = PactBrand.lilac,
    this.activeText = PactBrand.navy,
    this.text = PactBrand.navy,
    this.hover = PactBrand.blueWash,
  });
  final Color active, activeText, text, hover;
}

/// A viewport-centred organizer, with a click-open dashboard panel.
class NavigationOrganizer extends StatefulWidget {
  const NavigationOrganizer({
    super.key,
    required this.activeTab,
    required this.onHome,
    required this.onAbout,
    this.onDashboard,
    this.onPreview,
    this.previewLabel = 'Design preview',
    this.previewContentKey = 'navigation.organizer.preview',
    this.palette = const NavigationOrganizerPalette(),
    this.initiallyOpen = false,
    this.compactTrailingSpace = 0,
    required this.dashboards,
    this.help = const [],
  });
  final NavigationOrganizerPalette palette;
  final String previewLabel, previewContentKey;
  final int activeTab;
  final bool initiallyOpen;
  final double compactTrailingSpace;
  final VoidCallback onHome, onAbout;
  final VoidCallback? onDashboard, onPreview;
  final List<Widget> dashboards;
  final List<Widget> help;
  @override
  State<NavigationOrganizer> createState() => NavigationOrganizerState();
}

class NavigationOrganizerState extends State<NavigationOrganizer>
    with SingleTickerProviderStateMixin {
  late final _menuMotion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 200),
  );
  late final _menuCurve = CurvedAnimation(
    parent: _menuMotion,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  int? _pressed;
  int _menuTab = 1;
  bool _openedByHover = false;
  Timer? _hoverClose;
  final _helpFocus = FocusNode();
  int get _selectedTab => _open ? _menuTab : widget.activeTab;
  late bool _open;
  @override
  void initState() {
    super.initState();
    _open = widget.initiallyOpen;
    if (_open) _menuMotion.value = 1;
    if (_open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) _panelFocus.requestFocus();
      });
    }
  }

  int? _hovered;
  final _dashboardFocus = FocusNode();
  final _panelFocus = FocusNode();
  void close() {
    if (_open && mounted) {
      setState(() {
        _open = false;
        _openedByHover = false;
      });
      if (MediaQuery.disableAnimationsOf(context) ||
          SiteContentService.editing.value) {
        _menuMotion.value = 0;
      } else {
        _menuMotion.reverse();
      }
    }
  }

  @override
  void dispose() {
    _hoverClose?.cancel();
    _helpFocus.dispose();
    _menuCurve.dispose();
    _menuMotion.dispose();
    _dashboardFocus.dispose();
    _panelFocus.dispose();
    super.dispose();
  }

  void _choose(int tab) {
    if (tab == 2 && widget.help.isNotEmpty) {
      toggleMenu(2);
      return;
    }
    if (tab == 2) {
      close();
      widget.onPreview?.call();
      return;
    }
    if (tab == 1 && widget.onDashboard != null) {
      widget.onDashboard!();
      return;
    }
    if (tab == 1) {
      toggleMenu();
    } else {
      close();
      (tab == 0 ? widget.onHome : widget.onAbout)();
    }
  }

  void toggleMenu([int tab = 1]) {
    _hoverClose?.cancel();
    if (_open && _menuTab == tab && _openedByHover) {
      _openedByHover = false;
      _panelFocus.requestFocus();
      return;
    }
    setState(() {
      _openedByHover = false;
      _open = !_open || _menuTab != tab;
      _menuTab = tab;
    });
    if (MediaQuery.disableAnimationsOf(context) ||
        SiteContentService.editing.value) {
      _menuMotion.value = _open ? 1 : 0;
    } else {
      _open ? _menuMotion.forward() : _menuMotion.reverse();
    }
    if (_open)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) _panelFocus.requestFocus();
      });
  }

  void _hoverOpen(int tab) {
    _hoverClose?.cancel();
    if (tab != 1 && !(tab == 2 && widget.help.isNotEmpty)) return;
    if (_open && _menuTab == tab) return;
    setState(() {
      _open = true;
      _openedByHover = true;
      _menuTab = tab;
    });
    _menuMotion.forward();
  }

  void _scheduleClose() {
    _hoverClose?.cancel();
    if (!_openedByHover) return;
    _hoverClose = Timer(const Duration(milliseconds: 220), close);
  }

  Widget _bar(double width) => Material(
    color: PactBrand.white,
    elevation: 2,
    shadowColor: const Color(0x200D85A1),
    borderRadius: BorderRadius.circular(40),
    child: SizedBox(
      key: const Key('affinity-navigation-bar'),
      width: width,
      height: 52,
      child: MouseRegion(
        onEnter: (_) => _hoverClose?.cancel(),
        onExit: (_) {
          setState(() => _hovered = null);
          _scheduleClose();
        },
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: LayoutBuilder(
            builder: (context, box) {
              final count = widget.onPreview == null && widget.help.isEmpty
                  ? 2
                  : 3;
              final widths = List<double>.filled(count, box.maxWidth / count);
              final starts = <double>[0];
              for (var i = 1; i < widths.length; i++) {
                starts.add(starts.last + widths[i - 1]);
              }
              return Stack(
                children: [
                  AnimatedPositioned(
                    key: const ValueKey('navigation-active-highlight'),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    top: 0,
                    bottom: 0,
                    left: starts[_selectedTab.clamp(0, widths.length - 1)],
                    width: widths[_selectedTab.clamp(0, widths.length - 1)],
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [widget.palette.active, PactBrand.blueWash],
                        ),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: PactBrand.blue.withValues(alpha: .25),
                        ),
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    key: const Key('navigation-hover-highlight'),
                    duration: const Duration(milliseconds: 230),
                    curve: Curves.easeOutCubic,
                    top: 0,
                    bottom: 0,
                    left:
                        starts[_hovered ??
                            _selectedTab.clamp(0, widths.length - 1)],
                    width:
                        widths[_hovered ??
                            _selectedTab.clamp(0, widths.length - 1)],
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 120),
                      opacity: _hovered == null ? 0 : 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: widget.palette.hover,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(32),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < widths.length; i++)
                        SizedBox(
                          width: widths[i],
                          child: MouseRegion(
                            onEnter: (_) {
                              setState(() => _hovered = i);
                              _hoverOpen(i);
                            },
                            child: Semantics(
                              button: true,
                              selected: _selectedTab == i,
                              expanded:
                                  i == 1 || (i == 2 && widget.help.isNotEmpty)
                                  ? _open && _menuTab == i
                                  : null,
                              child: InkWell(
                                key: ValueKey('organizer-tab-$i'),
                                focusNode: i == 1
                                    ? _dashboardFocus
                                    : i == 2
                                    ? _helpFocus
                                    : null,
                                onFocusChange: (focused) {
                                  if (focused) setState(() => _hovered = i);
                                },
                                onTap: () => _choose(i),
                                onHighlightChanged: (pressed) => setState(
                                  () => _pressed = pressed ? i : null,
                                ),
                                splashColor: PactBrand.lilac.withValues(
                                  alpha: .5,
                                ),
                                borderRadius: BorderRadius.circular(32),
                                child: AnimatedScale(
                                  key: ValueKey('navigation-tab-press-$i'),
                                  scale:
                                      _pressed == i &&
                                          !MediaQuery.disableAnimationsOf(
                                            context,
                                          ) &&
                                          !SiteContentService.editing.value
                                      ? .94
                                      : 1,
                                  duration: const Duration(milliseconds: 110),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      borderRadius: BorderRadius.circular(32),
                                    ),
                                    alignment: Alignment.center,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: SiteCopyText(
                                              [
                                                'navigation.home',
                                                'navigation.organizer.dashboard',
                                                widget.help.isNotEmpty
                                                    ? 'navigation.organizer.help'
                                                    : widget.previewContentKey,
                                              ][i],
                                              [
                                                'Home',
                                                'Dashboard',
                                                widget.help.isNotEmpty
                                                    ? 'Connect'
                                                    : widget.previewLabel,
                                              ][i],
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: width < 320 ? 12 : 16,
                                                fontWeight: FontWeight.w600,
                                                color: _selectedTab == i
                                                    ? widget.palette.activeText
                                                    : widget.palette.text,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if ((i == 1 &&
                                                widget.onDashboard != null) ||
                                            (i == 2 && widget.help.isNotEmpty))
                                          SizedBox(
                                            width: width < 280 ? 16 : 22,
                                            height: 36,
                                            child: IconButton(
                                              key: Key(
                                                i == 1
                                                    ? 'dashboard-menu-toggle'
                                                    : 'help-menu-toggle',
                                              ),
                                              tooltip: SiteContentService.text(
                                                i == 1
                                                    ? 'navigation.organizer.choose'
                                                    : 'navigation.organizer.help',
                                                i == 1
                                                    ? 'Choose a dashboard'
                                                    : 'Connect',
                                              ),
                                              padding: EdgeInsets.zero,
                                              iconSize: width < 280 ? 13 : 17,
                                              onPressed: () => _choose(i),
                                              icon: AnimatedRotation(
                                                turns: _open && _menuTab == i
                                                    ? .5
                                                    : 0,
                                                duration: const Duration(
                                                  milliseconds: 250,
                                                ),
                                                child: Icon(
                                                  Icons.keyboard_arrow_down,
                                                  color: widget.activeTab == 1
                                                      ? widget
                                                            .palette
                                                            .activeText
                                                      : widget.palette.text,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
  Widget _entrance(Widget child) => IgnorePointer(
    ignoring: !_open,
    child: Opacity(
      opacity: _menuCurve.value,
      child: Transform.translate(
        offset: Offset(0, -12 * (1 - _menuCurve.value)),
        child: Transform.scale(
          scale: .97 + .03 * _menuCurve.value,
          alignment: Alignment.topCenter,
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _menuMotion,
    builder: (context, _) => _buildOrganizer(context),
  );

  Widget _buildOrganizer(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final reserveActions =
        screen.width < 700 && widget.compactTrailingSpace > 0;
    return SizedBox.expand(
      child: Stack(
        children: [
          if (_open || _menuMotion.value > 0) ...[
            Positioned.fill(
              child: GestureDetector(
                key: const Key('organizer-dismiss'),
                behavior: HitTestBehavior.opaque,
                onTap: close,
                child: ColoredBox(
                  color: PactBrand.navy.withValues(
                    alpha: .06 * _menuCurve.value,
                  ),
                ),
              ),
            ),
            Positioned(
              top: safeTop + 76,
              left: 16,
              right: 16,
              child: Align(
                alignment: Alignment.topCenter,
                child: MouseRegion(
                  onEnter: (_) => _hoverClose?.cancel(),
                  onExit: (_) => _scheduleClose(),
                  child: _entrance(
                    Focus(
                      focusNode: _panelFocus,
                      onKeyEvent: (_, event) {
                        if (event is KeyDownEvent &&
                            event.logicalKey == LogicalKeyboardKey.escape) {
                          close();
                          (_menuTab == 2 ? _helpFocus : _dashboardFocus)
                              .requestFocus();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                      child: Material(
                        key: Key(
                          _menuTab == 2
                              ? 'help-navigation-panel'
                              : 'dashboard-navigation-panel',
                        ),
                        color: PactBrand.white,
                        elevation: 8,
                        shadowColor: const Color(0x1A0D85A1),
                        borderRadius: BorderRadius.circular(20),
                        clipBehavior: Clip.antiAlias,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 880,
                            maxHeight: screen.height - safeTop - 100,
                          ),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(16),
                            child: LayoutBuilder(
                              builder: (context, box) {
                                final items = _menuTab == 2
                                    ? widget.help
                                    : widget.dashboards;
                                const gap = 12.0;
                                final columns = items.length <= 3
                                    ? items.length
                                    : box.maxWidth >= 600
                                    ? 4
                                    : 2;
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (
                                      var start = 0;
                                      start < items.length;
                                      start += columns
                                    ) ...[
                                      if (start > 0)
                                        const SizedBox(height: gap),
                                      IntrinsicHeight(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            for (
                                              var col = 0;
                                              col < columns;
                                              col++
                                            ) ...[
                                              if (col > 0)
                                                const SizedBox(width: gap),
                                              Expanded(
                                                child:
                                                    start + col < items.length
                                                    ? items[start + col]
                                                    : const SizedBox.shrink(),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          Positioned(
            key: const ValueKey('organizer-bar-position'),
            top: safeTop + 14,
            left: reserveActions ? 76 : 0,
            right: reserveActions ? widget.compactTrailingSpace : 0,
            child: LayoutBuilder(
              builder: (context, box) => Center(
                child: _bar(
                  organizerWidth(screen.width).clamp(0.0, box.maxWidth),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
