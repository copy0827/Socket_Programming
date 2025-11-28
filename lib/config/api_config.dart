import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // ⚠️ 실제 기기를 사용하는 경우, 아래 USE_DEVICE_IP를 true로 설정하고
  // 컴퓨터의 IP 주소를 입력하세요!
  static const bool USE_DEVICE_IP = false; // 실제 기기 사용 시 true로 변경
  static const String DEVICE_IP = '192.168.0.100'; // 컴퓨터의 IP 주소로 변경
  
  // Spring Boot 백엔드 API Base URL
  // 플랫폼에 따라 자동으로 설정됩니다
  static String get baseUrl {
    // 실제 기기를 사용하는 경우 강제로 IP 주소 사용
    if (USE_DEVICE_IP) {
      return 'http://$DEVICE_IP:3306/api';
    }
    
    if (kIsWeb) {
      // 웹: localhost 사용
      return 'http://localhost:3306/api';
    } else if (Platform.isAndroid) {
      // Android 에뮬레이터: 10.0.2.2 사용 (호스트 머신의 localhost)
      // 실제 기기: USE_DEVICE_IP를 true로 설정하고 DEVICE_IP를 입력하세요
      return 'http://10.0.2.2:3306/api';
    } else if (Platform.isIOS) {
      // iOS 시뮬레이터: localhost 사용 가능
      // 실제 기기: USE_DEVICE_IP를 true로 설정하고 DEVICE_IP를 입력하세요
      return 'http://localhost:8080/api';
    }
    // 기본값
    return 'http://localhost:8080/api';
  }
  
  // 프로덕션 환경의 경우:
  // static const String baseUrl = 'https://your-api-domain.com/api';
  
  // API 엔드포인트
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  
  static const String users = '/users';
  static const String userProfile = '/users/profile';
  
  static const String chatRooms = '/chat/rooms';
  static const String chatMessages = '/chat/messages';
  static const String sendMessage = '/chat/send';
  static const String sendWhisper = '/chat/whisper';
  
  // 타임아웃 설정 (초)
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;
}


