# Kevin 文档

最后更新：2026-11-30

先读[架构](architecture.md)，再读要改动部分的规格。智能体内核的文档在 Otto 仓库。

## 规格（specs）

界面与协议契约。

- [Kevin 前端方案与协议](specs/frontend-protocol.md)
- [Kevin UI 设计文档](specs/ui-design.md)
- [Kevin 前端 UI 细节规范](specs/ui-standard.md)

## 指南（guides）

怎么安装、配置与开发。

- [配置](guides/configuration.md)
- [本地开发](guides/development.md)
- [Otto 核心依赖](guides/otto-dependency.md)
- [快速开始](guides/quickstart.md)

## 调研与证据（research）

界面考察与验证记录。

- [Claude App 界面考察与尺寸记录](research/ui-measurements.md)
- [Kevin UI 验证记录 · 2026-11-17](research/ui-validation-evidence.md)

## 计划（plans）

产品目标与实施路线（进行中）。

- [Kevin 实施规划与交付计划](plans/implementation-roadmap.md)
- [Kevin：个人长期运行 Agent 产品规划](plans/product-architecture.md)

## 决定（decisions）

当前没有。历史上的本地执行 ADR 已随内核一起归档。

## 归档（archive）

只作历史参考，内容可能与当前代码不一致。

### Kevin 早期结构

- [Features](archive/features.md)
- [Module Map](archive/module-map.md)
- [Roadmap](archive/roadmap.md)
- [Technical Design](archive/technical-design.md)
- [Python → TypeScript 迁移评估与执行方案](archive/typescript-migration-plan.md)
- [Use Cases](archive/use-cases.md)

### 内核拆分到 Otto 之前的基线、模块与 SDK 文档

- [ADR 001：本地执行与平台沙箱分离](archive/kernel-baseline/adr-001-local-execution.md)
- [Agent 系统基线设计与验收矩阵](archive/kernel-baseline/agent-system-baseline.md)
- [B0 首批实现与证据](archive/kernel-baseline/b0-evidence.md)
- [第二批：执行生命周期与工具边界](archive/kernel-baseline/b1-execution-evidence.md)
- [内核集成与本轮验收](archive/kernel-baseline/kernel-acceptance.md)
- [Kevin 智能体内核：边界与实施顺序](archive/kernel-baseline/kernel-boundaries.md)
- [CC 风格历史实现与 nxs 内核参考评估](archive/kernel-baseline/kernel-reference-assessment.md)
- [Runtime 模块说明](archive/kernel-baseline/module-runtime.md)
- [Sandbox 模块说明](archive/kernel-baseline/module-sandbox.md)
- [Tools 模块说明](archive/kernel-baseline/module-tools.md)
- [模块文档索引](archive/kernel-baseline/modules.md)
- [nexus-code 整体审查与 Kevin 借鉴边界](archive/kernel-baseline/nexus-code-review.md)
- [Kevin Agent SDK：内核模块、功能与开发计划](archive/kernel-baseline/sdk-design-prd.md)
- [当前验证范围与支持矩阵](archive/kernel-baseline/support-matrix.md)

### 早期运行时设计与计划

- [Agent Runtime Design](archive/superpowers/2026-04-24-agent-runtime-design.md)
- [Agent Runtime Implementation Plan](archive/superpowers/2026-04-24-agent-runtime.md)
- [Agent Operation Stage UI Design](archive/superpowers/2026-05-13-agent-operation-stage-ui.md)
- [Src-Origin Agent Core Parity](archive/superpowers/2026-05-20-src-origin-agent-core-parity.md)
