import 'dart:math' as math;
import '../services/nova_training_controller.dart';
import 'calculator_help_sidebar.dart';
import 'package:flutter/material.dart';

import '../screens/acquisition_support_page.dart';
import 'brand_logo.dart';
import '../services/app_tunnel.dart';

class HomeBrandButton extends StatelessWidget {
  const HomeBrandButton({
    super.key,
    this.size = 44,
    this.showWordmark = true,
    this.dark,
  });

  final double size;
  final bool showWordmark;
  final bool? dark;

  static void open(BuildContext context) {
    NovaTrainingController.instance.currentPage = 'landing';
    NovaTrainingController.instance.pause();
    CalculatorHelpController.instance.close();
    AppTunnelController.select(AppTunnel.landing);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AcquisitionSupportPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Pactus home',
      child: InkWell(
        onTap: () => open(context),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AffinityLogo(
            size: MediaQuery.sizeOf(context).width < 700
                ? math.min(size, 22)
                : size,
            showWordmark: showWordmark,
            dark: dark,
          ),
        ),
      ),
    );
  }
}
