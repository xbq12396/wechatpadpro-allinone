#!/bin/bash
set -e

echo "[start.sh] Waiting for MySQL to be ready..."
for i in $(seq 1 30); do
  if mysqladmin ping -h 127.0.0.1 -u root --password="${MYSQL_ROOT_PASSWORD:-wechatpadpro}" --silent 2>/dev/null; then
    echo "[start.sh] MySQL is ready."
    break
  fi
  echo "[start.sh] MySQL not ready yet, waiting... ($i/30)"
  sleep 2
done

echo "[start.sh] Waiting for Redis to be ready..."
for i in $(seq 1 15); do
  if redis-cli -h 127.0.0.1 ping 2>/dev/null | grep -q PONG; then
    echo "[start.sh] Redis is ready."
    break
  fi
  echo "[start.sh] Redis not ready yet, waiting... ($i/15)"
  sleep 1
done

echo "[start.sh] Starting wechatpadpro..."
cd /app
exec ./wechatpadpro-linux-amd64-vios18.61-861
