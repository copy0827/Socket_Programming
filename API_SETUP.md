# Spring Boot 백엔드 연동 가이드

## 1. 패키지 설치

터미널에서 다음 명령어를 실행하여 필요한 패키지를 설치하세요:

```bash
flutter pub get
```

## 2. JSON 직렬화 코드 생성

모델 클래스의 JSON 직렬화 코드를 생성하기 위해 다음 명령어를 실행하세요:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 3. API 설정

`lib/config/api_config.dart` 파일에서 Spring Boot 백엔드의 Base URL을 설정하세요:

```dart
static const String baseUrl = 'http://localhost:8080/api';
```

실제 서버 주소에 맞게 변경하세요:
- 개발 환경: `http://localhost:8080/api` 또는 `http://10.0.2.2:8080/api` (Android 에뮬레이터)
- 프로덕션: `https://your-api-domain.com/api`

## 4. Spring Boot 백엔드 API 엔드포인트

백엔드에서 다음 엔드포인트를 구현해야 합니다:

### 인증 (Auth)
- `POST /api/auth/login` - 로그인
- `POST /api/auth/register` - 회원가입
- `POST /api/auth/logout` - 로그아웃
- `POST /api/auth/refresh` - 토큰 갱신

### 채팅 (Chat)
- `GET /api/chat/rooms` - 채팅방 목록 조회
- `GET /api/chat/messages/{roomId}` - 메시지 목록 조회
- `POST /api/chat/send` - 메시지 전송
- `POST /api/chat/whisper` - 귓말 전송

## 5. API 요청/응답 형식

### 로그인 요청
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

### 로그인 응답
```json
{
  "token": "jwt_token_here",
  "refreshToken": "refresh_token_here",
  "user": {
    "id": "user_id",
    "username": "username",
    "email": "user@example.com",
    "profileImageUrl": "https://..."
  }
}
```

### 회원가입 요청
```json
{
  "username": "username",
  "email": "user@example.com",
  "password": "password123"
}
```

### 메시지 전송 요청
```json
{
  "roomId": "room_id",
  "content": "메시지 내용"
}
```

### 귓말 전송 요청
```json
{
  "roomId": "room_id",
  "targetUserId": "target_user_id",
  "content": "귓말 내용"
}
```

### 채팅방 목록 응답
```json
{
  "data": [
    {
      "id": "room_id",
      "name": "채팅방 이름",
      "type": "DIRECT" | "GROUP",
      "memberIds": ["user1", "user2"],
      "lastMessage": "마지막 메시지",
      "lastMessageTime": "2024-01-01T00:00:00Z",
      "imageUrl": "https://..."
    }
  ]
}
```

### 메시지 목록 응답
```json
{
  "data": [
    {
      "id": "message_id",
      "senderId": "user_id",
      "senderName": "사용자 이름",
      "content": "메시지 내용",
      "timestamp": "2024-01-01T00:00:00Z",
      "type": "TEXT" | "WHISPER",
      "whisperTargetId": "target_user_id"
    }
  ]
}
```

## 6. 인증 토큰

모든 API 요청에는 Authorization 헤더가 필요합니다:
```
Authorization: Bearer {token}
```

토큰은 자동으로 `ApiClient`의 인터셉터에서 추가됩니다.

## 7. 에러 처리

API 에러는 자동으로 처리되며, 사용자에게 적절한 메시지가 표시됩니다:
- 401: 인증 실패 (자동으로 토큰 갱신 시도)
- 403: 권한 없음
- 404: 리소스를 찾을 수 없음
- 500: 서버 오류

## 8. 테스트

앱을 실행하기 전에:
1. Spring Boot 백엔드가 실행 중인지 확인
2. API Base URL이 올바르게 설정되었는지 확인
3. CORS 설정이 올바른지 확인 (웹의 경우)





