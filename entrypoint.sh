#!/bin/bash
set -e

MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-wechatpadpro}"
MYSQL_DATABASE="${MYSQL_DATABASE:-wechatpadpro}"
ADMIN_KEY="${ADMIN_KEY:-28d21d0f9748172c970ba4c208af5564}"
PORT="${PORT:-8057}"

echo "[entrypoint] Starting wechatpadpro all-in-one container..."
echo "[entrypoint] PORT=$PORT, MYSQL_DATABASE=$MYSQL_DATABASE"

# 确保目录存在
mkdir -p /var/run/mysqld /var/lib/mysql /var/log
chown -R mysql:mysql /var/run/mysqld /var/lib/mysql

# 如果 MySQL 未初始化，则初始化
if [ ! -d "/var/lib/mysql/mysql" ]; then
  echo "[entrypoint] First run: initializing MySQL..."
  /init-mysql.sh
else
  echo "[entrypoint] MySQL already initialized, skipping init."
fi

# 生成 wechatpadpro 配置文件
mkdir -p /app/config
cat > /app/config/app.conf <<EOF
appname = wechatpadpro
httpport = ${PORT}
runmode = prod

# MySQL 配置
mysqllink = root:${MYSQL_ROOT_PASSWORD}@tcp(127.0.0.1:3306)/${MYSQL_DATABASE}?charset=utf8mb4&parseTime=True&loc=Local

# Redis 配置
redislink = 127.0.0.1:6379
redispass =

# 管理员密钥
admin_key = ${ADMIN_KEY}

# Token 验证
token_key_for_validate = ${TOKEN_KEY:-}
EOF

echo "[entrypoint] Config file generated at /app/config/app.conf"
cat /app/config/app.conf

# 启动 supervisord 管理所有进程
echo "[entrypoint] Starting supervisord..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
