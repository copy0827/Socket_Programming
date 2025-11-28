# 로그인 문제 해결 가이드

## 수정된 사항

### 1. displayName null 처리
- 로그인 시 `displayName`이 null이거나 비어있으면 `username`을 기본값으로 사용하도록 수정

### 2. 일관된 응답 형식
- 모든 에러 응답을 동일한 JSON 형식으로 통일
- 성공: `{ success: true, message: "...", data: {...} }`
- 에러: `{ success: false, error: "...", message: "..." }`

### 3. Validation 에러 처리
- GlobalExceptionHandler가 일관된 형식으로 에러 반환

## 로그인 API 응답 형식

### 성공 응답
```json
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
```

### 에러 응답

#### 잘못된 아이디/비밀번호
```json
{
  "success": false,
  "error": "아이디 또는 비밀번호가 일치하지 않습니다",
  "message": "아이디 또는 비밀번호가 일치하지 않습니다"
}
```

#### Validation 에러
```json
{
  "success": false,
  "error": "아이디는 필수입니다",
  "message": "아이디는 필수입니다",
  "errors": {
    "username": "아이디는 필수입니다",
    "password": "비밀번호는 필수입니다"
  }
}
```

## 플러터에서 로그인 사용 예시

```dart
Future<Map<String, dynamic>?> login({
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
      // 로그인 성공
      return result['data'] as Map<String, dynamic>;
    } else {
      // 로그인 실패
      final errorMessage = result['error'] ?? result['message'] ?? '로그인 실패';
      print('로그인 오류: $errorMessage');
      return null;
    }
  } catch (e) {
    print('네트워크 오류: $e');
    return null;
  }
}
```

## 디버깅 방법

### 1. 서버 로그 확인
애플리케이션 실행 시 콘솔에서 로그인 요청과 에러를 확인하세요.

### 2. 플러터에서 요청/응답 확인
```dart
print('Request: ${jsonEncode(requestBody)}');
print('Response Status: ${response.statusCode}');
print('Response Body: ${response.body}');
```

### 3. 일반적인 문제들

#### 문제 1: "아이디 또는 비밀번호가 일치하지 않습니다"
- 회원가입한 아이디/비밀번호를 정확히 입력했는지 확인
- 대소문자 구분 확인
- 비밀번호에 특수문자 포함 여부 확인

#### 문제 2: Validation 에러
- username과 password 필드가 비어있지 않은지 확인
- JSON 형식이 올바른지 확인

#### 문제 3: 네트워크 오류
- 서버가 실행 중인지 확인
- 서버 주소가 올바른지 확인
- 인터넷 연결 확인



