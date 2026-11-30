# 快速开始

最后更新：2026-11-30

## 环境要求

- Bun 1.4.4（见 `.bun-version`）与 Git
- GitHub CLI，以及能读取私有仓库 Otto 的账号（下载内核发布包，见 [Otto 依赖](otto-dependency.md)）
- 本地执行命令需要 macOS 或 Linux
- 至少一个模型 provider 的密钥
- 只有构建或运行容器镜像时才需要 Docker

## 安装

```bash
make setup          # 下载 otto.lock.json 固定的 Otto 包、安装依赖并启用提交钩子
cp .env.example .env
```

填入一个 provider 密钥：

```bash
OPENAI_API_KEY=...
OPENAI_MODEL=your-model-id
```

## 运行终端界面

```bash
make tui
```

常用斜杠命令：

| 命令 | 作用 |
|---|---|
| `/status` | 查看运行时状态 |
| `/model` | 列出或切换模型配置 |
| `/sessions` | 列出保存的终端会话 |
| `/resume <id>` | 恢复保存的终端会话 |
| `/tasks` | 列出任务记录 |
| `/permissions` | 查看权限状态 |
| `/prompt` | 查看提示词上下文 |
| `/diff` | 查看工作区 diff |

## 运行网页界面

```bash
make web
```

打开 `http://localhost:8020/ui/`。

本地迭代前端时，在 `.env` 中显式配置宿主允许的浏览器来源：

```dotenv
CORS_ORIGINS=http://localhost:5173,http://127.0.0.1:5173
```

然后运行：

```bash
make dev            # 宿主 + Vite 开发服务器
```

## 调用 HTTP API

```bash
make server
```

```bash
curl -fsS http://127.0.0.1:8020/health
curl -fsS http://127.0.0.1:8020/api/v1/agent/model-profiles
```

对话请求：

```bash
curl -X POST http://127.0.0.1:8020/api/v1/agent/chat \
  -H 'Content-Type: application/json' \
  -d '{"message":"Summarize this repository","model_profile":"openai"}'
```

流式请求：

```bash
curl -N -X POST http://127.0.0.1:8020/api/v1/agent/chat/stream \
  -H 'Content-Type: application/json' \
  -d '{"message":"Summarize this repository","model_profile":"openai"}'
```

## 验证

```bash
make check                                    # 类型检查、测试、终端冒烟与文档检查
bun run --cwd apps/terminal app-flow-smoke    # 终端完整流程冒烟
```
