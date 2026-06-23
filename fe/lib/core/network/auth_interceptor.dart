import 'package:dio/dio.dart';
import 'token_storage.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;

  AuthInterceptor(this._dio);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Inject token into headers
    final accessToken = await TokenStorage.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401) {
      final refreshToken = await TokenStorage.getRefreshToken();
      final accessToken = await TokenStorage.getAccessToken();
      
      if (refreshToken != null && accessToken != null) {
        try {
          // Attempt to refresh the token
          final response = await _dio.post(
            '/auth/refresh',
            data: {
              'accessToken': accessToken,
              'refreshToken': refreshToken,
            },
            options: Options(headers: {'Content-Type': 'application/json'}),
          );

          if (response.statusCode == 200) {
            // Save new tokens
            final newAccessToken = response.data['accessToken'];
            final newRefreshToken = response.data['refreshToken'];
            
            await TokenStorage.saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
            );

            // Retry the original request with the new token
            err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            final retryResponse = await _dio.fetch(err.requestOptions);
            return handler.resolve(retryResponse);
          }
        } catch (e) {
          // Refresh failed (e.g. refresh token expired or invalid)
          // Clear tokens to force a re-login
          await TokenStorage.clearTokens();
        }
      } else {
        // No tokens available, clear anything that might be corrupted
        await TokenStorage.clearTokens();
      }
    }
    
    return handler.next(err);
  }
}
