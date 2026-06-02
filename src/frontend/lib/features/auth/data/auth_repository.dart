import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_storage.dart';
import 'auth_models.dart';

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<LoginResponse> login({
    required String identifier, // mobile or email
    required String password,
  }) async {
    try {
      final resp = await _dio.post(
        '/auth/login',
        data: {'identifier': identifier, 'password': password},
        options: Options(headers: {'Authorization': ''}),
      );
      final loginResp = LoginResponse.fromJson(resp.data as Map<String, dynamic>);
      await AppStorage.saveTokens(
        access:  loginResp.accessToken,
        refresh: loginResp.refreshToken,
      );
      await AppStorage.saveUserInfo(
        role:     loginResp.userRole,
        tenantId: loginResp.tenantId,
      );
      return loginResp;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      // Best effort – clear local tokens regardless
    } finally {
      await AppStorage.clearTokens();
    }
  }

  Future<bool> tryRefresh() async {
    try {
      final refresh = await AppStorage.getRefreshToken();
      if (refresh == null) return false;
      final resp = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refresh},
        options: Options(headers: {'Authorization': ''}),
      );
      await AppStorage.saveTokens(
        access:  resp.data['access_token']  as String,
        refresh: resp.data['refresh_token'] as String,
      );
      return true;
    } catch (_) {
      await AppStorage.clearTokens();
      return false;
    }
  }
}
