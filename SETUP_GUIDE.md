# 설정 가이드

## MySQL 설정 및 애플리케이션 실행 방법

### 1. MySQL 설치 확인

MySQL이 설치되어 있는지 확인:
```bash
which mysql
```

### 2. MySQL 실행 상태 확인

MySQL이 실행 중인지 확인:
```bash
# macOS
brew services list | grep mysql

# Linux
sudo systemctl status mysql

# 또는
ps aux | grep mysql
```

MySQL이 실행 중이 아니면 시작:
```bash
# macOS
brew services start mysql

# Linux
sudo systemctl start mysql
```

### 3. MySQL 접속 및 데이터베이스 생성

MySQL에 접속:
```bash
mysql -u root -p
```

접속 후 다음 SQL을 실행:
```sql
-- 데이터베이스 생성
CREATE DATABASE IF NOT EXISTS network CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 확인
SHOW DATABASES;
USE network;
```

### 4. 애플리케이션 설정

#### 방법 1: 환경 변수 사용 (권장)

터미널에서 환경 변수 설정:
```bash
# 비밀번호가 없는 경우
export DB_USERNAME=root
export DB_PASSWORD=

# 비밀번호가 있는 경우
export DB_USERNAME=root
export DB_PASSWORD=your_password
```

#### 방법 2: application.properties 직접 수정

`src/main/resources/application.properties` 파일을 열어서 수정:
```properties
spring.datasource.username=root
spring.datasource.password=your_password  # 비밀번호가 있는 경우
```

### 5. 애플리케이션 실행

```bash
./gradlew bootRun
```

## 문제 해결

### 문제 1: "Access denied for user 'root'@'localhost'"

**해결 방법:**
1. MySQL 비밀번호 확인:
   ```bash
   mysql -u root -p
   ```
   
2. 환경 변수로 비밀번호 설정:
   ```bash
   export DB_PASSWORD=your_password
   ```

3. 또는 `application.properties`에서 직접 설정:
   ```properties
   spring.datasource.password=your_password
   ```

### 문제 2: MySQL이 실행되지 않음

**해결 방법:**
```bash
# macOS
brew services start mysql

# Linux
sudo systemctl start mysql
```

### 문제 3: 데이터베이스가 존재하지 않음

**해결 방법:**
`application.properties`에 `createDatabaseIfNotExist=true`가 포함되어 있으므로, 데이터베이스가 자동으로 생성됩니다.

또는 수동으로 생성:
```sql
CREATE DATABASE IF NOT EXISTS network;
```

### 문제 4: 포트 3306이 사용 중이 아님

MySQL이 다른 포트에서 실행 중인 경우 `application.properties` 수정:
```properties
spring.datasource.url=jdbc:mysql://localhost:포트번호/network?...
```

## 빠른 시작 (비밀번호 없이 실행)

비밀번호가 없는 MySQL을 사용하는 경우:

1. 환경 변수 설정:
   ```bash
   export DB_USERNAME=root
   export DB_PASSWORD=
   ```

2. 애플리케이션 실행:
   ```bash
   ./gradlew bootRun
   ```

## 빠른 시작 (비밀번호와 함께 실행)

비밀번호가 있는 MySQL을 사용하는 경우:

1. 환경 변수 설정:
   ```bash
   export DB_USERNAME=root
   export DB_PASSWORD=your_password
   ```

2. 애플리케이션 실행:
   ```bash
   ./gradlew bootRun
   ```






