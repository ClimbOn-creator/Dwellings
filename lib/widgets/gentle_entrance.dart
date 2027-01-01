import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../services/site_content_service.dart';

/// A small, one-time entrance. Scrolling never scrubs or replays the motion.
class GentleEntrance extends StatefulWidget {
  const GentleEntrance({
    super.key,
    required this.controller,
    required this.child,
    this.delay = Duration.zero,
    this.picture = false,
  });
  final ScrollController controller;
  final Widget child;
  final Duration delay;
  final bool picture;

  @override
  State<GentleEntrance> createState() => _GentleEntranceState();
}

class _GentleEntranceState extends State<GentleEntrance>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    animationBehavior: AnimationBehavior.preserve,
  );
  Timer? _delay;
  Animation<double>? _routeAnimation;
  bool _entered = false, _scheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_schedule);
    SiteContentService.editing.addListener(_schedule);
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (_routeAnimation != animation) {
      _routeAnimation?.removeStatusListener(_routeStatus);
      _routeAnimation = animation;
      animation?.addStatusListener(_routeStatus);
    }
    _schedule();
  }

  void _routeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _schedule();
  }

  @override
  void didUpdateWidget(covariant GentleEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_schedule);
      widget.controller.addListener(_schedule);
    }
    _schedule();
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      if (SiteContentService.editing.value) {
        _delay?.cancel();
        _entered = true;
        _animation.value = 1;
        return;
      }
      if (_entered || !TickerMode.of(context)) return;
      if (_routeAnimation != null &&
          _routeAnimation!.status != AnimationStatus.completed)
        return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      final viewport = RenderAbstractViewport.maybeOf(box);
      // Compare in the scroll viewport's own coordinates. Global positions are
      // scaled by AppDisplayScale; mixing them with MediaQuery triggers early.
      final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      final height =
          viewport?.paintBounds.height ?? MediaQuery.sizeOf(context).height;
      if (top < height * .85 && top + box.size.height > 70) {
        _entered = true;
        if (widget.delay == Duration.zero) {
          _animation.forward();
        } else {
          _delay = Timer(widget.delay, () {
            if (mounted) _animation.forward();
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _routeAnimation?.removeStatusListener(_routeStatus);
    widget.controller.removeListener(_schedule);
    SiteContentService.editing.removeListener(_schedule);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteContentService.editing,
    builder: (context, editing, _) => AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final reduced = MediaQuery.disableAnimationsOf(context);
        final progress = editing
            ? 1.0
            : Curves.easeInOutCubic.transform(_animation.value);
        return Opacity(
          opacity: progress,
          // Reduce Motion keeps a timed fade, with no spatial transformation.
          child: reduced || editing
              ? child
              : widget.picture
              ? ClipRect(
                  clipper: _PictureEntranceClipper(progress),
                  child: child,
                )
              : Transform.translate(
                  offset: Offset(0, 12 * (1 - progress)),
                  child: child,
                ),
        );
      },
    ),
  );
}

class _PictureEntranceClipper extends CustomClipper<Rect> {
  const _PictureEntranceClipper(this.progress);
  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * (.72 + .28 * progress));
  @override
  bool shouldReclip(_PictureEntranceClipper oldClipper) =>
      progress != oldClipper.progress;
}
