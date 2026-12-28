import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dwelling_iq/theme/pact_brand.dart';
import 'package:dwelling_iq/widgets/brand_logo.dart';

void main() {
  setUpAll(() async {
    await (FontLoader('RevioInterTight')..addFont(
          File(
            'assets/fonts/InterTight.ttf',
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });
  test('logo ink stays readable on light, dark and brand surfaces', () {
    expect(pactLogoInkOn(Colors.black), Colors.white);
    expect(pactLogoInkOn(Colors.white), PactBrand.navy);
    expect(pactLogoInkOn(PactBrand.lilac), PactBrand.navy);
    expect(pactLogoInkOn(PactBrand.mint), PactBrand.navy);
  });

  testWidgets(
    'transparent logo repaints with contrasting ink as its surface changes',
    (tester) async {
      final surface = ValueNotifier<Color>(Colors.white);
      addTearDown(surface.dispose);
      const capture = ValueKey('logo-capture');
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: capture,
              child: SizedBox(
                width: 320,
                height: 150,
                child: ValueListenableBuilder<Color>(
                  valueListenable: surface,
                  child: const Center(child: AffinityLogo(size: 100)),
                  builder: (_, colour, logo) =>
                      ColoredBox(color: colour, child: logo),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      for (final (name, colour, ink) in [
        ('white', Colors.white, PactBrand.navy),
        ('black', Colors.black, Colors.white),
        ('lilac', PactBrand.lilac, PactBrand.navy),
      ]) {
        surface.value = colour;
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(capture),
        );
        final pixels = await tester.runAsync(() async {
          final shot = await boundary.toImage(pixelRatio: 1);
          final bytes = await shot.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final directory = Platform.environment['LOGO_PREVIEW_DIR'];
          if (directory != null) {
            await Directory(directory).create(recursive: true);
            final png = await shot.toByteData(format: ui.ImageByteFormat.png);
            await File(
              '$directory/$name.png',
            ).writeAsBytes(png!.buffer.asUint8List());
          }
          shot.dispose();
          return Uint8List.fromList(bytes!.buffer.asUint8List());
        });
        final data = pixels!;
        int channel(Color colour, int shift) =>
            (colour.toARGB32() >> shift) & 255;
        expect(data.take(3), [
          channel(colour, 16),
          channel(colour, 8),
          channel(colour, 0),
        ], reason: 'The logo must not paint a background rectangle.');
        var inkPixels = 0;
        for (var i = 0; i < data.length; i += 4) {
          if ((data[i] - channel(ink, 16)).abs() <= 3 &&
              (data[i + 1] - channel(ink, 8)).abs() <= 3 &&
              (data[i + 2] - channel(ink, 0)).abs() <= 3)
            inkPixels++;
        }
        expect(
          inkPixels,
          greaterThan(500),
          reason: 'The complete mark must repaint in readable ink on $name.',
        );
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
