import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:reimbursement_form_app/core/errors/app_exception.dart';
import 'package:reimbursement_form_app/features/auth/data/user_model.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../core/storage/secure_storage_service.dart';
import 'auth_api.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final AuthApi _api;
  final SecureStorageService _storage;

  Future<AppUser> login({
    required String username,
    required String password,
  }) async {
    try {
      final data = await _api.login(username: username, password: password);

      final token = data['token'] as String?;
      final userData = data['user'] as Map<String, dynamic>?;
      if (token == null || userData == null) {
        throw const FormatException('Login response is invalid');
      }

      final user = AppUser.fromJson(userData);

      await _storage.write(key: StorageKeys.token, value: token);

      await _storage.write(
        key: StorageKeys.user,
        value: jsonEncode(user.toJson()),
      );

      return user;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        throw const AppException('Username atau password salah.');
      }
      if (error.response?.statusCode == 422) {
        throw const AppException('Username dan password tidak valid.');
      }
      throw const AppException('Backend tidak dapat dihubungi.');
    }
  }

  Future<bool> hasSession() async {
    return await authToken() != null;
  }

  Future<String?> authToken() {
    return _storage.read(StorageKeys.token);
  }

  Future<AppUser?> currentUser() async {
    final rawUser = await _storage.read(StorageKeys.user);
    if (rawUser == null) return null;
    return AppUser.fromJson(jsonDecode(rawUser) as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _storage.delete(StorageKeys.token);

    await _storage.delete(StorageKeys.user);
  }
}
