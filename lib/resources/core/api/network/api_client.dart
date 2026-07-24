// lib/resources/core/api/network/api_client.dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  final Dio dio;

  ApiClient() : dio = Dio() {
    dio.options.baseUrl = _getBaseUrl();
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 15);
    dio.options.sendTimeout = const Duration(seconds: 15); // 🌟 Added send timeout
    dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // --- AUTOMATIC SILENT TOKEN REFRESH & ERROR INTERCEPTOR ---
    dio.interceptors.add(QueuedInterceptorsWrapper(
      onError: (DioException e, handler) async {
        // 1. --- HANDLE 401 UNAUTHORIZED (TOKEN REFRESH) ---
        if (e.response?.statusCode == 401) {
          final prefs = await SharedPreferences.getInstance();
          final refreshToken = prefs.getString('refresh_token');

          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              print('--- ACCESS TOKEN EXPIRED! INTERCEPTOR ATTEMPTING AUTOMATIC REFRESH ---');

              final refreshDio = Dio(BaseOptions(
                baseUrl: dio.options.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
              ));

              final response = await refreshDio.post(
                'auth/refresh',
                data: {
                  'refreshToken': refreshToken,
                },
              );

              if (response.statusCode == 200 && response.data != null) {
                final newAccessToken = response.data['accessToken'];
                final newRefreshToken = response.data['refreshToken'];

                if (newAccessToken != null) {
                  print('--- TOKEN REFRESH SUCCESSFUL! RETRYING THE ORIGINAL CALL ---');

                  await prefs.setString('auth_token', newAccessToken);
                  if (newRefreshToken != null && newRefreshToken.toString().isNotEmpty) {
                    await prefs.setString('refresh_token', newRefreshToken);
                  }

                  dio.options.headers['Authorization'] = 'Bearer $newAccessToken';

                  final requestOptions = e.requestOptions;
                  requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

                  final retryResponse = await dio.request(
                    requestOptions.path,
                    options: Options(
                      method: requestOptions.method,
                      headers: requestOptions.headers,
                    ),
                    data: requestOptions.data,
                    queryParameters: requestOptions.queryParameters,
                  );

                  return handler.resolve(retryResponse);
                }
              }
            } catch (refreshError) {
              print('--- AUTOMATIC REFRESH FAILED. SESSION EXPIRED COMPLETELY: $refreshError ---');
              await prefs.remove('auth_token');
              await prefs.remove('refresh_token');
              dio.options.headers.remove('Authorization');
            }
          }
        }

        // 🌟 2. --- NEW: FRIENDLY NETWORK TIMEOUT HANDLING ---
        String friendlyMessage = 'Something went wrong. Please try again.';

        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          friendlyMessage = 'Connection timed out. Please check your internet connection.';
        } else if (e.type == DioExceptionType.connectionError) {
          friendlyMessage = 'No internet connection. Please check your Wi-Fi or mobile data.';
        } else if (e.response != null && e.response?.data is Map) {
          // If the backend sent a specific error message, keep it!
          friendlyMessage = e.response?.data['message'] ?? e.response?.data['title'] ?? 'Server error occurred.';
        } else {
          friendlyMessage = e.message ?? friendlyMessage;
        }

        // Overwrite the raw, ugly Dio error with our friendly one
        final customException = DioException(
          requestOptions: e.requestOptions,
          response: e.response,
          type: e.type,
          error: friendlyMessage,
        );

        // Pass the custom error down to the UI
        return handler.next(customException);
      },
    ));

    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  String _getBaseUrl() {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;

    return 'https://matger-api-qoc1.onrender.com/api/';
  }

  // --- Methods ---
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return await dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) async {
    return await dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) async {
    return await dio.put(path, data: data);
  }

  Future<Response> patch(String path, {dynamic data}) async {
    return await dio.patch(path, data: data);
  }

  Future<Response> delete(String path, {dynamic data}) async {
    return await dio.delete(path, data: data);
  }
}

// Global instance
final apiClient = ApiClient();