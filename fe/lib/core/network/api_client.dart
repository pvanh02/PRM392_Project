import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'auth_interceptor.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late final Dio dio;

  factory ApiClient() {
    return _instance;
  }

  // Trên Web (Edge/Chrome): dùng localhost
  // Trên Android Emulator: dùng 10.0.2.2 (alias đặc biệt trỏ về host machine)
  static String get baseUrl =>
      kIsWeb ? 'http://localhost:5159/api' : 'http://10.0.2.2:5159/api';

  ApiClient._internal() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // The interceptor needs a separate dio instance to call refresh without triggering itself infinitely?
    // Actually, we pass the same dio, but we can avoid intercepting /refresh requests if we want, or just let it intercept.
    // Let's create a separate dio instance for refresh if we want to be safe, but passing the main one is often fine 
    // if the interceptor logic prevents infinite loops (which it does because refresh doesn't return 401 usually, it returns 400).
    // To be perfectly safe, let's create a dedicated dio instance for refreshing tokens inside the interceptor.
    
    final refreshDio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
    ));

    dio.interceptors.add(AuthInterceptor(refreshDio));
    
    // Add logging in development
    dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
  }
}
