import 'package:flutter/material.dart';
import 'design_preview_page.dart';

/// Compatibility destination for old links; the public showcase is retired.
class DashboardShowcasePage extends StatelessWidget {
  const DashboardShowcasePage({super.key, this.openDashboardMenu = false});
  final bool openDashboardMenu;

  @override
  Widget build(BuildContext context) =>
      DesignPreviewPage(openDashboardMenu: openDashboardMenu);
}
