# Kevin 开发指南

本文件给 AI 编码智能体与开发者使用，只写本仓库特有的规则。通用工程规范见 Pixeldooooog `standards/`
（智能体开发见 `standards/08-agents.md`）。用户在对话中的明确指示优先于本文件。

## 项目概览

Kevin 是开源的个人 AI 智能体产品，用于编码、研究与日常工作，提供终端与网页两种界面。智能体内核来自私有仓库
Otto 的发布包 `@pixeldooooog/otto-core`；Kevin 负责宿主、界面与产品配置。类型：`app`。阶段：发布前（0.x），
不需要向后兼容。

## 目录结构

```text
apps/terminal/     Ink 终端界面与冒烟脚本
apps/web/          Solid 网页界面（Vite）
packages/host/     Bun 宿主：HTTP 路由、终端宿主、共享服务组装
config/            不含密钥的默认配置
deploy/            Dockerfile 与 compose
scripts/otto/      按 otto.lock.json 下载 Otto 发布包；scripts/baseline/ 为历史验证脚本
scripts/check-docs 文档检查
docs/              文档，入口 docs/README.md
.agents/skills/    智能体技能（.claude/skills 链接到这里）
```

## 常用命令

```sh
make setup         # 下载 Otto 发布包、安装锁定依赖并启用提交钩子（需要能读 Otto 的 gh 账号）
make tui           # 终端界面
make web           # 构建网页并启动宿主（http://127.0.0.1:8020/ui/）
make dev           # 宿主 + Vite 开发服务器
make check         # 类型检查、测试、终端冒烟、文档检查；提交前必须通过
bun test packages/host/test/<file>.test.ts   # 只跑一个测试文件
```

## 架构边界

详见 [docs/architecture.md](docs/architecture.md)。

1. 依赖方向：`apps/* → packages/host → @pixeldooooog/otto-core`，**不得反向依赖**。
2. 内核只通过 `otto.lock.json` 固定的发布版本引入；**绝不**复制 Otto 源码、用源码链接或子模块。
3. 通用智能体能力（运行时、模型协议、工具、权限、MCP、hook、存储）在 Otto 中实现；Kevin 只做组装与产品层。
4. 入口文件保持薄：路由、终端宿主与服务组装放在职责单一的模块中。

## 工作流

按改动规模选流程（standards/08-agents.md §8.4）：

- 微小 / 小改动：先写失败测试 → 修复 → `make check` → 同步文档 → 提交。
- 新功能、跨模块改动、超过 1 小时：在 `docs/plans/` 有 plan，按“需求 → 设计 → 门禁 → 任务 → 逐阶段实施”执行；
  每次停下前更新 plan 的“进度”节。产品目标见 [产品架构](docs/plans/product-architecture.md)。
- 每批工作开始前检查当前分支、未提交文件、现有契约与相关测试；结束后运行对应检查并说明剩余的验证缺口。
- **完整交付**：用户提出需求时，默认要求把该部分完整做好——实现、前端细节、必要验证与相关规范，直到可交付。
  不以“先给第一版 / 先做 MVP / 后续再完善”为理由主动缩减需求；除非用户明确要求原型或分阶段交付。
  遇到真实阻塞时准确说明已完成、未验证与阻塞原因。

## 文档同步

文档与代码同一提交更新，描述代码当前的真实状态（standards/03-documentation.md §3.5）：

| 代码变化 | 更新 |
|---|---|
| 模块增删、依赖方向、请求链路 | `docs/architecture.md` |
| 界面、交互、视觉规则 | [UI 规范](docs/specs/ui-standard.md)、[UI 设计](docs/specs/ui-design.md) |
| 前端与宿主之间的协议 | [前端方案与协议](docs/specs/frontend-protocol.md) |
| 环境变量、配置项、执行边界 | [配置](docs/guides/configuration.md)、`.env.example` |
| 升级 Otto 版本、下载方式 | [Otto 依赖](docs/guides/otto-dependency.md)、`otto.lock.json` |
| 命令、目录、开发方式 | 本文件 + [本地开发](docs/guides/development.md)、[快速开始](docs/guides/quickstart.md) |
| 用户可感知的变化 | README 中英两份 |
| 新增、移动、归档文档 | `docs/README.md` 索引 |

阶段完成 = 代码 + 测试 + 文档。文档没同步的阶段不算完成。

## 技能路由

技能在 `.agents/skills/<name>/SKILL.md`。遇到下列情况必须使用：

| 情况 | 必须使用 |
|---|---|
| 修改了代码、配置或命令，准备提交 | `docs-sync` |
| plan 中一个阶段的任务全部完成 | `phase-closeout` |

## 编码约定

遵循 standards/05-coding.md。本仓库额外约定：

- 严格 TypeScript：外部数据当作 `unknown`，在边界校验后再收窄；不用 `any`、未检查的类型断言或静默的空对象回退。
- 文件名按具体职责命名（`modelProfiles.ts`、`agentRoutes.ts`、`sessionStore.ts`），不建 `utils.ts`、`helpers.ts`、
  `common.ts` 这类宽泛文件；目录名是稳定的领域分组。
- 变量名语义是代码质量的一部分：用表达意图的名字，避免含糊缩写和只有在上下文中才看得懂的名字。
- 区分无效配置、不支持的能力、协议错误、provider 失败、超时与用户取消；绝不把格式错误或不完整的 provider
  输出当作成功。
- 资源所有权明确：缓冲与循环有上限，释放流读取器与监听器，取消信号贯穿每个 I/O 边界。
- 不为已放弃的 Python / src-origin 名称写兼容层。

## 前端 UI 规范

- 修改 Kevin 界面前先读 [UI 规范](docs/specs/ui-standard.md)，参考尺寸见 [UI 尺寸记录](docs/research/ui-measurements.md)。
  规范适用于对话、设置、任务、运行记录、控件与各种响应式状态。
- 区分截图测量、视觉估计、Kevin 的设计决定与已验证的实现；不把估计说成 Claude 官方 CSS 值，不把未测试的状态说成已验收。

## 测试要求

- 用确定性夹具测试可观察的契约与失败路径：协议转换、工具调用与结果的对应、格式错误的输入、取消与相关上限。
- 夹具测试与真实 provider 验收分开；汇报时写明实际存在哪一级证据。
- **不得为了通过检查而删除、跳过或放宽测试。**

## 兼容性

发布前：直接实现当前契约，不写兼容层、旧格式读取或别名 API；替换实现时删除旧代码。

## 授权边界

- **直接做**：读代码、改工作区文件、运行 make 目标与测试、按功能阶段在当前分支本地提交（gitmoji 提交信息）。
- **先问**：新增依赖；升级 Otto 版本；修改公开 API 或存储格式；修改 CI、Docker 与发布配置；创建或切换分支。
- **绝不**：未经当前对话明确要求就 push、打 tag、发布；提交 `.env`、令牌或本地数据（`.kevin/`、`.otto/`、`logs/`、
  `cache/`）；把未验证的推送或真实集成说成已成功。

## 完成与汇报

状态：完成 / 部分完成 / 需要决定 / 受阻（定义见 standards/08-agents.md §8.3.6）。每次交付按以下格式汇报：

```markdown
**状态**：
**改了什么**：
**验证**：（运行的检查、结果；夹具 / 集成 / 真实验收）
**文档**：（更新了哪些；未更新的为什么不需要）
**未完成 / 风险**：
```

## 经验

<!-- 被纠正过、以后不能再犯的具体经验。每条：可执行的规则 + 例子。超过 15 条时整理。 -->
