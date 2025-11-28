# 플러터 앱 연결 가이드

## 네트워크 에러 해결

### 1. 서버 주소 설정

플러터 앱에서 서버에 접속할 때는 `localhost`가 아닌 **실제 서버 IP 주소**를 사용해야 합니다.

#### 개발 환경 (같은 컴퓨터에서 테스트하는 경우)
- **macOS/Windows**: `http://127.0.0.1:8080` 또는 `http://localhost:8080`
- **Android 에뮬레이터**: `http://10.0.2.2:8080`
- **iOS 시뮬레이터**: `http://localhost:8080` 또는 `http://127.0.0.1:8080`

#### 실제 디바이스에서 테스트하는 경우
1. 컴퓨터의 실제 IP 주소를 확인:
   ```bash
   # macOS/Linux
   ifconfig | grep "inet " | grep -v 127.0.0.1
   
   # Windows
   ipconfig
   ```
   
2. 예시: IP가 `192.168.0.100`인 경우
   - 서버 주소: `http://192.168.0.100:8080`

3. **중요**: 플러터 앱과 서버가 같은 Wi-Fi 네트워크에 연결되어 있어야 합니다.

### 2. API 엔드포인트

```json
// 회원가입
POST http://[서버IP]:8080/api/auth/register
Content-Type: application/json

{
  "username": "testuser",
  "password": "password123",
  "email": "test@example.com",
  "displayName": "Test User"  // 선택 사항 (없으면 username 사용)
}

// 성공 응답
{
  "success": true,
  "message": "회원가입이 완료되었습니다",
  "data": {
    "token": "JWT_TOKEN_HERE",
    "username": "testuser",
    "displayName": "Test User",
    "email": "test@example.com"
  }
}

// 로그인
POST http://[서버IP]:8080/api/auth/login
Content-Type: application/json

{
  "username": "testuser",
  "password": "password123"
}

// 성공 응답
{
  "success": true,
  "message": "로그인에 성공했습니다",
  "data": {
    "token": "JWT_TOKEN_HERE",
    "username": "testuser",
    "displayName": "Test User",
    "email": "test@example.com"
  }
}

// 에러 응답
{
  "success": false,
  "error": "이미 존재하는 아이디입니다",
  "message": "이미 존재하는 아이디입니다"
}
```

### 3. 플러터 코드 예시

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // 개발 환경에 맞게 수정하세요
  static const String baseUrl = 'http://10.0.2.2:8080'; // Android 에뮬레이터
  // static const String baseUrl = 'http://localhost:8080'; // iOS 시뮬레이터
  // static const String baseUrl = 'http://192.168.0.100:8080'; // 실제 디바이스

  // 회원가입
  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String email,
    String? displayName, // 선택 사항
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
          'email': email,
          if (displayName != null && displayName.isNotEmpty) 'displayName': displayName,
        }),
      );

      final Map<String, dynamic> result = jsonDecode(response.body);
      
      if (response.statusCode == 200 && result['success'] == true) {
        return result['data'] as Map<String, dynamic>;
      } else {
        final errorMessage = result['error'] ?? result['message'] ?? '회원가입 실패';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is FormatException) {
        throw Exception('서버 응답 파싱 오류: $e');
      }
      throw Exception('네트워크 오류: $e');
    }
  }

  // 로그인
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      final Map<String, dynamic> result = jsonDecode(response.body);
      
      if (response.statusCode == 200 && result['success'] == true) {
        return result['data'] as Map<String, dynamic>;
      } else {
        final errorMessage = result['error'] ?? result['message'] ?? '로그인 실패';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is FormatException) {
        throw Exception('서버 응답 파싱 오류: $e');
      }
      throw Exception('네트워크 오류: $e');
    }
  }
}
```

### 응답 형식

#### 성공 응답 (회원가입/로그인)
```json
{
  "success": true,
  "message": "회원가입이 완료되었습니다",
  "data": {
    "token": "JWT_TOKEN_HERE",
    "username": "testuser",
    "displayName": "Test User",
    "email": "test@example.com"
  }
}
```

#### 에러 응답
```json
{
  "success": false,
  "error": "이미 존재하는 아이디입니다",
  "message": "이미 존재하는 아이디입니다"
}
```

### 4. 주의사항

1. **CORS 설정**: 서버에서 모든 오리진을 허용하도록 설정되어 있습니다.
2. **방화벽**: 컴퓨터의 방화벽이 8080 포트를 막고 있을 수 있습니다. 확인해주세요.
3. **서버 실행**: 서버가 실행 중인지 확인하세요.
   ```bash
   ./gradlew bootRun
   ```

### 5. 네트워크 에러 디버깅

#### 일반적인 오류:
- `Connection refused`: 서버가 실행되지 않았거나 포트가 잘못되었습니다.
- `Timeout`: 네트워크 연결 문제 또는 서버 응답이 느립니다.
- `CORS error`: 이미 해결되었습니다 (CORS 설정 추가됨).

#### 해결 방법:
1. 서버 로그 확인
2. 플러터 앱의 네트워크 권한 확인 (AndroidManifest.xml)
3. 서버 IP 주소가 올바른지 확인
4. 서버와 클라이언트가 같은 네트워크에 있는지 확인

### 6. Android 네트워크 보안 설정

`android/app/src/main/AndroidManifest.xml`에 추가:

```xml
<application
    ...
    android:usesCleartextTraffic="true">
    ...
</application>
```

### 7. iOS 네트워크 설정

`ios/Runner/Info.plist`에 추가:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 멀티스레드 및 동시성 지원

서버는 이미 여러 사용자가 동시에 사용할 수 있도록 설정되어 있습니다:

- **데이터베이스 연결 풀**: 최대 20개 동시 연결 지원
- **비동기 처리**: 비동기 작업을 위한 스레드 풀 설정
- **멀티스레드 요청 처리**: Spring Boot 기본 지원 (Tomcat)

최대 동시 사용자 수: 약 20명 (데이터베이스 연결 풀 기준)


