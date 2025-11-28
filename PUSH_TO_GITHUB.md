# GitHub에 푸시하는 방법

## 1. Personal Access Token 생성

1. https://github.com/settings/tokens 접속
2. "Generate new token (classic)" 클릭
3. Note: "Flutter Chat App" 입력
4. 권한: `repo` 체크
5. "Generate token" 클릭
6. 토큰 복사 (한 번만 표시됨!)

## 2. 푸시 방법

### 방법 1: 명령어로 푸시 (토큰 입력)
```bash
git push -u origin main
```
- Username: copy0827
- Password: 생성한 Personal Access Token 입력

### 방법 2: URL에 토큰 포함
```bash
git remote set-url origin https://YOUR_TOKEN@github.com/copy0827/Socket_Programming.git
git push -u origin main
```
(YOUR_TOKEN을 실제 토큰으로 변경)

### 방법 3: GitHub CLI 사용
```bash
gh auth login
git push -u origin main
```

## 현재 상태

✅ Git 저장소 초기화 완료
✅ 모든 파일 커밋 완료 (151개 파일)
✅ 원격 저장소 연결 완료
⏳ GitHub 푸시 대기 중

