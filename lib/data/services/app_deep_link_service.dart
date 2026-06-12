import 'dart:async';

import 'package:app_links/app_links.dart';

class AppDeepLinkService {
  AppDeepLinkService._();

  static final AppDeepLinkService instance = AppDeepLinkService._();

  final AppLinks _appLinks = AppLinks();
  final StreamController<Uri> _linksController = StreamController.broadcast();

  StreamSubscription<Uri>? _subscription;
  Uri? _pendingPaymentLink;
  Uri? _pendingAuthCallbackLink;
  bool _hasStarted = false;

  Stream<Uri> get links => _linksController.stream;

  void start() {
    if (_hasStarted) return;

    _hasStarted = true;
    unawaited(_captureInitialLink());
    _subscription = _appLinks.uriLinkStream.listen(
      _captureLink,
      onError: (_) {},
    );
  }

  Uri? takePendingPaymentLink() {
    final link = _pendingPaymentLink;
    _pendingPaymentLink = null;
    return link;
  }

  Uri? takePendingAuthCallbackLink() {
    final link = _pendingAuthCallbackLink;
    _pendingAuthCallbackLink = null;
    return link;
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _hasStarted = false;
  }

  Future<void> _captureInitialLink() async {
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink == null) return;

      _captureLink(initialLink);
    } catch (_) {
      return;
    }
  }

  void _captureLink(Uri uri) {
    if (_isPaymentLink(uri)) {
      _pendingPaymentLink = uri;
    }
    if (_isAuthCallbackLink(uri)) {
      _pendingAuthCallbackLink = uri;
    }

    if (!_linksController.isClosed) {
      _linksController.add(uri);
    }
  }

  bool _isPaymentLink(Uri uri) {
    return uri.scheme == 'aove360' && uri.host == 'payment';
  }

  bool _isAuthCallbackLink(Uri uri) {
    return uri.scheme == 'com.aove360.app' && uri.host == 'login-callback';
  }
}
