import 'site_content_service.dart';

/// Public event URL only. Cal.com API keys must never enter the web bundle.
abstract final class CalBookingConfig {
  static const contentKey = 'consulting.booking.cal_url';
  static const bundledUrl = String.fromEnvironment(
    'CAL_CONSULTATION_URL',
    defaultValue: 'https://cal.com/daniela-fischer-f8pv1d/30min',
  );
  static Uri? get event =>
      parse(SiteContentService.published(contentKey) ?? bundledUrl);

  static Uri? parse(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        !const {'cal.com', 'www.cal.com'}.contains(uri.host.toLowerCase()) ||
        (uri.hasPort && uri.port != 443))
      return null;
    final parts = uri.pathSegments.where((part) => part.isNotEmpty).toList();
    if (parts.length != 2 ||
        parts.any(
          (part) =>
              part == '.' ||
              part == '..' ||
              !RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(part),
        ))
      return null;
    return Uri.https('cal.com', '/${parts.join('/')}');
  }
}
