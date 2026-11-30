# 配置

最后更新：2026-11-30

配置由 Otto 的 `loadSettings`（`@pixeldooooog/otto-core`）读取，Kevin 的宿主在
`packages/host/src/services/hostServices.ts` 中调用它。

## 文件

```text
config/defaults.toml < config/local.toml < .env / shell 环境变量
```

| 文件 | 用途 | 入库 |
|---|---|---|
| `config/defaults.toml` | 不含密钥的项目默认值 | 是 |
| `config/local.toml` | 本地不含密钥的覆盖 | 否 |
| `.env` | 密钥与部署覆盖 | 否 |

## 宿主

| 变量 | 用途 | 默认值 |
|---|---|---|
| `HOST` | 绑定地址 | `127.0.0.1` |
| `PORT` | 绑定端口 | `8020` |
| `CORS_ORIGINS` | 显式的浏览器来源，逗号分隔 | 空（只允许同源） |
| `ACCESS_TOKEN` | Bearer 令牌；绑定非回环地址时必填 | 回环时为空 |
| `AGENT_MAX_TOOL_ITERATIONS` | 运维设定的工具循环上限；请求只能调低 | `40` |
| `AGENT_STATE_PATH` | JSON 状态文件 | `.kevin/host/state.json` |

## 智能体运行时

| 变量 | 用途 |
|---|---|
| `AGENT_PROTOCOL` | 默认协议 |
| `AGENT_MAX_TOKENS` | 模型最大输出 token 数 |
| `AGENT_MAX_RETRIES` | 重试次数 |
| `AGENT_BUILTIN_TOOLS` | 内置工具列表 |
| `AGENT_ENABLED_TOOLS` | 启用工具的覆盖 |
| `AGENT_WORKSPACE_ROOT` | 工作区根目录 |
| `AGENT_RUN_STORE` | 运行存储模式 |
| `AGENT_RUN_ROOT` | 运行产物根目录 |
| `AGENT_CONTEXT_COMPACTION_MODEL` | 可选的上下文压缩模型 |

## 模型 provider

OpenAI Chat：

```bash
OPENAI_API_KEY=...
OPENAI_BASE_URL=https://api.openai.com/v1
OPENAI_MODEL=gpt-4o
```

OpenAI Responses：

```bash
OPENAI_RESPONSES_API_KEY=...
OPENAI_RESPONSES_BASE_URL=https://api.openai.com/v1
OPENAI_RESPONSES_MODEL=o3
```

Claude：

```bash
AGENT_CLAUDE_API_KEY=...
AGENT_CLAUDE_BASE_URL=https://api.anthropic.com
AGENT_CLAUDE_MODEL=claude-opus-4-7
```

Gemini：

```bash
GEMINI_API_KEY=...
GEMINI_BASE_URL=https://generativelanguage.googleapis.com/v1
GEMINI_MODEL=gemini-2.5-pro
```

## 自定义模型配置

```bash
AGENT_MODEL_PROFILES=kimi,deepseek

AGENT_MODEL_PROFILE_KIMI_PROTOCOL=openai-chat
AGENT_MODEL_PROFILE_KIMI_BASE_URL=https://api.moonshot.cn/v1
AGENT_MODEL_PROFILE_KIMI_MODEL=kimi-k2
AGENT_MODEL_PROFILE_KIMI_API_KEY=...
AGENT_MODEL_PROFILE_KIMI_ALIASES=moonshot
```

终端用户可以用 `/model kimi` 切换。

## 执行隔离现状

Shell 工具目前直接在宿主机上执行。配置项的名字并不代表存在容器或文件系统的安全边界。`scripts/baseline/` 中的
macOS 可行性脚本没有接入工具执行；Linux 与生产环境的隔离尚未完成。

## 本地开发与远程绑定

使用 Bun 1.4.4（`.bun-version`）。使用 Vite 开发界面时，在宿主环境或 `.env` 中显式设置
`CORS_ORIGINS=http://localhost:5173,http://127.0.0.1:5173`；生产环境默认只允许同源。通配来源会被拒绝。当前的设置
加载器允许 `.env` 覆盖 shell 变量。

`HOST=0.0.0.0` 要求非空的 `ACCESS_TOKEN`，客户端发送 `Authorization: Bearer <token>`。Docker Compose 要求设置该变量，
并且只发布到宿主机的回环接口。健康检查与静态界面保持公开，API 操作需要配置的令牌。回环地址不配令牌是受限的
本地模式，无法阻止本机其他进程访问。自动生成本地令牌尚未实现。

工具循环上限设为零、负数或无效值时回退到 40。请求的上限不能超过运维设定的值。这是工具循环的界限，不是持久化的
token、成本或时间预算。

## 本地命令与工具边界

当前的 LocalExecutor 直接在宿主机执行，不需要 Docker，也没有文件系统或网络隔离。原生沙箱的推出已延期；要求隔离
执行的请求会直接失败（fail closed）。历史决定见[本地执行 ADR](../archive/kernel-baseline/adr-001-local-execution.md)。

- Shell 前台与后台：默认 30 秒，上限 120 秒；stdout 与 stderr 各最多保留 128 KiB，并带字节数与截断标记。
- POSIX 取消：对进程组先发 TERM 再发 KILL。运行时/SDK 的取消会转发给正在执行的命令。这不实现持久任务的取消，
  也管不住逃出进程组的进程。
- 后台记录：最多 128 条临时记录，已结束的可能被淘汰。输出保存在内存中，因此不提供输出文件路径。
- 全部 120 个内置工具都声明了输入 schema。类型不符的输入在调用处理函数之前就被拒绝，不做类型转换。输入与序列化
  后的工具结果各限 256 KiB；超限的成功结果仍视为成功，并附带 JSON 截断预览。
- 启用与拒绝的工具规则在运行时派发与审批恢复时生效。显式的审批要求在 auto 模式下同样生效。持久的、按范围
  绑定的授权与动作对账仍待实现。

## 网页对话

在仓库根目录运行 `make web`，然后打开 `http://127.0.0.1:8020/ui/`（或配置的宿主端口）。这会使用真实的宿主与
本地 provider 配置；`packages/host/test/fixtures` 下的浏览器验收夹具是独立的测试服务。

协议留空时使用 `AGENT_PROTOCOL`。选择一个协议会解析出它对应的服务端模型、端点与 API 密钥；请求中显式给出的字段
覆盖这些默认值。模型配置的响应只暴露“是否已配置”，从不返回 API 密钥。已配置不代表凭据有效。

网页设置目前只在页面会话内有效；持久的 provider 凭据请写在被忽略的 `.env` 中。有待处理的工具审批时，必须先允许或
拒绝，才能发送下一条消息或开始新对话；审批期间草稿会保留。
