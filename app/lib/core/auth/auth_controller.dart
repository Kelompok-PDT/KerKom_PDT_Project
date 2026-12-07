import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_error.dart';
import 'token_storage.dart';

/// State is the admin token: `null` means logged out.
class AuthController extends Notifier<String?> {
  @override
  String? build() => ref.read(tokenStorageProvider).read();

  Future<void> login(String email, String password) async {
    try {
      final response = await ref
          .read(apiClientProvider)
          .post<Map<String, dynamic>>(
            '/api/auth/login',
            data: {'email': email.trim(), 'password': password},
          );
      final token = response.data?['token'];
      if (token is! String || token.isEmpty) {
        throw const ApiException('Respon login tidak valid.');
      }
      await ref.read(tokenStorageProvider).write(token);
      state = token;
    } on DioException catch (error) {
      throw ApiException(
        describeDioError(error, fallback: 'Login gagal. Coba lagi.'),
      );
    }
  }

  Future<void> logout() async {
    await ref.read(tokenStorageProvider).write(null);
    state = null;
  }
}

final authControllerProvider = NotifierProvider<AuthController, String?>(
  AuthController.new,
);
