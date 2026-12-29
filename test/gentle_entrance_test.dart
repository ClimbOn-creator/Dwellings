import 'package:dwelling_iq/services/site_content_service.dart';
import 'package:dwelling_iq/widgets/gentle_entrance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => SiteContentService.editing.value = false);

  testWidgets('text entrance is small, finite and never replays on scrolling', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                const SizedBox(height: 750),
                GentleEntrance(
                  key: const ValueKey('entrance'),
                  controller: scroll,
                  child: const SizedBox(
                    width: 200,
                    height: 120,
                    child: Text('A calmer entrance'),
                  ),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      ),
    );
    final entrance = find.byKey(const ValueKey('entrance'));
    final opacity = find.descendant(
      of: entrance,
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(opacity).opacity, 0);
    scroll.jumpTo(500);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.widget<Opacity>(opacity).opacity, inExclusiveRange(0, 1));
    final transform = tester.widget<Transform>(
      find.descendant(of: entrance, matching: find.byType(Transform)),
    );
    expect(transform.transform.storage[13], inInclusiveRange(0, 8));
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(opacity).opacity, 1);
    scroll.jumpTo(0);
    await tester.pump();
    scroll.jumpTo(500);
    await tester.pump();
    expect(tester.widget<Opacity>(opacity).opacity, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets(
    'pictures stay fixed; reduced motion and editing show content immediately',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Future<void> mount(bool reduced) => tester.pumpWidget(
        MaterialApp(
          key: ValueKey(reduced),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Scaffold(
              body: SingleChildScrollView(
                controller: scroll,
                child: GentleEntrance(
                  key: const ValueKey('picture'),
                  controller: scroll,
                  picture: true,
                  child: const SizedBox(width: 200, height: 120),
                ),
              ),
            ),
          ),
        ),
      );
      await mount(true);
      final picture = find.byKey(const ValueKey('picture'));
      expect(
        tester
            .widget<Opacity>(
              find.descendant(of: picture, matching: find.byType(Opacity)),
            )
            .opacity,
        1,
      );
      expect(
        find.descendant(of: picture, matching: find.byType(Transform)),
        findsNothing,
      );
      await mount(false);
      SiteContentService.editing.value = true;
      await tester.pump();
      expect(
        tester
            .widget<Opacity>(
              find.descendant(of: picture, matching: find.byType(Opacity)),
            )
            .opacity,
        1,
      );
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );
}
