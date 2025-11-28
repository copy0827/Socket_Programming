import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/user.dart';

class AuthService {
  final Dio _dio;
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';

  AuthService(this._dio);

  // 로그인 (이메일과 비밀번호만 사용)
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // 이메일과 비밀번호만으로 로그인 요청
      final response = await _dio.post(
        ApiConfig.login,
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      // 디버깅: 응답 데이터 출력
      print('로그인 응답 데이터: ${response.data}');
      print('응답 상태 코드: ${response.statusCode}');

      if (response.data == null) {
        return {
          'success': false,
          'error': '서버 응답이 없습니다',
        };
      }

      // 응답이 data 필드로 감싸져 있을 수 있음
      Map<String, dynamic> data;
      if (response.data is Map) {
        final responseData = response.data as Map<String, dynamic>;
        // data 필드가 있으면 그 안의 값을 사용
        if (responseData.containsKey('data') && responseData['data'] is Map) {
          data = responseData['data'] as Map<String, dynamic>;
        } else {
          data = responseData;
        }
      } else {
        return {
          'success': false,
          'error': '서버 응답 형식이 올바르지 않습니다: ${response.data.runtimeType}',
        };
      }

      // 다양한 토큰 필드명 시도
      String? token = data['token'] as String? ?? 
                      data['accessToken'] as String? ?? 
                      data['access_token'] as String? ??
                      data['jwt'] as String?;
      
      String? refreshToken = data['refreshToken'] as String? ?? 
                             data['refresh_token'] as String?;
      
      // user 필드 찾기 (다양한 필드명 시도)
      Map<String, dynamic>? userData;
      if (data.containsKey('user') && data['user'] is Map) {
        userData = data['user'] as Map<String, dynamic>;
      } else if (data.containsKey('userInfo') && data['userInfo'] is Map) {
        userData = data['userInfo'] as Map<String, dynamic>;
      } else if (data.containsKey('member') && data['member'] is Map) {
        userData = data['member'] as Map<String, dynamic>;
      }

      print('추출된 토큰: ${token != null ? '있음 (길이: ${token.length})' : '없음'}');
      print('추출된 사용자 데이터: ${userData != null ? '있음' : '없음'}');

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'error': '토큰을 받지 못했습니다. 응답 데이터: ${data.keys.toList()}',
        };
      }

      // 토큰 저장
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      print('토큰 저장 완료');
      
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await prefs.setString(_refreshTokenKey, refreshToken);
      }
      
      // 사용자 정보가 없어도 토큰만 있으면 로그인 성공으로 처리
      String? userId;
      String username = '';
      String userEmail = email.trim();
      
      if (userData != null) {
        userId = userData['id'] as String? ?? 
                 userData['userId'] as String? ??
                 userData['user_id'] as String?;
        username = userData['username'] as String? ?? 
                   userData['userName'] as String? ??
                   userData['name'] as String? ?? '';
        userEmail = userData['email'] as String? ?? email.trim();
        
        if (userId != null && userId.isNotEmpty) {
          await prefs.setString(_userIdKey, userId);
        }
      } else {
        // 사용자 정보가 없으면 이메일을 ID로 사용
        userId = email.trim();
        await prefs.setString(_userIdKey, userId);
      }

      return {
        'success': true,
        'user': User(
          id: userId ?? email.trim(),
          username: username,
          email: userEmail,
          profileImageUrl: userData?['profileImageUrl'] as String?,
        ),
      };
    } on DioException catch (e) {
      print('로그인 DioException: ${e.message}');
      print('응답 데이터: ${e.response?.data}');
      return {
        'success': false,
        'error': _handleError(e),
      };
    } catch (e, stackTrace) {
      print('로그인 예외: $e');
      print('스택 트레이스: $stackTrace');
      return {
        'success': false,
        'error': '예상치 못한 오류가 발생했습니다: $e',
      };
    }
  }

  // 회원가입
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.register,
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );

      // 디버깅: 응답 데이터 출력
      print('회원가입 응답 데이터: ${response.data}');
      print('응답 상태 코드: ${response.statusCode}');

      if (response.data == null) {
        return {
          'success': false,
          'error': '서버 응답이 없습니다',
        };
      }

      // 응답이 data 필드로 감싸져 있을 수 있음
      Map<String, dynamic> data;
      if (response.data is Map) {
        final responseData = response.data as Map<String, dynamic>;
        // data 필드가 있으면 그 안의 값을 사용
        if (responseData.containsKey('data') && responseData['data'] is Map) {
          data = responseData['data'] as Map<String, dynamic>;
        } else {
          data = responseData;
        }
      } else {
        return {
          'success': false,
          'error': '서버 응답 형식이 올바르지 않습니다: ${response.data.runtimeType}',
        };
      }

      // 다양한 토큰 필드명 시도
      String? token = data['token'] as String? ?? 
                      data['accessToken'] as String? ?? 
                      data['access_token'] as String? ??
                      data['jwt'] as String?;
      
      String? refreshToken = data['refreshToken'] as String? ?? 
                             data['refresh_token'] as String?;
      
      // user 필드 찾기 (다양한 필드명 시도)
      Map<String, dynamic>? userData;
      if (data.containsKey('user') && data['user'] is Map) {
        userData = data['user'] as Map<String, dynamic>;
      } else if (data.containsKey('userInfo') && data['userInfo'] is Map) {
        userData = data['userInfo'] as Map<String, dynamic>;
      } else if (data.containsKey('member') && data['member'] is Map) {
        userData = data['member'] as Map<String, dynamic>;
      }

      print('추출된 토큰: ${token != null ? '있음 (길이: ${token.length})' : '없음'}');
      print('추출된 사용자 데이터: ${userData != null ? '있음' : '없음'}');

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'error': '토큰을 받지 못했습니다. 응답 데이터: ${data.keys.toList()}',
        };
      }

      // 토큰 저장
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      print('토큰 저장 완료');
      
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await prefs.setString(_refreshTokenKey, refreshToken);
      }
      
      // 사용자 정보가 없어도 토큰만 있으면 회원가입 성공으로 처리
      String? userId;
      String finalUsername = username;
      String finalEmail = email;
      
      if (userData != null) {
        userId = userData['id'] as String? ?? 
                 userData['userId'] as String? ??
                 userData['user_id'] as String?;
        finalUsername = userData['username'] as String? ?? 
                        userData['userName'] as String? ??
                        userData['name'] as String? ?? username;
        finalEmail = userData['email'] as String? ?? email;
        
        if (userId != null && userId.isNotEmpty) {
          await prefs.setString(_userIdKey, userId);
        }
      } else {
        // 사용자 정보가 없으면 이메일을 ID로 사용
        userId = email;
        await prefs.setString(_userIdKey, userId);
      }

      return {
        'success': true,
        'user': User(
          id: userId ?? email,
          username: finalUsername,
          email: finalEmail,
          profileImageUrl: userData?['profileImageUrl'] as String?,
        ),
      };
    } on DioException catch (e) {
      print('회원가입 DioException: ${e.message}');
      print('응답 데이터: ${e.response?.data}');
      return {
        'success': false,
        'error': _handleError(e),
      };
    } catch (e, stackTrace) {
      print('회원가입 예외: $e');
      print('스택 트레이스: $stackTrace');
      return {
        'success': false,
        'error': '예상치 못한 오류가 발생했습니다: $e',
      };
    }
  }

  // 로그아웃
  Future<void> logout() async {
    try {
      await _dio.post(ApiConfig.logout);
    } catch (e) {
      // 에러가 발생해도 로컬 토큰은 삭제
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_userIdKey);
    }
  }

  // 현재 토큰 가져오기
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // 현재 사용자 ID 가져오기
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  // 로그인 상태 확인
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // 에러 처리
  String _handleError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      
      if (data is Map && data.containsKey('message')) {
        return data['message'] as String;
      }
      
      switch (statusCode) {
        case 400:
          return '잘못된 요청입니다. 입력 정보를 확인해주세요.';
        case 401:
          return '인증에 실패했습니다';
        case 403:
          return '권한이 없습니다';
        case 404:
          return '요청한 리소스를 찾을 수 없습니다';
        case 409:
          return '이미 존재하는 이메일입니다';
        case 500:
          return '서버 오류가 발생했습니다';
        default:
          return '서버 오류가 발생했습니다 (상태 코드: $statusCode)';
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return '연결 시간이 초과되었습니다. 서버가 실행 중인지 확인해주세요.';
    } else if (e.type == DioExceptionType.connectionError) {
      final baseUrl = e.requestOptions.baseUrl;
      final isLocalhost = baseUrl.contains('localhost') || baseUrl.contains('127.0.0.1');
      
      String errorMsg = '서버에 연결할 수 없습니다.\n\n가능한 원인:\n'
          '1. 백엔드 서버가 실행 중인지 확인하세요\n'
          '2. 방화벽 설정 확인\n';
      
      if (isLocalhost) {
        errorMsg += '\n⚠️ localhost를 사용 중입니다!\n'
            '실제 기기에서 실행하는 경우:\n'
            '- 컴퓨터의 IP 주소를 사용해야 합니다\n'
            '- 예: http://192.168.0.100:3306/api\n'
            '- api_config.dart에서 IP 주소로 변경하세요\n';
      }
      
      errorMsg += '\n현재 연결 시도 주소: $baseUrl${e.requestOptions.path}';
      
      return errorMsg;
    } else if (e.type == DioExceptionType.badResponse) {
      return '서버 응답 오류가 발생했습니다';
    } else {
      final errorMessage = e.message ?? '알 수 없는 네트워크 오류';
      return '네트워크 오류가 발생했습니다: $errorMessage\n\n'
          '현재 연결 시도 주소: ${e.requestOptions.baseUrl}${e.requestOptions.path}';
    }
  }
}


