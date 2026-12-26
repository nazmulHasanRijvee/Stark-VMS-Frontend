import 'package:dio/dio.dart';

import '../auth/token_manager.dart';

/// Clears the current session when a protected request fails with HTTP 401.
class UnauthenticatedInterceptor extends Interceptor {
  UnauthenticatedInterceptor({required this.tokenManager, this.onSessionExpired});

  final TokenManager tokenManager;
  final void Function()? onSessionExpired;

  bool _isHandling = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isUnauthorized = err.response?.statusCode == 401;

    if (isUnauthorized &&
        !_isHandling &&
        tokenManager.hasSession) {
      _isHandling = true;

      try {
        await tokenManager.clearSession();
        
        onSessionExpired?.call();
      } finally {
        _isHandling = false;
      }
    }

    handler.next(err);
  }
}
