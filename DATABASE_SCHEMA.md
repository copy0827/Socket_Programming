# 데이터베이스 스키마 정보

## 기존 테이블 (사용자 제공)

### 1. Users
- `user_id` (PK, AUTO_INCREMENT)
- `user_name` (VARCHAR, UNIQUE, NOT NULL)
- `password_hash` (VARCHAR, NOT NULL)
- `email` (VARCHAR, UNIQUE, NOT NULL)
- `display_name` (VARCHAR, NOT NULL)
- `created_at` (DATETIME, NOT NULL)

### 2. Chatrooms
- `room_id` (PK, AUTO_INCREMENT)
- `room_name` (VARCHAR, NOT NULL)
- `is_group` (BOOLEAN, NOT NULL, DEFAULT FALSE)
- `created_at` (DATETIME, NOT NULL)

### 3. Whispers
- `whisperroom_id` (PK, AUTO_INCREMENT)
- `whisperroom_name` (VARCHAR, NOT NULL)
- `created_at` (DATETIME, NOT NULL)

---

## 추가로 필요한 테이블

### 4. ChatroomMembers (채팅방 멤버 및 읽음 상태 추적)
필요한 컬럼:
- `id` (PK, AUTO_INCREMENT)
- `room_id` (FK → Chatrooms.room_id, NOT NULL)
- `user_id` (FK → Users.user_id, NOT NULL)
- `last_read_at` (DATETIME, NOT NULL) - 마지막 읽은 시간
- `joined_at` (DATETIME, NOT NULL) - 참여한 시간
- UNIQUE CONSTRAINT: (room_id, user_id)

**SQL 생성 스크립트:**
```sql
CREATE TABLE ChatroomMembers (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    room_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    last_read_at DATETIME NOT NULL,
    joined_at DATETIME NOT NULL,
    FOREIGN KEY (room_id) REFERENCES Chatrooms(room_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_chatroom_member (room_id, user_id),
    INDEX idx_user_id (user_id),
    INDEX idx_room_id (room_id)
);
```

### 5. Messages (채팅방 메시지)
필요한 컬럼:
- `message_id` (PK, AUTO_INCREMENT)
- `room_id` (FK → Chatrooms.room_id, NOT NULL)
- `user_id` (FK → Users.user_id, NOT NULL) - 메시지를 보낸 사용자
- `content` (TEXT, NOT NULL) - 메시지 내용
- `created_at` (DATETIME, NOT NULL) - 메시지 전송 시간

**SQL 생성 스크립트:**
```sql
CREATE TABLE Messages (
    message_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME NOT NULL,
    FOREIGN KEY (room_id) REFERENCES Chatrooms(room_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    INDEX idx_room_id (room_id),
    INDEX idx_created_at (created_at)
);
```

### 6. WhisperMembers (귓말 멤버 및 읽음 상태 추적)
필요한 컬럼:
- `id` (PK, AUTO_INCREMENT)
- `whisperroom_id` (FK → Whispers.whisperroom_id, NOT NULL)
- `user_id` (FK → Users.user_id, NOT NULL)
- `last_read_at` (DATETIME, NOT NULL) - 마지막 읽은 시간
- `joined_at` (DATETIME, NOT NULL) - 참여한 시간
- UNIQUE CONSTRAINT: (whisperroom_id, user_id)

**SQL 생성 스크립트:**
```sql
CREATE TABLE WhisperMembers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    whisperroom_id INT NOT NULL,
    user_id INT NOT NULL,
    last_read_at DATETIME NOT NULL,
    joined_at DATETIME NOT NULL,
    FOREIGN KEY (whisperroom_id) REFERENCES Whispers(whisperroom_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_whisper_member (whisperroom_id, user_id),
    INDEX idx_user_id (user_id),
    INDEX idx_whisperroom_id (whisperroom_id)
);
```

### 7. WhisperMessages (귓말 메시지)
필요한 컬럼:
- `whisper_message_id` (PK, AUTO_INCREMENT)
- `whisperroom_id` (FK → Whispers.whisperroom_id, NOT NULL)
- `user_id` (FK → Users.user_id, NOT NULL) - 메시지를 보낸 사용자
- `content` (TEXT, NOT NULL) - 메시지 내용
- `created_at` (DATETIME, NOT NULL) - 메시지 전송 시간
- `is_deleted` (BOOLEAN, NOT NULL, DEFAULT FALSE) - 삭제 여부 (보안 강화)

**SQL 생성 스크립트:**
```sql
CREATE TABLE WhisperMessages (
    whisper_message_id INT AUTO_INCREMENT PRIMARY KEY,
    whisperroom_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME NOT NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (whisperroom_id) REFERENCES Whispers(whisperroom_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    INDEX idx_whisperroom_id (whisperroom_id),
    INDEX idx_created_at (created_at),
    INDEX idx_is_deleted (is_deleted)
);
```

---

## 전체 테이블 요약

| 테이블명 | 용도 | 주요 기능 |
|---------|------|----------|
| Users | 사용자 정보 | 로그인, 회원가입 |
| Chatrooms | 채팅방 정보 | 그룹 채팅방 관리 |
| Whispers | 귓말방 정보 | 1:1 귓말 관리 |
| ChatroomMembers | 채팅방 멤버십 | 멤버 관리 및 읽음 상태 추적 |
| Messages | 채팅 메시지 | 일반 메시지 저장 |
| WhisperMembers | 귓말 멤버십 | 귓말 멤버 관리 및 읽음 상태 추적 |
| WhisperMessages | 귓말 메시지 | 귓말 메시지 저장 (보안 강화) |

---

## 참고사항

1. 모든 외래키는 `ON DELETE CASCADE`로 설정하여 부모 레코드 삭제 시 관련 레코드도 함께 삭제됩니다.
2. 읽음 상태 추적을 위해 `last_read_at` 컬럼이 Member 테이블에 포함되어 있습니다.
3. WhisperMessages에는 `is_deleted` 컬럼이 있어 삭제된 메시지를 추적할 수 있습니다 (보안 강화).
4. 인덱스가 추가되어 조회 성능을 최적화했습니다.






