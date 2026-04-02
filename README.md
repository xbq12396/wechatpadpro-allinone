# WeChatPadPro All-in-One Docker 镜像

将 WeChatPadPro + MySQL + Redis 打包到单个容器中，解决 Railway 等 PaaS 平台部署问题。

## 功能特点

- 基于 `wechatpadpro/wechatpadpro:latest` 官方镜像
- 内置 MySQL 8.0 和 Redis 7.0
- 使用 Supervisor 管理多进程
- 自动初始化数据库
- 支持环境变量配置

## 环境变量

| 变量 | 默认值 | 说明 |
|---|---|---|
| `PORT` | `8057` | WeChatPadPro 服务端口 |
| `MYSQL_ROOT_PASSWORD` | `wechatpadpro` | MySQL root 密码 |
| `MYSQL_DATABASE` | `wechatpadpro` | MySQL 数据库名 |
| `ADMIN_KEY` | `28d21d0f9748172c970ba4c208af5564` | 管理员密钥 |
| `TOKEN_KEY` | （空） | Token 验证密钥 |

## 本地测试

```bash
docker build -t wechatpadpro-allinone .
docker run -p 8057:8057 -e ADMIN_KEY=your_key wechatpadpro-allinone
```

## Railway 部署

1. 将此目录推送到 GitHub 仓库
2. 在 Railway 中创建新服务，选择 GitHub 仓库
3. Railway 会自动检测 Dockerfile 并构建
4. 配置环境变量（可选）
5. 部署完成后访问 `https://your-service.up.railway.app`

## 验证服务

```bash
# 检查服务状态
curl https://your-service.up.railway.app/Admin/GenAuthKey?key=28d21d0f9748172c970ba4c208af5564 -X POST

# 获取 A16 数据
curl https://your-service.up.railway.app/Login/GetA16Data?authcode=YOUR_AUTHCODE -X POST
```

## 注意事项

- MySQL 和 Redis 数据存储在容器内，重启后数据会丢失
- 生产环境建议使用外部数据库服务
- Railway 免费套餐有资源限制，可能需要升级
