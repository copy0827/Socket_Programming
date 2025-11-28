# Socket_Programming

카카오톡과 유사한 간단한 채팅 프로그램 - Flutter 프론트엔드 + Spring Boot 백엔드

## 프로젝트 소개

카카오톡과 같은 깔끔한 느낌의 간단한 채팅 프로그램입니다.

## 주요 기능

- ✅ 로그인 및 회원가입
- ✅ 1대1 채팅
- ✅ 그룹 채팅
- ✅ 귓말 기능 (그룹 채팅 내에서 특정 사용자에게만 보이는 메시지)
- ✅ JWT 기반 인증
- ✅ 실시간 메시징 (WebSocket)

## 프로젝트 구조

이 프로젝트는 두 부분으로 구성되어 있습니다:

### 1. Flutter 프론트엔드 (`lib/`, `android/`, `ios/`, etc.)

Flutter 기반의 크로스 플랫폼 모바일 앱입니다.

### 2. Spring Boot 백엔드 (`src/main/java/`)

REST API와 WebSocket을 제공하는 Spring Boot 서버입니다.

## 기술 스택

### 프론트엔드
- **Flutter**: 크로스 플랫폼 모바일 앱 개발
- **Dio**: HTTP 통신
- **SharedPreferences**: 로컬 데이터 저장
- **JSON Serialization**: 데이터 직렬화/역직렬화

### 백엔드
- **Spring Boot 4.0.0**: 웹 애플리케이션 프레임워크
- **Spring Data JPA**: 데이터베이스 ORM
- **Spring Security**: 인증 및 권한 관리
- **JWT (JSON Web Token)**: 토큰 기반 인증
- **WebSocket (STOMP)**: 실시간 양방향 통신
- **MySQL**: 관계형 데이터베이스
- **Lombok**: 보일러플레이트 코드 감소

## 시작하기

### 필수 요구사항

#### 프론트엔드
- Flutter SDK 3.9.0 이상
- Dart SDK
- Android Studio 또는 VS Code

#### 백엔드
- Java 21 이상
- MySQL 8.0 이상
- Gradle (프로젝트에 포함됨)

### 백엔드 설정 및 실행

1. **MySQL 데이터베이스 준비**

   MySQL이 실행 중인지 확인하세요:
   ```bash
   # macOS의 경우
   brew services list | grep mysql
   
   # 또는
   mysql -u root -p
   ```

2. **데이터베이스 생성**

   MySQL에 접속하여 `network` 데이터베이스를 생성하세요:
   ```sql
   CREATE DATABASE IF NOT EXISTS network CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

3. **애플리케이션 설정**

   환경 변수로 데이터베이스 정보를 설정하거나 `src/main/resources/application.properties` 파일을 수정하세요:
   ```bash
   # 환경 변수 설정 (선택사항)
   export DB_USERNAME=root
   export DB_PASSWORD=your_password
   ```

4. **빌드 및 실행**

   ```bash
   # 빌드
   ./gradlew build
   
   # 실행
   ./gradlew bootRun
   ```

   또는 자세한 설정은 `SETUP_GUIDE.md` 파일을 참고하세요.

5. **데이터베이스 테이블 생성**

   애플리케이션이 시작되면 JPA가 자동으로 테이블을 생성합니다 (`spring.jpa.hibernate.ddl-auto=update`).
   
   또는 수동으로 테이블을 생성하려면 `DATABASE_SCHEMA.md` 파일을 참고하세요.

### 프론트엔드 설정 및 실행

1. **저장소 클론**
   ```bash
   git clone https://github.com/copy0827/Socket_Programming.git
   cd Socket_Programming
   ```

2. **의존성 설치**
   ```bash
   flutter pub get
   ```

3. **JSON 직렬화 코드 생성**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **앱 실행**
   ```bash
   flutter run
   ```

## 백엔드 API 엔드포인트

### 인증
- `POST /api/auth/register` - 회원가입
- `POST /api/auth/login` - 로그인

### 채팅방
- `POST /api/chat/rooms` - 채팅방 생성
- `POST /api/chat/rooms/{roomId}/join` - 채팅방 참여
- `GET /api/chat/rooms/{roomId}/messages` - 메시지 조회
- `POST /api/chat/rooms/{roomId}/read` - 읽음 처리
- `GET /api/chat/rooms/{roomId}/unread` - 미읽은 메시지

### 귓말
- `POST /api/chat/whisper` - 귓말 생성/조회
- `GET /api/chat/whisper/{whisperroomId}/messages` - 귓말 메시지 조회
- `POST /api/chat/whisper/{whisperroomId}/read` - 귓말 읽음 처리

## WebSocket

- 연결 엔드포인트: `/ws`
- 채팅 메시지: `/app/chat.sendMessage`
- 귓말 메시지: `/app/chat.sendWhisper`
- 구독 경로: `/topic/room/{roomId}`, `/queue/whisper/{whisperroomId}`

## 프론트엔드 백엔드 연동

Spring Boot 백엔드와 연동하기 위한 설정은 `API_SETUP.md` 파일을 참고하세요.

네트워크 연결 설정은 `NETWORK_SETUP.md` 파일을 참고하세요.

Flutter 연동 가이드는 `FLUTTER_CONNECTION_GUIDE.md` 파일을 참고하세요.

## 문제 해결

### MySQL 연결 오류

1. **MySQL이 실행 중인지 확인**
   ```bash
   # macOS
   brew services list | grep mysql
   # MySQL이 실행 중이 아니면:
   brew services start mysql
   ```

2. **데이터베이스 비밀번호 설정**
   - 환경 변수 사용 (권장):
     ```bash
     export DB_PASSWORD=your_password
     ```
   - 또는 `application.properties` 파일에서 직접 설정

3. **데이터베이스가 존재하는지 확인**
   ```sql
   SHOW DATABASES;
   ```
   `network` 데이터베이스가 없으면 생성:
   ```sql
   CREATE DATABASE network;
   ```

자세한 문제 해결 방법은 `SETUP_GUIDE.md` 파일을 참고하세요.

## 라이선스

이 프로젝트는 개인 프로젝트입니다.
