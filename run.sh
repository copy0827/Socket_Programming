#!/bin/bash
# 애플리케이션 실행 스크립트

echo "=== Computer Network 애플리케이션 실행 ==="
echo ""
echo "MySQL 설정을 확인합니다..."

# MySQL 실행 확인
if ! pgrep -x "mysqld" > /dev/null; then
    echo "⚠️  MySQL이 실행 중이 아닙니다."
    echo "다음 명령으로 MySQL을 시작하세요:"
    echo "  brew services start mysql  (macOS)"
    echo "  또는 sudo systemctl start mysql  (Linux)"
    exit 1
fi

echo "✅ MySQL이 실행 중입니다."
echo ""

# 환경 변수 확인
if [ -z "$DB_PASSWORD" ]; then
    echo "ℹ️  DB_PASSWORD 환경 변수가 설정되지 않았습니다."
    echo "비밀번호가 필요하면 다음 명령을 실행하세요:"
    echo "  export DB_PASSWORD=your_password"
    echo ""
fi

echo "애플리케이션을 시작합니다..."
echo ""

./gradlew bootRun
