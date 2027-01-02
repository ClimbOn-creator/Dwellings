import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const homeStoryLayoutKey = 'home.story.collageLayout';

/// Geometry is stored relative to the collage width at every screen size.
class HomeStoryPhoto {
  const HomeStoryPhoto(this.id, this.rect, this.angle, {this.upload});

  final String id;
  final Rect rect;
  final double angle;
  final String? upload;

  static const originals = [
    ('image.about.workshop', 'assets/images/pact-workshop.jpg'),
    ('image.design-preview.project.0', 'assets/images/hero-city.jpg'),
    ('image.about.river', 'assets/images/pact-river.jpg'),
    ('image.home.story.courtyard', 'assets/images/residential-courtyard.jpg'),
    ('image.design-preview.project.4', 'assets/images/commercial-atrium.jpg'),
    ('image.home.story.facade', 'assets/images/affinity-reflection-facade.jpg'),
    ('image.design-preview.project.5', 'assets/images/affinity-city-hero.jpg'),
  ];

  static const defaults = [
    HomeStoryPhoto('0', Rect.fromLTWH(.052, .060, .56, .39), -.075),
    HomeStoryPhoto('1', Rect.fromLTWH(.654, .023, .29, .25), .082),
    HomeStoryPhoto('2', Rect.fromLTWH(.666, .322, .28, .27), -.063),
    HomeStoryPhoto('3', Rect.fromLTWH(.040, .505, .40, .28), .073),
    HomeStoryPhoto('4', Rect.fromLTWH(.515, .646, .426, .267), -.070),
    HomeStoryPhoto('5', Rect.fromLTWH(.106, .840, .35, .329), -.061),
    HomeStoryPhoto('6', Rect.fromLTWH(.501, .977, .43, .26), .078),
  ];

  int? get originalIndex {
    final index = int.tryParse(id);
    return index != null && index >= 0 && index < originals.length
        ? index
        : null;
  }

  String get contentKey {
    final index = originalIndex;
    return index == null ? 'image.home.story.upload.$id' : originals[index].$1;
  }

  String? get asset {
    final index = originalIndex;
    return index == null ? null : originals[index].$2;
  }

  HomeStoryPhoto move(Offset delta) => HomeStoryPhoto(
    id,
    Rect.fromLTWH(
      (rect.left + delta.dx).clamp(0.0, 1 - rect.width),
      math.max(0, rect.top + delta.dy),
      rect.width,
      rect.height,
    ),
    angle,
    upload: upload,
  );

  HomeStoryPhoto resize(double width) {
    final nextWidth = width.clamp(.12, .96);
    return HomeStoryPhoto(
      id,
      Rect.fromLTWH(
        math.min(rect.left, 1 - nextWidth),
        rect.top,
        nextWidth,
        rect.height / rect.width * nextWidth,
      ),
      angle,
      upload: upload,
    );
  }

  HomeStoryPhoto withUpload(String url) =>
      HomeStoryPhoto(id, rect, angle, upload: url);

  static double heightOf(List<HomeStoryPhoto> photos) => photos.isEmpty
      ? 0
      : photos.map((photo) => photo.rect.bottom).reduce(math.max) + .053;

  static List<HomeStoryPhoto> fromPublished(String? text) {
    if (text == null) return defaults;
    try {
      final rows = jsonDecode(text) as List<dynamic>;
      final result = <HomeStoryPhoto>[];
      final ids = <String>{};
      for (final value in rows) {
        final data = value as Map<String, dynamic>;
        final id = data['id'] as String;
        final rect = Rect.fromLTWH(
          (data['x'] as num).toDouble(),
          (data['y'] as num).toDouble(),
          (data['w'] as num).toDouble(),
          (data['h'] as num).toDouble(),
        );
        final angle = (data['r'] as num).toDouble();
        final upload = data['url'] as String?;
        final photo = HomeStoryPhoto(id, rect, angle, upload: upload);
        final uri = Uri.tryParse(upload ?? '');
        if (!RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(id) ||
            !ids.add(id) ||
            !rect.isFinite ||
            rect.left < 0 ||
            rect.top < 0 ||
            rect.width < .12 ||
            rect.right > 1.0001 ||
            rect.height <= 0 ||
            !angle.isFinite ||
            (photo.asset == null &&
                (uri?.scheme != 'https' || uri!.host.isEmpty))) {
          return defaults;
        }
        result.add(photo);
      }
      return result;
    } on FormatException {
      return defaults;
    } on TypeError {
      return defaults;
    }
  }

  static String encode(List<HomeStoryPhoto> photos) {
    double round(double coordinate) =>
        double.parse(coordinate.toStringAsFixed(5));
    return jsonEncode([
      for (final photo in photos)
        {
          'id': photo.id,
          'x': round(photo.rect.left),
          'y': round(photo.rect.top),
          'w': round(photo.rect.width),
          'h': round(photo.rect.height),
          'r': round(photo.angle),
          if (photo.upload != null) 'url': photo.upload,
        },
    ]);
  }
}
