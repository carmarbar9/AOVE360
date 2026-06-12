import 'dart:async';

import 'package:aove360/data/services/auth_global_error_handler.dart';
import 'package:flutter/foundation.dart';

class AppGlobalErrorHandler {
  const AppGlobalErrorHandler({
    required AuthGlobalErrorHandler authErrorHandler,
  }) : _authErrorHandler = authErrorHandler;

  final AuthGlobalErrorHandler _authErrorHandler;

  void installFlutterHandlers() {
    FlutterError.onError = handleFlutterError;
    PlatformDispatcher.instance.onError = handlePlatformError;
  }

  void handleFlutterError(FlutterErrorDetails details) {
    final exception = details.exception;
    if (_authErrorHandler.canHandle(exception)) {
      handleZoneError(exception, details.stack ?? StackTrace.current);
      return;
    }

    FlutterError.presentError(details);
  }

  bool handlePlatformError(Object error, StackTrace stack) {
    if (!_authErrorHandler.canHandle(error)) return false;

    handleZoneError(error, stack);
    return true;
  }

  void handleZoneError(Object error, StackTrace stack) {
    if (_authErrorHandler.canHandle(error)) {
      unawaited(_authErrorHandler.handle(error));
      return;
    }

    FlutterError.presentError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }
}
