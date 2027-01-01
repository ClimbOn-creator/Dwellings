import 'dart:math';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'backend_service.dart';
import 'site_content_service.dart';

/// The owner's explicit logo replacement, never a general content reseed.
class RequestedLogoUpdate {
  static const marker = 'image.brand_logo.financial_revision';
  static const filePrefix = 'pact-financial-v1-';
  static const previous = {
    'image.brand_logo.m1':
        'https://tjcrxnqnzaheytzmbyri.supabase.co/storage/v1/object/public/site-media/8ff05523-a6ea-47f9-9029-b39d7cc70b88/1794010718614000-987806550.png',
    'image.brand_logo.m2':
        'https://tjcrxnqnzaheytzmbyri.supabase.co/storage/v1/object/public/site-media/8ff05523-a6ea-47f9-9029-b39d7cc70b88/1794010696987000-895775462.png',
  };

  /// The owner explicitly replaced these exact legacy uploads. Show the
  /// requested artwork immediately, independently of an editor's sign-in.
  /// Once publication completes, a later restoration/upload wins as usual.
  static bool usesRequestedArtwork(String key, String? value) =>
      value != null &&
      previous[key] == value &&
      SiteContentService.published(marker) == null;

  static bool _running = false;

  static Future<void> publishIfNeeded() async {
    if (_running ||
        !BackendService.configured ||
        BackendService.user == null ||
        SiteContentService.published(marker) != null)
      return;
    final pending = previous.entries
        .where(
          (entry) => SiteContentService.published(entry.key) == entry.value,
        )
        .toList();
    if (pending.isEmpty) return;
    _running = true;
    final account = BackendService.user!.id;
    try {
      if (!await SiteContentService.canEdit()) return;
      final bytes = await rootBundle.load('assets/brand/pact-financial.png');
      if (BackendService.user?.id != account) return;
      final bucket = Supabase.instance.client.storage.from('site-media');
      final path =
          '$account/$filePrefix${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}.png';
      await bucket.uploadBinary(
        path,
        bytes.buffer.asUint8List(),
        fileOptions: const FileOptions(contentType: 'image/png', upsert: false),
      );
      final url = bucket.getPublicUrl(path);
      for (final entry in pending) {
        if (BackendService.user?.id != account) return;
        // An intervening editor change must cause the normal RPC conflict.
        await SiteContentService.saveExpected(
          entry.key,
          url,
          expected: entry.value,
        );
      }
      if (BackendService.user?.id != account) return;
      await SiteContentService.saveExpected(marker, url, expected: null);
    } catch (_) {
      // Keep last confirmed values. The next editor refresh may retry safely;
      // old and partially published media are deliberately retained.
    } finally {
      _running = false;
    }
  }
}
