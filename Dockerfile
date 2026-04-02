# 使用 Ubuntu 22.04 作为基础镜像（更稳定）
FROM ubuntu:22.04

# 避免交互式安装
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Shanghai

# 安装 MySQL、Redis、supervisor 和必要工具
RUN apt-get update && apt-get install -y \
    mysql-server \
    redis-server \
    supervisor \
    curl \
    wget \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

# 设置时区
RUN ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && echo "Asia/Shanghai" > /etc/timezone

# 从官方 wechatpadpro 镜像复制应用文件
COPY --from=wechatpadpro/wechatpadpro:latest /app /app

# 复制配置文件
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY start.sh /app/start.sh
COPY init-mysql.sh /init-mysql.sh
COPY entrypoint.sh /entrypoint.sh

# 赋予执行权限
RUN chmod +x /app/start.sh /init-mysql.sh /entrypoint.sh /app/wechatpadpro-linux-amd64-vios18.61-861

# 创建必要目录
RUN mkdir -p /var/run/mysqld /var/lib/mysql /var/log /app/config && \
    chown -R mysql:mysql /var/run/mysqld /var/lib/mysql

# 暴露端口（Railway 会通过 PORT 环境变量覆盖）
EXPOSE 8057

# 环境变量默认值
ENV PORT=8057
ENV MYSQL_ROOT_PASSWORD=wechatpadpro
ENV MYSQL_DATABASE=wechatpadpro
ENV ADMIN_KEY=28d21d0f9748172c970ba4c208af5564

ENTRYPOINT ["/entrypoint.sh"]
