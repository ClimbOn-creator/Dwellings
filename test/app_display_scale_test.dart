import 'package:dwelling_iq/widgets/app_display_scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final viewport in const [
    Size(390, 844),
    Size(850, 800),
    Size(1280, 800),
  ]) {
    testWidgets(
      'site uses 80% sizing with aligned dialogs at ${viewport.width}',
      (tester) async {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Size? logicalSize;
        await tester.pumpWidget(
          MaterialApp(
            builder: (_, child) => AppDisplayScale(child: child!),
            home: Builder(
              builder: (context) {
                logicalSize = MediaQuery.sizeOf(context);
                return Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: 200,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            content: const Text('Aligned dialog'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                        child: const Text('Open'),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        expect(logicalSize, Size(viewport.width / .8, viewport.height / .8));
        final button = find.byType(ElevatedButton);
        final topLeft = tester.getTopLeft(button);
        final bottomRight = tester.getBottomRight(button);
        expect(bottomRight.dx - topLeft.dx, closeTo(160, 0.01));
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text('Aligned dialog'), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Aligned dialog'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'phone uses 80% sizing and preserves accessibility text scaling',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Size? logicalSize;
      double? textSize;
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              textScaler: TextScaler.linear(1.5),
            ),
            child: AppDisplayScale(child: child!),
          ),
          home: Builder(
            builder: (context) {
              logicalSize = MediaQuery.sizeOf(context);
              textSize = MediaQuery.textScalerOf(context).scale(16);
              return const Scaffold(body: Text('Phone'));
            },
          ),
        ),
      );
      expect(logicalSize, const Size(487.5, 1055));
      expect(textSize, 24);
      expect(tester.takeException(), isNull);
    },
  );
}
