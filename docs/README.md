# Cloudflare AI Monorepo · Code Wiki

本 Wiki 面向需要阅读、集成或贡献本仓库的开发者，系统性地说明 **Cloudflare AI Monorepo**（`cloudflare/ai`）的整体架构、模块职责、关键类与函数、依赖关系以及运行方式。

> 所有文档基于仓库当前源码静态分析生成，版本与文件路径均以仓库实际内容为准。
> 关键包版本：`workers-ai-provider@0.7.2`、`ai-gateway-provider@0.0.11`。

---

## 1. 这个仓库是什么

该仓库是 Cloudflare 官方的 AI 生态 monorepo，核心目标是把 **Cloudflare Workers AI / AI Gateway / AutoRAG** 接入 **Vercel AI SDK**，并通过大量示例演示在 Workers 上构建 AI 应用的方式。

仓库包含六个层次：

| 层次 | 目录 | 说明 |
| --- | --- | --- |
| 可发布 npm 包 | [`packages/`](../packages) | `workers-ai-provider`、`ai-gateway-provider` |
| 内部共享库 | [`libs/`](../libs) | logger、middleware、utils（状态机）、test-utils |
| 示例应用 | [`demos/`](../demos) | 36 个示例目录（35 个根级示例 + 1 个含双子项目的 Auth0 示例），覆盖文本/工具/结构化/工作流/MCP/Agent/UI |
| 在线 Playground | [`playground/ai`](../playground/ai) | React + Workers 的 Workers AI 调试台 |
| 开发工具 | [`tools/`](../tools) | `create-demo` 脚手架、`aicli`、`readme-generator` |
| 工程化配置 | 根目录 | Nx、pnpm workspace、Biome、Changesets、GitHub Actions |

---

## 2. 文档导航

建议按以下顺序阅读：

| # | 文档 | 内容 |
| --- | --- | --- |
| 01 | [项目概览](./01-project-overview.md) | 定位、技术栈、目录清单、设计理念、版本信息 |
| 02 | [整体架构](./02-architecture.md) | 分层架构、运行时拓扑、包依赖图、核心请求链路 |
| 03 | [workers-ai-provider](./03-workers-ai-provider.md) | Workers AI 提供商：类/函数、参数映射、流式与工具调用实现 |
| 04 | [ai-gateway-provider](./04-ai-gateway-provider.md) | AI Gateway 提供商：请求捕获/回放、自动回退、请求级选项 |
| 05 | [共享库](./05-shared-libraries.md) | logger、API Key 中间件、类型安全状态机、测试辅助类 |
| 06 | [示例应用（demos）](./06-demos.md) | 36 个示例目录的分类、通用骨架、五种服务形态与代表实现 |
| 07 | [Playground](./07-playground.md) | Workers AI Playground 的前后端结构与运行方式 |
| 08 | [工具链、CI 与发布](./08-tooling-ci-release.md) | Nx/pnpm、脚手架、lockfile 校验、Actions 工作流、Changesets |
| 09 | [API 参考](./09-api-reference.md) | 所有对外导出的函数、类型、类与选项速查 |
| 10 | [测试体系](./10-testing.md) | 单元测试（msw）、集成测试、冒烟测试与编写建议 |
| 11 | [开发指南](./11-development-guide.md) | 环境准备、常用命令、环境变量、故障排查、贡献流程 |

### 按角色的阅读路径

- **只想调用 Workers AI**：01 → 03 → 09（第 1 节）→ 11
- **要做多模型 / 故障转移**：01 → 04 → 09（第 2 节）
- **要写一个 Workers AI 示例或产品**：01 → 02 → 06 → 11
- **要改 provider 源码**：03 / 04 → 10 → 08
- **要理解 MCP / Agent 示例**：02 → 06（MCP 与 Agent 章节）→ 07

---

## 3. 一分钟上手

```bash
# 1. 安装依赖（postinstall 会自动构建 packages/*）
pnpm install

# 2. 启动任意示例，例如文本生成
pnpm nx dev text-generation

# 3. 跑单个项目的测试 / 类型检查 / 构建
pnpm nx test:ci workers-ai-provider
pnpm nx type-check workers-ai-provider
pnpm nx build workers-ai-provider
```

在 Worker 中最小调用：

```ts
import { createWorkersAI } from "workers-ai-provider";
import { generateText } from "ai";

const workersai = createWorkersAI({ binding: env.AI });

const { text } = await generateText({
  model: workersai("@cf/meta/llama-3.3-70b-instruct-fp8-fast"),
  prompt: "用一句话介绍 Cloudflare Workers AI",
});
```

---

## 4. 核心概念速查

| 概念 | 含义 | 详见 |
| --- | --- | --- |
| `LanguageModelV1` / `EmbeddingModelV1` / `ImageModelV1` | Vercel AI SDK 的模型规范接口，provider 的本质是实现这些接口 | [02](./02-architecture.md) |
| Binding 模式 | 在 Worker 内通过 `env.AI` 直接调用，无需 API Key | [03](./03-workers-ai-provider.md) |
| REST 模式 | 通过 `accountId + apiKey` 调用 `api.cloudflare.com`，用于 Node 等非 Worker 环境 | [03](./03-workers-ai-provider.md) |
| AI Gateway | Cloudflare 的 AI 请求网关，提供缓存、重试、日志、多 provider 聚合 | [04](./04-ai-gateway-provider.md) |
| `cf-aig-step` | AI Gateway 响应头，标识本次请求由候选模型中的第几个完成（回退结果） | [04](./04-ai-gateway-provider.md) |
| AutoRAG | Cloudflare 的托管 RAG，通过 `env.AI.autorag(name).aiSearch()` 检索并生成 | [03](./03-workers-ai-provider.md) |
| Agent / Durable Object | Workers 上的有状态对象，示例中用于会话状态、定时任务、MCP 服务端 | [06](./06-demos.md) |
| WorkflowEntrypoint | Workers Workflows 的持久化步骤编排，示例中用于多步骤 AI 流程 | [06](./06-demos.md) |

---

## 5. 文档约定

- 代码引用使用仓库相对路径，例如 [`packages/workers-ai-provider/src/index.ts`](../packages/workers-ai-provider/src/index.ts)。
- 行号仅在需要精确定位时标注（`#Lx-Ly`），源码变动后可能偏移。
- 图表使用 Mermaid，GitHub / 多数 Markdown 预览器可直接渲染。
- 文档描述的是**当前实现事实**；当 README、注释与代码不一致时，以代码为准，并在“已知限制”中标注差异。
