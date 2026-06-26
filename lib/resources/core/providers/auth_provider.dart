// lib/resources/core/providers/auth_provider.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/network/api_client.dart';
import '../api/models/auth_models.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier() : super(const AsyncData(null));

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final response = await apiClient.post(
        'auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        // Safe check to ensure the backend actually returned JSON
        if (response.data is! Map<String, dynamic>) {
          throw Exception('Unexpected server response format.');
        }

        final authData = AuthResponse.fromJson(response.data);

        apiClient.dio.options.headers['Authorization'] = 'Bearer ${authData.accessToken}';

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', authData.accessToken);
        await prefs.setString('refresh_token', authData.refreshToken); // Saved Refresh Token here!

        state = const AsyncData(null);
      } else {
        throw Exception('Invalid server response code.');
      }
    } on DioException catch (e) {
      // SAFELY parse the error message even if the backend returns plain text/HTML
      String errorMsg = 'Login failed. Check your credentials.';
      if (e.response?.data is Map<String, dynamic>) {
        errorMsg = e.response?.data['message'] ?? errorMsg;
      } else if (e.response?.statusCode == 404) {
        errorMsg = 'Endpoint not found (404). Check API URL.';
      }
      state = AsyncError(errorMsg, StackTrace.current);
    } catch (e, st) {
      state = AsyncError(e.toString(), st);
    }
  }

  Future<void> register(String fullName, String email, String password) async {
    state = const AsyncLoading();
    try {
      final response = await apiClient.post(
        'auth/register',
        data: {
          'fullName': fullName,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is! Map<String, dynamic>) {
          throw Exception('Unexpected server response format.');
        }

        final authData = AuthResponse.fromJson(response.data);

        apiClient.dio.options.headers['Authorization'] = 'Bearer ${authData.accessToken}';

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', authData.accessToken);
        await prefs.setString('refresh_token', authData.refreshToken); // Saved Refresh Token here!

        state = const AsyncData(null);
      } else {
        throw Exception('Registration rejected by server.');
      }
    } on DioException catch (e) {
      // SAFELY parse the error message
      String errorMsg = 'Registration failed. Try a different email.';
      if (e.response?.data is Map<String, dynamic>) {
        errorMsg = e.response?.data['message'] ?? errorMsg;
      } else if (e.response?.statusCode == 404) {
        errorMsg = 'Endpoint not found (404). Check API URL.';
      }
      state = AsyncError(errorMsg, StackTrace.current);
    } catch (e, st) {
      state = AsyncError(e.toString(), st);
    }
  }

  // Add this inside AuthNotifier
  Future<void> updateProfile(String fullName, String email) async {
    try {
      // Send the updated data to your backend
      // TODO: If your backend endpoint for updating the user is different, change 'auth/update' below
      final response = await apiClient.put(
        'auth/update',
        data: {
          'fullName': fullName,
          'email': email,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Server rejected the profile update.');
      }
    } on DioException catch (e) {
      String errorMsg = 'Failed to update profile.';
      if (e.response?.data is Map<String, dynamic>) {
        errorMsg = e.response?.data['message'] ?? errorMsg;
      } else if (e.response?.statusCode == 404) {
        errorMsg = 'Update endpoint not found. Check the backend URL!';
      }
      throw Exception(errorMsg);
    }
  }

  Future<void> logout() async {
    apiClient.dio.options.headers.remove('Authorization');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('refresh_token'); // Cleared Refresh Token here!
  }
}

final currentUserProvider = FutureProvider<CurrentUserResponse?>((ref) async {
  try {
    print('--- ATTEMPTING TO FETCH USER PROFILE ---');

    final response = await apiClient.get('auth/me');

    print('--- PROFILE FETCH SUCCESS ---');
    print('Status Code: ${response.statusCode}');
    print('Data: ${response.data}');

    if (response.statusCode == 200 && response.data != null) {
      return CurrentUserResponse.fromJson(response.data);
    }
    return null;
  } catch (e) {
    // NOW WE WILL ACTUALLY SEE THE ERROR!
    print('--- PROFILE FETCH FAILED ---');
    print('Error details: $e');
    return null;
  }
});