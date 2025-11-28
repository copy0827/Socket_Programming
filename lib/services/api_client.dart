import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class ApiClient {
  late final Dio _dio;
  late final AuthService _authService;

  ApiClient() {
    final baseUrl = ApiConfig.baseUrl;
    debugPrint('API Base URL: $baseUrl');
    
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: Duration(seconds: ApiConfig.connectTimeout),
        receiveTimeout: Duration(seconds: ApiConfig.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    
    // 디버그 모드에서 요청/응답 로깅
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
      ));
    }

    // 인터셉터 추가
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // 요청 전에 토큰 추가 (로그인/회원가입 요청은 제외)
          if (!options.path.contains('/auth/login') && 
              !options.path.contains('/auth/register')) {
            final token = await _getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // 401 에러 시 토큰 갱신 시도
          if (error.response?.statusCode == 401) {
            try {
              final refreshed = await _refreshToken();
              if (refreshed) {
                // 토큰 갱신 성공 시 원래 요청 재시도
                final token = await _getToken();
                if (token != null) {
                  error.requestOptions.headers['Authorization'] = 'Bearer $token';
                  final response = await _dio.fetch(error.requestOptions);
                  return handler.resolve(response);
                }
              }
            } catch (e) {
              // 토큰 갱신 실패 시 로그아웃 처리
              await _authService.logout();
            }
          }
          return handler.next(error);
        },
      ),
    );

    _authService = AuthService(_dio);
  }

  Dio get dio => _dio;
  AuthService get authService => _authService;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<bool> _refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refresh_token');
      
      if (refreshToken == null) return false;

      final response = await _dio.post(
        ApiConfig.refreshToken,
        data: {'refreshToken': refreshToken},
      );

      final newToken = response.data['token'] as String;
      await prefs.setString('auth_token', newToken);
      
      return true;
    } catch (e) {
      return false;
    }
  }
}


