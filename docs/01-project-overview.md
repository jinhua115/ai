# 01 · 项目概览

## 1. 项目定位

`cloudflare/ai` 是一个以 **pnpm workspace + Nx** 驱动的 TypeScript monorepo，围绕一个目标构建：**让 Cloudflare 的 AI 能力以 Vercel AI SDK 的标准接口被使用**。

它同时承担三种角色：

1. **SDK 提供方**：发布 `workers-ai-provider` 与 `ai-gateway-provider` 两个 npm 包，把 Workers AI / AI Gateway 适配成 AI SDK 的模型提供商。
2. **最佳实践样本库**：`demos/` 下 36 个可独立部署的 Workers 应用，覆盖文本生成、流式输出、工具调用、结构化输出、Agentic 工作流、MCP Server/Client、OAuth、React UI 等场景。
3. **在线调试台**：`playground/ai` 提供一个可交互的 Workers AI Playground（部署于 Cloudflare 自有域名）。

---

## 2. 技术栈

| 类别 | 技术 | 用途 |
| --- | --- | --- |
| 语言 | TypeScript 5.8（ESM、`strict`、`moduleResolution: bundler`） | 全部源码 |
| AI 抽象层 | Vercel AI SDK `ai@^4.3.16` / `@ai-sdk/provider@^1.1.3` | `LanguageModelV1`、`EmbeddingModelV1`、`ImageModelV1` 规范 |
| 运行时 | Cloudflare Workers（workerd）、`@cloudflare/workers-types` | 目标部署环境 |
| Web 框架 | Hono 4 | 示例中的 HTTP 路由 |
| Schema | Zod 3 | 工具参数、结构化输出、配置校验 |
| Agent / MCP | `agents@^0.0.100`、`@modelcontextprotocol/sdk@1.13.1`、`@cloudflare/workers-oauth-provider` | 有状态 Agent、MCP 服务端/客户端、OAuth |
| 构建 | tsup（packages）、Vite 7 + `@cloudflare/vite-plugin`（demos/playground） | 打包与本地开发 |
| 测试 | Vitest 3、MSW 2、`@cloudflare/vitest-pool-workers`、Playwright（playground） | 单元/集成/E2E/冒烟 |
| 工程化 | pnpm 10.12、Nx 21.2、Biome 2、Changesets、Husky | 工作区、任务编排、格式化与 lint、版本发布、Git Hook |
| 部署 | Wrangler 4 | `wrangler deploy` |

---

## 3. 目录清单

```text
cloudflare/ai
├── packages/                     # 可发布 npm 包
│   ├── workers-ai-provider/      # Workers AI → AI SDK（chat / embedding / image / AutoRAG）
│   └── ai-gateway-provider/      # AI Gateway → AI SDK（多模型聚合与自动回退）
├── libs/                         # 内部共享库（private）
│   ├── logger/                   # 彩色日志封装
│   ├── middleware/               # Hono API Key 中间件
│   ├── utils/                    # 类型安全有限状态机
│   └── test-utils/               # 本地 Dev Server 测试辅助
├── demos/                        # 36 个示例应用（每个都是独立 Worker 项目）
├── playground/ai/                # Workers AI Playground（React + Workers）
├── tools/
│   ├── create-demo/              # 交互式示例脚手架 + EJS 模板
│   ├── aicli/                    # demos lockfile 生成/校验 CLI
│   └── readme-generator/         # 基于 Git diff 的 README 自动生成脚本
├── types/workerd.d.ts            # workerd 补充类型
├── tsconfig.base.json 等         # 多环境 TS 配置（base/browser/node/workerd）
├── nx.json                       # Nx 任务缓存配置
├── pnpm-workspace.yaml           # 工作区定义
├── biome.json                    # 统一格式化/lint 规则
├── demos.json                    # 各 demo 的 package.json 哈希（lockfile 校验用）
└── .github/workflows/            # ci / prerelease / release / smoke
```

### 3.1 两个发布包

| 包 | 版本 | 入口 | 产物 | 依赖 |
| --- | --- | --- | --- | --- |
| [`workers-ai-provider`](../packages/workers-ai-provider/package.json) | 0.7.2 | `dist/index.js`（ESM only） | `tsup src/index.ts --dts --sourcemap --format esm --target es2020` | `@ai-sdk/provider`、`@ai-sdk/provider-utils` |
| [`ai-gateway-provider`](../packages/ai-gateway-provider/package.json) | 0.0.11 | `dist/index.js` / `dist/index.mjs` | `tsup src/index.ts --dts --sourcemap --format cjs,esm` | `@ai-sdk/provider`、`@ai-sdk/provider-utils`、`ai` |

### 3.2 四个共享库（均 `private: true`）

| 库 | 包名 | 源码 | 说明 |
| --- | --- | --- | --- |
| logger | `logger` | [`libs/logger/src/logger.ts`](../libs/logger/src/logger.ts) | `log.success/info/warn/error`，带时间戳与 ANSI 颜色 |
| middleware | `middleware` | [`libs/middleware/src/auth-api-key.ts`](../libs/middleware/src/auth-api-key.ts) | Hono 中间件 `authApiKey`，开发环境放行 |
| utils | `utils` | [`libs/utils/src/fsm.ts`](../libs/utils/src/fsm.ts) | `generateMachine`：由配置生成类型安全的 FSM |
| test-utils | `test-utils` | [`libs/test-utils/src/DevServerTestHelper.ts`](../libs/test-utils/src/DevServerTestHelper.ts) | 动态端口启动本地 dev server 供集成测试使用 |

---

## 4. 核心设计理念

### 4.1 Provider 适配，而非重新发明 SDK

两个包都不实现 LLM 调用协议，而是实现 AI SDK 的模型规范接口：

```ts
class WorkersAIChatLanguageModel implements LanguageModelV1 { /* ... */ }
class WorkersAIEmbeddingModel   implements EmbeddingModelV1<string> { /* ... */ }
class WorkersAIImageModel       implements ImageModelV1 { /* ... */ }
class AiGatewayChatLanguageModel implements LanguageModelV1 { /* ... */ }
```

因此上层可以直接使用 `generateText`、`streamText`、`generateObject`、`streamObject`、`embed`、`embedMany`、`experimental_generateImage` 等 AI SDK 能力，而无需学习新的 API。

### 4.2 双凭证模式：Binding 优先，REST 兜底

`createWorkersAI` 接受互斥的两种配置：

- `{ binding: env.AI }`：Worker 内运行，零网络跳转、无 API Key；
- `{ accountId, apiKey }`：任意 JS 运行时（Node、Bun、CI）运行，内部通过 `createRun` 模拟 binding 的 `run()` 并请求 `api.cloudflare.com/client/v4/accounts/{accountId}/ai/run/{model}`。

两种模式对上层完全透明——模型类只依赖一个 `Ai` 形状的对象。

### 4.3 网关聚合与自动回退（AI Gateway）

`ai-gateway-provider` 允许传入**模型数组**。它并不自己实现重试，而是：

1. 依次“试跑”每个模型的 `doGenerate/doStream`，用拦截 `fetch` 的方式捕获将要发出的原始请求；
2. 把这些请求合并为一个数组，发给 AI Gateway；
3. 读取响应头 `cf-aig-step` 得知实际成功的是第几个候选模型；
4. 把真实响应“回放”给对应模型完成解析。

这样回退逻辑由 Cloudflare 边缘完成，客户端只负责协议转换。

### 4.4 示例即文档

每个 demo 都是完整可部署工程（`wrangler.jsonc` + `vite.config.ts` + 测试 + `package.json` 脚本），既可作为模板复制，也可通过 `pnpm nx dev <demo>` 直接体验。

### 4.5 以 Nx 为中心的任务编排

根 `package.json` 的 `postinstall` 会构建 `packages/*`；所有命令推荐以 `pnpm nx <target> <project>` 执行，以复用 Nx 的任务缓存与依赖图（`nx.json` 对 `build/lint/test/test:ci/types/type-check` 全部开启缓存）。

---

## 5. 仓库级统计（供快速定位）

| 指标 | 数值 |
| --- | --- |
| 示例目录 | 36（`demos/*`，其中 `remote-mcp-auth0` 内含 `todos-api` 与 `mcp-auth0-oidc` 两个子项目） |
| workers-ai-provider 源码 | 17 个 `.ts`，约 1.5k 行（不含测试） |
| ai-gateway-provider 源码 | 2 个 `.ts`，约 345 行 |
| 共享库 | 4 个 |
| 发布包 | 2 个 |
| CI 工作流 | 4 个（ci / prerelease / release / smoke） |

---

## 6. 相关链接

- 仓库 README：[`README.md`](../README.md)
- Workers AI Provider 使用说明：[`packages/workers-ai-provider/README.md`](../packages/workers-ai-provider/README.md)
- AI Gateway Provider 使用说明：[`packages/ai-gateway-provider/README.md`](../packages/ai-gateway-provider/README.md)
- 下一篇：[整体架构](./02-architecture.md)
