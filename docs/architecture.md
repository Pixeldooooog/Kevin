# 架构

状态：现行　　最后更新：2026-11-30

Kevin 是 Bun/TypeScript workspace。智能体内核（运行时、模型、工具、权限、存储、任务）在私有仓库 Otto 中维护，
Kevin 通过发布版本 `@pixeldooooog/otto-core` 使用编译后的 JavaScript 与类型声明，不保留内核源码，安装方式见
[Otto 依赖](guides/otto-dependency.md)。Kevin 自己负责宿主进程、产品界面与产品配置。

```mermaid
graph TB
    Terminal["apps/terminal（Ink 终端界面）"] --> TerminalHost["packages/host/src/terminal"]
    Web["apps/web（Solid 网页界面）"] --> Http["packages/host/src/api"]
    TerminalHost --> Services["packages/host/src/services/hostServices.ts"]
    Http --> Services
    Services --> Otto["@pixeldooooog/otto-core（Otto 发布包）"]
```

## 模块边界

| 位置 | 负责 | 不负责 |
|---|---|---|
| `apps/terminal` | Ink 界面、终端协议客户端、布局、对话记录渲染与冒烟脚本 | 直接调用内核、读写状态文件 |
| `apps/web` | Solid 界面与 Vite 构建 | 直接调用内核 |
| `packages/host` | Bun 宿主进程：HTTP 路由、静态网页服务、共享服务组装、终端宿主传输 | 实现通用智能体能力（属于 Otto） |
| `@pixeldooooog/otto-core` | 运行时、模型配置与客户端、工具、权限、任务、状态存储、配置加载 | 任何 Kevin 产品身份 |
| `config/` | 不含密钥的默认值与本地覆盖的形状 | 凭据 |
| `deploy/` | 容器与 compose 入口 | — |

依赖方向：`apps/* → packages/host → @pixeldooooog/otto-core`，不得反向依赖。内核只通过 `otto.lock.json`
固定的发布版本引入（版本 + SHA-256），不使用源码链接或子模块。

## 分层规则

- 界面入口放 `apps/*`，宿主与组装放 `packages/host`。
- 入口只解析输入、组装服务并委托，不写业务逻辑。
- 模块名描述具体职责；除非确实很小且通用，不建 `utils.ts` 这类宽泛的文件。
- 两个以上产品都需要、且与产品形态无关的能力进 Otto，否则留在 Kevin。

## 请求链路

1. 网页调用 `packages/host/src/api/agentRoutes.ts` 等路由模块。
2. 终端向 `packages/host/src/terminal/main.ts` 发送 NDJSON。
3. HTTP 宿主与终端宿主都通过 `packages/host/src/services/hostServices.ts` 创建共享服务。
4. 共享服务用 Otto 的 `loadSettings` 读取设置与模型配置，并创建 `AgentRunService`、`TaskService`、`JsonStateStore`
   与 MCP 连接管理。
5. 运行时发出与协议无关的事件；存储把运行与任务状态写入配置的 JSON 状态文件。
6. HTTP 层与终端层把这些事件投影成各自的响应格式。

## 扩展方式

- 新 HTTP API：在 `packages/host/src/api/` 下新增职责单一的路由模块。
- 新终端命令：`packages/host/src/terminal/main.ts` 只保留薄的解析，命令数据与行为放到对应的终端宿主模块。
- 新的通用运行时能力：在 Otto 中实现并发布新版本，再更新 `otto.lock.json`；Kevin 不复制内核代码。
- 新界面状态：终端与网页的状态留在各自应用内，除非它是共享的运行时数据。

界面规范见 [UI 规范](specs/ui-standard.md)，前端与宿主的协议见[前端方案与协议](specs/frontend-protocol.md)。
