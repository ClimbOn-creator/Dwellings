/// Only fixed app destinations survive an OAuth round trip. Browser query
/// strings, tokens, fragments and caller-supplied URLs are never forwarded.
abstract final class AuthReturnLocation {
  static const learningModules = {
    'learning-dashboard',
    'learning-map',
    'learning-prepare',
    'learning-search',
    'learning-quiz',
    'learning-seminars',
    'learning-transaction-room',
  };
  static Uri web(Uri page, {String? module}) {
    if (!const {'https', 'http'}.contains(page.scheme) ||
        page.host.isEmpty ||
        page.userInfo.isNotEmpty) {
      throw ArgumentError.value(page, 'page', 'A web origin is required');
    }
    final root = Uri.parse('${page.origin}/');
    return learningModules.contains(module)
        ? root.replace(queryParameters: {'module': module!})
        : root;
  }
}
