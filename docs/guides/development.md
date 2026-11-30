# 本地开发

最后更新：2026-11-30

环境与第一次运行见[快速开始](quickstart.md)，配置项见[配置](configuration.md)。

## 命令

| 命令 | 作用 |
|---|---|
| `make setup` | 按 `otto.lock.json` 下载 Otto 发布包、`bun install --frozen-lockfile`、启用 `.githooks` |
| `make tui` | 运行终端界面 |
| `make web` | 构建网页界面并由宿主提供（`http://127.0.0.1:8020/ui/`） |
| `make dev` | 宿主 + Vite 开发服务器，需要在 `.env` 中配置 `CORS_ORIGINS` |
| `make server` | 只运行 HTTP 宿主 |
| `make terminal-host` | 只运行 NDJSON 终端宿主 |
| `make check` | 类型检查、`bun test packages`、终端冒烟与文档检查 |
| `make test` / `make test-terminal` | 只跑包测试 / 终端类型检查与冒烟 |
| `make build` | 类型检查并构建网页界面 |
| `make clean` | 删除网页构建产物与缓存 |

所有目标都会先检查 Bun 版本与 `.bun-version`（1.4.4）一致；可用 `BUN=/path/to/bun` 指定。

## 测试分层

- `packages/host/test/`：宿主路由、审批、访问控制等契约测试（确定性夹具）。
- `apps/terminal/scripts/*-smoke.tsx`：终端渲染、交互与完整流程冒烟；`app-real-model-smoke` 需要真实 provider，只手动运行。

## CI

[CI](../../.github/workflows/ci.yml) 用只读令牌 `OTTO_READ_TOKEN` 下载 Otto 发布包，运行 `make setup` 与 `make check`，
再构建 Docker 镜像并做部署冒烟（非 root、健康检查、静态界面、API 鉴权）。PR 标题按 gitmoji 规范检查。
Dependabot 每月检查 Bun 依赖与 GitHub Actions。
