import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquor_shop/core/api/api_client.dart';
import 'package:liquor_shop/core/api/api_endpoints.dart';
import 'package:liquor_shop/core/providers/api_client_provider.dart';
import 'package:liquor_shop/features/auth/data/models/auth_hive_model.dart';
import 'auth_datasource.dart';

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasource(ref.watch(apiClientProvider));
});

class AuthRemoteDatasource implements IAuthDatasource {
  final ApiClient _apiClient;

  AuthRemoteDatasource(this._apiClient);

  @override
  Future<bool> register(AuthHiveModel model) async {
    await _apiClient.post(
      ApiEndpoints.register,
      data: {
        'fullName': model.fullName,
        'email': model.email,
        'password': model.password,
        'ageVerified': model.ageVerified,
      },
    );
    return true;
  }

  @override
  Future<AuthHiveModel?> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data as Map<String, dynamic>;
    await _apiClient.saveToken(data['accessToken'] as String);
    return AuthHiveModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Not part of [IAuthDatasource] since the local datasource has no
  /// equivalent operation (mirrors [uploadAvatar] below).
  Future<AuthHiveModel?> loginWithGoogle(String idToken) async {
    final response = await _apiClient.post(
      ApiEndpoints.googleLogin,
      data: {'idToken': idToken},
    );
    final data = response.data as Map<String, dynamic>;
    await _apiClient.saveToken(data['accessToken'] as String);
    return AuthHiveModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Not part of [IAuthDatasource] since the local datasource has no
  /// equivalent operation (mirrors [uploadAvatar] below).
  Future<String> forgotPassword(String email) async {
    final response = await _apiClient.post(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
    );
    return (response.data as Map<String, dynamic>)['message'] as String? ?? 'Reset code sent.';
  }

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.resetPassword,
      data: {'email': email, 'otp': otp, 'newPassword': newPassword},
    );
    return (response.data as Map<String, dynamic>)['message'] as String? ?? 'Password updated.';
  }

  @override
  Future<AuthHiveModel?> getCurrentUser() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.userProfile);
      return AuthHiveModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  @override
  Future<bool> logout() async {
    await _apiClient.clearToken();
    return true;
  }

  @override
  Future<bool> isEmailExists(String email) async {
    // The backend has no dedicated check endpoint; register() surfaces a
    // 409 Conflict itself, which the repository maps to a Failure.
    return false;
  }

  /// Uploads a new profile picture; not part of [IAuthDatasource] since the
  /// local datasource has no equivalent operation. Returns the server-side
  /// path of the stored avatar (e.g. '/uploads/avatars/xyz.jpg').
  Future<String> uploadAvatar(File file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.path.split(Platform.pathSeparator).last),
    });
    final response = await _apiClient.post(ApiEndpoints.userAvatar, data: formData);
    final data = response.data as Map<String, dynamic>;
    return data['profilePicture'] as String;
  }
}
