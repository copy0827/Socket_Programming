# Socket_Programming

Flutter 기반 채팅 애플리케이션

## 프로젝트 소개

카카오톡과 같은 깔끔한 느낌의 간단한 채팅 프로그램입니다.

## 주요 기능

- ✅ 로그인 및 회원가입
- ✅ 1대1 채팅
- ✅ 그룹 채팅
- ✅ 귓말 기능 (그룹 채팅 내에서 특정 사용자에게만 보이는 메시지)

## 기술 스택

- **Flutter**: 크로스 플랫폼 모바일 앱 개발
- **Dio**: HTTP 통신
- **SharedPreferences**: 로컬 데이터 저장
- **JSON Serialization**: 데이터 직렬화/역직렬화

## 시작하기

### 필수 요구사항

- Flutter SDK 3.9.0 이상
- Dart SDK
- Android Studio 또는 VS Code

### 설치 방법

1. 저장소 클론
```bash
git clone https://github.com/copy0827/Socket_Programming.git
cd Socket_Programming
```

2. 의존성 설치
```bash
flutter pub get
```

3. JSON 직렬화 코드 생성
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. 앱 실행
```bash
flutter run
```

## 백엔드 연동

Spring Boot 백엔드와 연동하기 위한 설정은 `API_SETUP.md` 파일을 참고하세요.

네트워크 연결 설정은 `NETWORK_SETUP.md` 파일을 참고하세요.

## 프로젝트 구조

```
lib/
├── config/          # API 설정
├── models/          # 데이터 모델
├── screens/         # 화면
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── chat_list_screen.dart
│   ├── chat_screen.dart
│   └── group_chat_screen.dart
├── services/        # API 서비스
│   ├── api_client.dart
│   ├── auth_service.dart
│   └── chat_service.dart
└── widgets/         # 재사용 가능한 위젯
    ├── message_bubble.dart
    └── chat_input.dart
```

## 라이선스

이 프로젝트는 개인 프로젝트입니다.
