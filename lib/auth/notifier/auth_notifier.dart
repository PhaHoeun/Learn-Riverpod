import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// State = the current token (null / empty means logged out).
class AuthNotifier extends AsyncNotifier<String?> {
  final _dio = Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'));
  final _storage = const FlutterSecureStorage();

  // build() restores the saved token when the app starts.
  // If secure storage is unavailable, treat it as "logged out" instead of
  // leaving the UI stuck in an error/loading state.
  @override
  Future<String?> build() async {
    try {
      return await _storage.read(key: 'token');
    } catch (e) {
      debugPrint('AuthNotifier: cannot read token: $e');
      return null;
    }
  }

  Future<void> signIn(String username, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );
      final token = res.data['token'] as String?;
      if (token == null || token.isEmpty) {
        throw Exception('Login failed: no token received');
      }
      try {
        await _storage.write(key: 'token', value: token);
      } catch (e) {
        // Login still works for this session; token just won't persist.
        debugPrint('AuthNotifier: cannot save token: $e');
      }
      return token;
    });
  }

  Future<void> signOut() async {
    await _storage.delete(key: 'token');
    state = const AsyncData(null);
  }
}

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, String?>(
  AuthNotifier.new,
);
