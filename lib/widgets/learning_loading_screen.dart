import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/pact_brand.dart';

class LearningLoadingScreen extends StatefulWidget {
  const LearningLoadingScreen({super.key});

  @override
  State<LearningLoadingScreen> createState() => _LearningLoadingScreenState();
}

class LearningStartupError extends StatelessWidget {
  const LearningStartupError({
    super.key,
    required this.message,
    required this.retry,
  });

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PactBrand.white,
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: retry, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LearningLoadingScreenState extends State<LearningLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final _rotation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _rotation.stop();
    } else if (!_rotation.isAnimating) {
      _rotation.repeat();
    }
  }

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PactBrand.white,
    body: SafeArea(
      child: Center(
        child: Semantics(
          label: 'Loading Learning dashboard',
          liveRegion: true,
          child: RotationTransition(
            key: const Key('learning-loading-ring'),
            turns: _rotation,
            child: const CustomPaint(size: Size.square(64), painter: _Ring()),
          ),
        ),
      ),
    ),
  );
}

class _Ring extends CustomPainter {
  const _Ring();

  @override
  void paint(Canvas canvas, Size size) {
    const thickness = 13.0;
    final bounds = Offset.zero & size;
    canvas.drawCircle(
      bounds.center,
      (size.shortestSide - thickness) / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [
            PactBrand.blue,
            PactBrand.mint,
            PactBrand.blueWash,
            PactBrand.lilac,
            PactBrand.coral,
            PactBrand.blue,
          ],
          stops: [0, .16, .36, .59, .81, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_Ring oldDelegate) => false;
}
