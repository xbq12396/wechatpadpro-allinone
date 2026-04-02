#!/bin/bash
set -e

MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-wechatpadpro}"
MYSQL_DATABASE="${MYSQL_DATABASE:-wechatpadpro}"

echo "[init-mysql.sh] Initializing MySQL data directory..."
mysqld --initialize-insecure --user=mysql --datadir=/var/lib/mysql 2>/dev/null || true

echo "[init-mysql.sh] Starting MySQL temporarily..."
mysqld --user=mysql --datadir=/var/lib/mysql --socket=/var/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --skip-networking=0 &
MYSQL_PID=$!

echo "[init-mysql.sh] Waiting for MySQL to start..."
for i in $(seq 1 30); do
  if mysqladmin ping -h 127.0.0.1 -u root --silent 2>/dev/null; then
    echo "[init-mysql.sh] MySQL started."
    break
  fi
  sleep 1
done

echo "[init-mysql.sh] Setting root password and creating database..."
mysql -h 127.0.0.1 -u root --connect-expired-password <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
FLUSH PRIVILEGES;
EOF

echo "[init-mysql.sh] MySQL initialized successfully."
kill $MYSQL_PID
wait $MYSQL_PID 2>/dev/null || true
echo "[init-mysql.sh] Temporary MySQL stopped."
