import 'dart:ui' show Color;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/buyer_learning_report.dart';
import '../theme/pact_brand.dart';

/// Generates the report on this device. The bytes never go to a server.
Future<Uint8List> buildBuyerLearningReportPdf(BuyerReportData report) async {
  final inter = pw.Font.ttf(await rootBundle.load('assets/fonts/Inter.ttf'));
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Inter-ReportBold.ttf'),
  );
  final document = pw.Document(title: report.section.title, creator: 'PACTUS');
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.fromLTRB(34, 29, 34, 27),
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      theme: pw.ThemeData.withFont(base: inter, bold: bold),
      header: (_) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: _text('PACTUS  /  LEARNING DASHBOARD', size: 8, bold: true),
      ),
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _text('Private learning report', size: 8, color: PactBrand.slate),
            _text(
              '${context.pageNumber} / ${context.pagesCount}',
              size: 8,
              color: PactBrand.slate,
            ),
          ],
        ),
      ),
      build: (_) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            borderRadius: pw.BorderRadius.circular(12),
            gradient: pw.LinearGradient(
              begin: pw.Alignment.topLeft,
              end: pw.Alignment.bottomRight,
              colors: PactBrand.learningGradient.colors.map(_color).toList(),
              stops: PactBrand.learningGradient.stops,
            ),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _text(report.section.title, size: 18, bold: true),
              pw.SizedBox(height: 5),
              _text(report.introduction),
            ],
          ),
        ),
        if (report.hasResponses) ...[
          pw.SizedBox(height: 9),
          _coverage(report.groups),
          if (report.priceBands.isNotEmpty) ...[
            pw.SizedBox(height: 9),
            _priceBands(report.priceBands),
          ],
          for (final group in report.groups)
            if (group.responses.isNotEmpty) ...[
              pw.SizedBox(height: 9),
              _group(group),
            ],
        ],
      ],
    ),
  );
  return document.save();
}

PdfColor _color(Color color) => PdfColor(color.r, color.g, color.b, color.a);
const _borderColor = PdfColor.fromInt(0xFFD9E5E6);

pw.Text _text(
  String value, {
  double size = 10,
  bool bold = false,
  Color color = PactBrand.navy,
  pw.TextAlign? align,
}) => pw.Text(
  value,
  textAlign: align,
  style: pw.TextStyle(
    fontSize: size,
    lineSpacing: 2,
    fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    color: _color(color),
  ),
);

pw.Widget _panel(List<pw.Widget> children) => pw.Container(
  padding: const pw.EdgeInsets.all(12),
  decoration: pw.BoxDecoration(
    color: PdfColors.white,
    border: pw.Border.all(color: _borderColor, width: .65),
    borderRadius: pw.BorderRadius.circular(10),
  ),
  child: pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: children,
  ),
);

pw.Widget _bar(Color color) => pw.Container(
  height: 6,
  decoration: pw.BoxDecoration(
    color: _color(color),
    borderRadius: pw.BorderRadius.circular(4),
  ),
);

pw.Widget _coverage(List<BuyerReportGroup> groups) => _panel([
  _text('What you’ve specified', size: 12, bold: true),
  pw.SizedBox(height: 3),
  _text('How much of this brief you’ve filled in', color: PactBrand.slate),
  for (final (index, group) in groups.indexed) ...[
    pw.SizedBox(height: 8),
    pw.Row(
      children: [
        pw.Expanded(child: _text(group.label)),
        _text('${group.responses.length} of ${group.total}'),
      ],
    ),
    pw.SizedBox(height: 4),
    pw.Stack(
      children: [
        _bar(PactBrand.blueWash),
        if (group.responses.isNotEmpty)
          pw.LayoutBuilder(
            builder: (_, bounds) => pw.SizedBox(
              width: bounds!.maxWidth * group.responses.length / group.total,
              child: _bar(PactBrand.learningReportChartColors[index]),
            ),
          ),
      ],
    ),
  ],
]);

pw.Widget _priceBands(List<BuyerReportPriceBand> bands) => _panel([
  _text('Asking-price range you selected', size: 12, bold: true),
  pw.SizedBox(height: 8),
  pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final band in bands)
        pw.Expanded(
          child: pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 2),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                _bar(band.selected ? PactBrand.blue : PactBrand.blueWash),
                pw.SizedBox(height: 4),
                _text(
                  band.label,
                  size: 8,
                  bold: band.selected,
                  align: pw.TextAlign.center,
                ),
              ],
            ),
          ),
        ),
    ],
  ),
]);

// A table repeats its topic heading when it spans pages. Bound each row so
// even extensively line-broken notes can flow without clipping.
pw.Widget _group(BuyerReportGroup group) {
  final text = group.responses.map((response) => response.value).join('\n');
  if (text.length <= 560 && '\n'.allMatches(text).length <= 14) {
    return _panel([
      _text(group.label, size: 12, bold: true),
      for (final response in group.responses) ...[
        pw.SizedBox(height: 8),
        _text(response.label, bold: true),
        pw.SizedBox(height: 3),
        _text(response.value, color: PactBrand.slate),
      ],
    ]);
  }
  return pw.Table(
    border: const pw.TableBorder(
      top: pw.BorderSide(color: _borderColor, width: .65),
      bottom: pw.BorderSide(color: _borderColor, width: .65),
      left: pw.BorderSide(color: _borderColor, width: .65),
      right: pw.BorderSide(color: _borderColor, width: .65),
    ),
    children: [
      pw.TableRow(
        repeat: true,
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(12, 11, 12, 4),
            child: _text(group.label, size: 12, bold: true),
          ),
        ],
      ),
      for (final response in group.responses)
        for (final (index, part) in _textRows(response.value).indexed)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(12, 3, 12, 7),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    if (index == 0) ...[
                      _text(response.label, bold: true),
                      pw.SizedBox(height: 3),
                    ],
                    _text(part, color: PactBrand.slate),
                  ],
                ),
              ),
            ],
          ),
    ],
  );
}

Iterable<String> _textRows(String value) sync* {
  final lines = value.split('\n');
  for (var start = 0; start < lines.length; start += 12) {
    yield lines.skip(start).take(12).join('\n');
  }
}
