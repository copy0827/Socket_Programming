# Computer Network - 채팅 애플리케이션

카카오톡과 유사한 간단한 채팅 프로그램입니다.

## 필수 기능
- 로그인 및 회원가입
- 귓말 기능
- 회원가입 시 중복 처리

## 데이터베이스 설정

### 1. MySQL 데이터베이스 준비

MySQL이 설치되어 있어야 합니다. MySQL이 실행 중인지 확인하세요:

```bash
# macOS의 경우
brew services list | grep mysql

# 또는
mysql -u root -p
```

### 2. 데이터베이스 생성

MySQL에 접속하여 `network` 데이터베이스를 생성하세요:

```sql
CREATE DATABASE IF NOT EXISTS network CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 3. 애플리케이션 설정

`src/main/resources/application.properties` 파일을 확인하거나, 환경 변수로 데이터베이스 정보를 설정할 수 있습니다:

```bash
# 환경 변수 설정 (선택사항)
export DB_USERNAME=root
export DB_PASSWORD=your_password

# 애플리케이션 실행
./gradlew bootRun
```

또는 `application.properties` 파일에서 직접 수정:

```properties
spring.datasource.username=root
spring.datasource.password=your_password
```

### 4. 데이터베이스 테이블 생성

애플리케이션이 시작되면 JPA가 자동으로 테이블을 생성합니다 (`spring.jpa.hibernate.ddl-auto=update`).

또는 수동으로 테이블을 생성하려면 `DATABASE_SCHEMA.md` 파일을 참고하세요.

## 빌드 및 실행

### 빌드
```bash
./gradlew build
```

### 실행
```bash
./gradlew bootRun
```

### 테스트
```bash
./gradlew test
```

## API 엔드포인트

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

## 기술 스택

- Spring Boot 4.0.0
- Spring Data JPA
- Spring Security
- JWT (JSON Web Token)
- WebSocket (STOMP)
- MySQL
- Lombok






