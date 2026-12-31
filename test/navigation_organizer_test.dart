import 'package:dwelling_iq/theme/pact_brand.dart';
import 'package:dwelling_iq/screens/design_preview_page.dart';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dwelling_iq/widgets/app_navigation_menu.dart';
import 'package:dwelling_iq/screens/acquisition_support_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final width in [390.0, 1440.0, 2560.0]) {
    testWidgets(
      'organizer stays centred over the company story landing page at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: AcquisitionSupportPage()),
        );
        await tester.pumpAndSettle();
        final bar = tester.getRect(
          find.byKey(const Key('affinity-navigation-bar')),
        );
        expect(bar.center.dx, closeTo(width / 2, .5));
        final tabs = [
          for (var i = 0; i < 3; i++)
            tester.getRect(find.byKey(ValueKey('organizer-tab-$i'))),
        ];
        for (final tab in tabs)
          expect(tab.width, closeTo(tabs.first.width, .01));
        expect(
          tabs.first.left - bar.left,
          closeTo(bar.right - tabs.last.right, .01),
        );

        expect(bar.width, lessThanOrEqualTo(420));
        expect(find.byType(SliverAppBar), findsNothing);
        final organizer = find.byKey(const Key('affinity-navigation-bar'));
        expect(
          find.descendant(of: organizer, matching: find.text('Home')),
          findsOneWidget,
        );
        expect(find.text('Dashboard'), findsOneWidget);
        expect(
          tester.getSize(find.text('Dashboard')).height,
          lessThan(width < 700 ? 20 : 26),
        );
        expect(
          find.descendant(of: organizer, matching: find.text('About us')),
          findsNothing,
        );
        expect(find.byType(AppNavigationPill), findsNothing);
        await tester.tap(find.byKey(const Key('dashboard-menu-toggle')));
        await tester.pumpAndSettle();
        expect(find.byType(AppNavigationPill), findsNWidgets(4));
        final panel = find.byKey(const Key('dashboard-navigation-panel'));
        final titles = [
          for (final label in [
            'Learning dashboard',
            'Buyer dashboard',
            'Seller dashboard',
            'Member dashboard',
          ])
            find.descendant(of: panel, matching: find.text(label)),
        ];
        final learning = tester.widget<Text>(titles.first);
        expect(learning.style!.fontWeight, FontWeight.w800);
        expect(learning.style!.color, PactBrand.navy);
        final positions = titles.map(tester.getTopLeft).toList();
        expect(positions[0].dx, lessThan(positions[1].dx));
        expect(positions[2].dx, lessThan(positions[3].dx));
        if (width < 700) {
          expect(positions[1].dy, lessThan(positions[2].dy));
        } else {
          expect(positions[1].dx, lessThan(positions[2].dx));
        }
        for (final title in titles.skip(1)) {
          expect(tester.widget<Text>(title).style!.color, PactBrand.slate);
          final button = tester.widget<InkWell>(
            find.ancestor(of: title, matching: find.byType(InkWell)).first,
          );
          expect(button.onTap, isNull);
        }
        expect(
          find.descendant(of: panel, matching: find.text('Coming soon!')),
          findsNWidgets(3),
        );
        final menuIcons = tester.widgetList<Icon>(
          find.descendant(
            of: find.byKey(const Key('dashboard-navigation-panel')),
            matching: find.byType(Icon),
          ),
        );
        expect(
          menuIcons.every(
            (icon) =>
                icon.icon == Icons.arrow_forward_rounded && icon.size == 14,
          ),
          isTrue,
        );
        await tester.tapAt(const Offset(5, 500));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('dashboard-navigation-panel')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'brand hover highlight slides between tabs and Escape closes the menu',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppNavigationMenu(guidePage: 'landing', dark: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final highlight = find.byKey(const Key('navigation-hover-highlight'));
      final start = tester.getTopLeft(highlight).dx;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey('organizer-tab-1'))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final middle = tester.getTopLeft(highlight).dx;
      await tester.pumpAndSettle();
      final finish = tester.getTopLeft(highlight).dx;
      expect(middle, greaterThan(start));
      expect(middle, lessThan(finish));
      await tester.tap(find.byKey(const Key('dashboard-menu-toggle')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('dashboard-navigation-panel')),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard-navigation-panel')), findsNothing);
      await mouse.removePointer();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home opens the merged company introduction', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppNavigationMenu(guidePage: 'landing', dark: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(DesignPreviewPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
