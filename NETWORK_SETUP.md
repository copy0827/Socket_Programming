# 네트워크 연결 설정 가이드

## 문제: "서버에 연결할 수 없습니다" 오류

이 오류는 Flutter 앱이 백엔드 서버에 연결할 수 없을 때 발생합니다.

## 해결 방법

### 1. Android 에뮬레이터 사용 중인 경우

**자동 설정됨**: `http://10.0.2.2:3306/api` 사용

에뮬레이터는 자동으로 `10.0.2.2`를 사용하도록 설정되어 있습니다.
별도 설정이 필요 없습니다.

### 2. 실제 Android/iOS 기기 사용 중인 경우 ⚠️

**필수 설정 필요!**

1. 컴퓨터의 IP 주소 확인:
   - **Mac/Linux**: 터미널에서 `ifconfig` 또는 `ip addr` 실행
   - **Windows**: 명령 프롬프트에서 `ipconfig` 실행
   - `192.168.x.x` 형식의 IP 주소를 찾으세요

2. `lib/config/api_config.dart` 파일 수정:
   ```dart
   static const bool USE_DEVICE_IP = true;  // false → true로 변경
   static const String DEVICE_IP = '192.168.0.100';  // 컴퓨터의 실제 IP 주소로 변경
   ```

3. 앱 재시작

### 3. 웹에서 실행 중인 경우

**자동 설정됨**: `http://localhost:3306/api` 사용

웹 브라우저에서는 localhost를 직접 사용할 수 있습니다.

### 4. iOS 시뮬레이터 사용 중인 경우

**자동 설정됨**: `http://localhost:3306/api` 사용

iOS 시뮬레이터는 localhost를 직접 사용할 수 있습니다.

## 컴퓨터 IP 주소 확인 방법

### Mac
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

### Linux
```bash
ip addr show | grep "inet " | grep -v 127.0.0.1
```

### Windows
```cmd
ipconfig
```
출력에서 "IPv4 주소" 또는 "IPv4 Address"를 찾으세요.

## 추가 확인 사항

1. **백엔드 서버가 실행 중인가요?**
   - Spring Boot 서버가 `localhost:3306`에서 실행 중인지 확인

2. **방화벽 설정**
   - 컴퓨터의 방화벽이 3306 포트를 차단하지 않는지 확인

3. **같은 네트워크에 연결되어 있나요?**
   - 실제 기기와 컴퓨터가 같은 Wi-Fi 네트워크에 연결되어 있어야 합니다

4. **포트 번호 확인**
   - Spring Boot가 실제로 3306 포트에서 실행 중인지 확인
   - 일반적으로 Spring Boot는 8080 포트를 사용합니다

## 빠른 테스트

터미널에서 다음 명령어로 서버 연결을 테스트할 수 있습니다:

```bash
curl http://localhost:3306/api/auth/register
```

연결이 되면 서버가 정상적으로 실행 중인 것입니다.




