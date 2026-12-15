# 06 · 示例应用（demos）

> 目录：[`demos/`](../demos) · 36 个示例目录 · 每个都是可独立开发、测试、部署的 Cloudflare Worker 项目

## 1. 总览

- **35 个根级示例**在 `pnpm-workspace.yaml` 中通过 `./demos/*` 纳入工作区；
- **`remote-mcp-auth0`** 是特例：目录下包含 `todos-api` 与 `mcp-auth0-oidc` 两个子项目，工作区中单独显式声明；
- 所有示例共享相同的工程约定（见第 3 节），因此可以互相复制、组合。

### 1.1 分类导航

| 分类 | 示例 |
| --- | --- |
| 基础能力 | `text-generation`、`text-generation-stream`、`image-generation`、`vision` |
| 工具调用 | `tool-calling`、`tool-calling-stream`、`tool-calling-stream-traditional` |
| 结构化输出 | `structured-output`、`structured-output-node` |
| Agentic 工作流 | `prompt-chaining`、`routing`、`parallelisation`、`orchestrator-workers`、`evaluator-optimiser`、`model-scraper` |
| Agent（Durable Object） | `agent-task-manager`、`agent-task-manager-human-in-the-loop`、`agent-scheduler` |
| MCP Server | `remote-mcp-server`、`remote-mcp-authless`、`mcp-server-bearer-auth`、`remote-mcp-server-autorag`、`remote-mcp-github-oauth`、`remote-mcp-google-oauth`、`remote-mcp-logto`、`remote-mcp-authkit`、`remote-mcp-cf-access`、`remote-mcp-server-descope-auth`、`remote-mcp-auth0`、`mcp-slack-oauth`、`mcp-stytch-b2b-okr-manager`、`mcp-stytch-consumer-todo-list` |
| MCP Client / UI | `mcp-client`、`use-mcp-inspector`、`ui-worker` |
| 多语言 | `python-workers-mcp` |

---

## 2. 示例清单

### 2.1 基础能力

| 示例 | 演示内容 | 关键文件 |
| --- | --- | --- |
| `text-generation` | 最小 `generateText` + AI binding，返回 JSON | [`src/index.ts`](../demos/text-generation/src/index.ts) |
| `text-generation-stream` | `streamText` → `toDataStreamResponse()`，注意 chunked 相关响应头 | [`src/index.ts`](../demos/text-generation-stream/src/index.ts) |
| `image-generation` | `experimental_generateImage` + `workersai.image("@cf/bytedance/stable-diffusion-xl-lightning")`，Uint8Array → base64 data URL | [`src/index.ts`](../demos/image-generation/src/index.ts) |
| `vision` | React 上传图片 → `POST /analyze` → `@cf/meta/llama-3.2-11b-vision-instruct` 描述图片 | [`src/server/index.ts`](../demos/vision/src/server/index.ts)、[`src/client/App.tsx`](../demos/vision/src/client/App.tsx) |

### 2.2 工具调用

| 示例 | 演示内容 | 关键文件 |
| --- | --- | --- |
| `tool-calling` | 通过冒烟测试验证 weather 工具调用的可靠性 | [`smoke/index.test.ts`](../demos/tool-calling/smoke/index.test.ts) |
| `tool-calling-stream` | `streamText` + `tool({...})` + `maxSteps: 5`；工具定义用 Zod；用环境变量凭证（REST 模式） | [`src/index.ts`](../demos/tool-calling-stream/src/index.ts) |
| `tool-calling-stream-traditional` | 不经过 AI SDK，直接 `env.AI.run()` 传 JSON Schema 工具并手工处理 `tool_calls`，用于对比“传统写法” | [`src/index.ts`](../demos/tool-calling-stream-traditional/src/index.ts) |

### 2.3 结构化输出

| 示例 | 演示内容 | 关键文件 |
| --- | --- | --- |
| `structured-output` | 针对本地 dev server 的冒烟测试，校验 `generateObject` 返回符合 Zod schema | [`smoke/index.test.ts`](../demos/structured-output/smoke/index.test.ts)、[`src/index.ts`](../demos/structured-output/src/index.ts) |
| `structured-output-node` | 使用 account 凭证（而非 binding）在 Node 侧验证结构化输出 | [`src/index.ts`](../demos/structured-output-node/src/index.ts) |

### 2.4 Agentic 工作流

| 示例 | 模式 | 演示内容 | 关键文件 |
| --- | --- | --- | --- |
| `prompt-chaining` | Prompt Chaining | 生成大纲 → 按标准评估 → 不满意则重写 → 输出文档 | [`src/prompt-chaining-workflow.ts`](../demos/prompt-chaining/src/prompt-chaining-workflow.ts) |
| `routing` | Routing | 先让模型判断 prompt 复杂度，再路由到不同处理路径 | [`src/routing-workflow.ts`](../demos/routing/src/routing-workflow.ts) |
| `parallelisation` | Parallelisation | 三个小模型并行分析不同视角 → 大模型聚合（`WorkflowEntrypoint` + `step.do`） | [`src/parallelisation-workflow.ts`](../demos/parallelisation/src/parallelisation-workflow.ts) |
| `orchestrator-workers` | Orchestrator-Workers | 拆分编码任务 → 并行执行子任务 → 汇总结果 | [`src/orchestrator-workers-workflow.ts`](../demos/orchestrator-workers/src/orchestrator-workers-workflow.ts) |
| `evaluator-optimiser` | Evaluator-Optimiser | 草稿 → 评估反馈 → 按需优化（大小模型分工） | [`src/evaluator-optimiser-workflow.ts`](../demos/evaluator-optimiser/src/evaluator-optimiser-workflow.ts) |
| `model-scraper` | 数据管道 | 从 GitHub 抓取模型清单 → KV 存储 → 用 OpenAI 对 prompt 做模型匹配/过滤 | [`src/index.ts`](../demos/model-scraper/src/index.ts) |

这些示例对应 Anthropic《Building Effective Agents》中的经典模式，可作为生产编排的起点。

### 2.5 Agent（Durable Object）

| 示例 | 演示内容 | 关键文件 |
| --- | --- | --- |
| `agent-task-manager` | `class TaskManagerAgent extends Agent<Env, State>`；`generateObject` 解析 add/delete/list 意图；状态持久化 | [`src/TaskManagerAgent.ts`](../demos/agent-task-manager/src/TaskManagerAgent.ts)、[`src/index.ts`](../demos/agent-task-manager/src/index.ts) |
| `agent-task-manager-human-in-the-loop` | 在上一示例基础上加入 `confirmations`，写操作需人工确认 | `src/` |
| `agent-scheduler` | 自然语言创建 `schedule` / `cron` / `delayed` 任务；`schedule()`、`cancelSchedule()`、`getSchedules()`；多个 `llm/extract-*.ts` 负责结构化抽取 | [`src/SchedulerAgent.ts`](../demos/agent-scheduler/src/SchedulerAgent.ts)、[`src/llm/`](../demos/agent-scheduler/src/llm) |

Agent 示例的典型骨架：

```ts
import { Agent } from "agents";

export class MyAgent extends Agent<Env, { items: string[] }> {
  initialState = { items: [] };

  async query(prompt: string) {
    // 1. 用 LLM 抽取意图（generateObject）
    // 2. 读写 this.state / this.setState()
    // 3. 需要时使用 this.schedule()、this.getSchedules()
  }

  onStateUpdate(state: { items: string[] }) {
    // 状态变化回调
  }
}
```

### 2.6 MCP Server

所有远程 MCP 示例都遵循同一结构：`McpAgent` 提供工具，`OAuthProvider` 把 `/sse` 暴露为受保护的 MCP 端点，`Hono` 应用负责登录/授权页面。

```ts
import { McpAgent } from "agents/mcp";
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import OAuthProvider from "@cloudflare/workers-oauth-provider";
import app from "./app";

export class MyMCP extends McpAgent {
  server = new McpServer({ name: "Demo", version: "1.0.0" });

  async init() {
    this.server.tool("add", { a: z.number(), b: z.number() }, async ({ a, b }) => ({
      content: [{ type: "text", text: String(a + b) }],
    }));
  }
}

export default new OAuthProvider({
  apiRoute: "/sse",
  apiHandler: MyMCP.mount("/sse"),
  defaultHandler: app,
  authorizeEndpoint: "/authorize",
  tokenEndpoint: "/token",
  clientRegistrationEndpoint: "/register",
});
```

| 示例 | 认证方式 | 关键差异 |
| --- | --- | --- |
| `remote-mcp-server` | 内置 OAuth Provider（演示用登录页） | 最完整的参考实现，含 `app.ts` 授权页与 `utils.ts` 渲染 |
| `remote-mcp-authless` | 无鉴权 | 最简部署，`/sse` 直接可用 |
| `mcp-server-bearer-auth` | Bearer Token | 适合服务间调用 |
| `remote-mcp-server-autorag` | OAuth + AutoRAG | 工具内部调用 `env.AI.autorag(...).aiSearch()` |
| `remote-mcp-github-oauth` | GitHub OAuth | OAuth Server + OAuth Client 双角色 |
| `remote-mcp-google-oauth` | Google OAuth | 同上，Google Identity |
| `remote-mcp-logto` | Logto OIDC | 第三方 IdP |
| `remote-mcp-authkit` | WorkOS AuthKit | 组织级权限模型 |
| `remote-mcp-cf-access` | Cloudflare Access | Access for SaaS OIDC |
| `remote-mcp-server-descope-auth` | Descope | 第三方 IdP |
| `remote-mcp-auth0` | Auth0 | 双子项目：`todos-api`（受保护 API）+ `mcp-auth0-oidc`（MCP + OIDC） |
| `mcp-slack-oauth` | Slack OAuth | 以 Slack 为真实 IdP，工具可读写频道 |
| `mcp-stytch-b2b-okr-manager` | Stytch B2B | React 静态站点 + Hono REST + KV + MCP + 多租户 |
| `mcp-stytch-consumer-todo-list` | Stytch Consumer | 同上，面向 C 端 |
| `python-workers-mcp` | 无 | Python Worker（`workers` 模块）+ FastMCP + `DurableObject`，通过 `asgi.fetch` 转发请求 |

### 2.7 MCP Client 与 UI

| 示例 | 演示内容 | 关键文件 |
| --- | --- | --- |
| `mcp-client` | `Agent` 内建 `MCPClientManager`，通过 `addMcpServer()` 连接远程 MCP；`routeAgentRequest` 路由；React 前端 | [`src/server.ts`](../demos/mcp-client/src/server.ts)、[`src/client.tsx`](../demos/mcp-client/src/client.tsx) |
| `use-mcp-inspector` | 纯前端，用 `use-mcp` React Hook 连接任意 MCP Server 并查看工具 schema | [`src/App.tsx`](../demos/use-mcp-inspector/src/App.tsx) |
| `ui-worker` | React + Vite + Worker：draft → evaluate → optimize 的聊天式 UI，后端用 `@ai-sdk/openai` | [`src/server/index.ts`](../demos/ui-worker/src/server/index.ts)、[`src/client/App.tsx`](../demos/ui-worker/src/client/App.tsx) |

---

## 3. 示例的通用工程约定

### 3.1 目录结构

```text
demos/<name>
├── src/
│   ├── index.ts            # Worker 入口（fetch handler 或 Hono app）
│   ├── types/hono.ts       # Variables 类型（部分示例）
│   └── ...
├── test/                   # 集成测试（部分示例）
├── smoke/                  # 冒烟测试（部分示例）
├── wrangler.jsonc          # Worker 配置（binding、compat date、DO/Workflow）
├── vite.config.ts          # @cloudflare/vite-plugin
├── vitest.config.ts        # 默认排除 smoke/
├── vitest.smoke.config.ts  # 冒烟专用（部分示例）
├── worker-configuration.d.ts  # wrangler types 生成
├── package.json
└── package-lock.json       # 由 aicli 生成，供非 pnpm 用户复现
```

### 3.2 标准脚本

| 脚本 | 作用 |
| --- | --- |
| `dev` | `vite`（Cloudflare 插件提供 Worker 运行时） |
| `build` | `vite build` |
| `preview` | `npm run build && vite preview` |
| `deploy` | `npm run build && wrangler deploy` |
| `cf-typegen` | `wrangler types` 生成 `worker-configuration.d.ts` |
| `test` / `test:ci` | Vitest（watch / 非 watch） |
| `lint` / `format` | Biome |
| `type-check` | `tsc --noEmit` |

### 3.3 典型 `wrangler.jsonc`

```jsonc
{
  "$schema": "../../node_modules/wrangler/config-schema.json",
  "name": "text-generation",
  "main": "src/index.ts",
  "compatibility_date": "2025-01-29",
  "compatibility_flags": ["nodejs_compat"],
  "observability": { "enabled": true },
  "ai": { "binding": "AI" }
}
```

### 3.4 五种服务形态

```mermaid
flowchart LR
    subgraph F1["1. 纯 Fetch Worker"]
        A["export default { fetch }"]
    end
    subgraph F2["2. Hono"]
        B["new Hono().post('/', ...)"]
    end
    subgraph F3["3. Agent (DO)"]
        C["class X extends Agent"]
    end
    subgraph F4["4. MCP + OAuth"]
        D["McpAgent + OAuthProvider"]
    end
    subgraph F5["5. Workflow"]
        E["class X extends WorkflowEntrypoint"]
    end
    A --> AI["AI SDK / workers-ai-provider"]
    B --> AI
    C --> AI
    D --> AI
    E --> AI
```

| 形态 | 代表示例 | 入口特征 |
| --- | --- | --- |
| 纯 Fetch | `image-generation`、`structured-output-node` | 直接 `export default { fetch: app.fetch }` 或自定义 `fetch` |
| Hono | `text-generation`、`tool-calling-stream`、`model-scraper` | `new Hono<{ Bindings: Env; Variables: Variables }>()` |
| Agent（Durable Object） | `agent-task-manager`、`agent-scheduler` | `class ... extends Agent<Env, State>` + `wrangler` 的 `durable_objects` |
| MCP + OAuth | `remote-mcp-*`、`mcp-slack-oauth` | `class ... extends McpAgent` + `new OAuthProvider(...)` |
| Workflow | `parallelisation`、`routing`、`prompt-chaining` | `class ... extends WorkflowEntrypoint` + `step.do()` |

### 3.5 凭证与环境变量

| 变量 | 使用场景 | 配置位置 |
| --- | --- | --- |
| `AI` binding | 绝大多数示例 | `wrangler.jsonc` 的 `ai.binding` |
| `CLOUDFLARE_ACCOUNT_ID` / `CLOUDFLARE_API_TOKEN` | REST 模式示例（如 `tool-calling-stream`） | `.dev.vars` / `wrangler secret` |
| `OPENAI_API_KEY` | `ui-worker`、`model-scraper`、`evaluator-optimiser` 等 | `.dev.vars` |
| `GITHUB_TOKEN` | `model-scraper` | `.dev.vars` |
| `API_KEY` | 使用 `libs/middleware` 的示例 | `.dev.vars` |

`.dev.vars` 由 `tools/create-demo` 的模板生成，已被 `.gitignore` 忽略。

> **注意**：`demos/image-generation/src/index.ts` 通过相对路径 `../../../packages/workers-ai-provider/src` 直接引用源码，而其它示例引用 npm 版 `workers-ai-provider@0.7.2`。修改 provider 行为时，只有前者会即时生效。

---

## 4. 运行与部署

```bash
# 开发
pnpm nx dev tool-calling-stream

# 测试
pnpm nx test:ci tool-calling-stream

# 冒烟（需要真实 Cloudflare 凭证）
pnpm nx test:smoke tool-calling-stream

# 类型检查 / 构建
pnpm nx type-check tool-calling-stream
pnpm nx build tool-calling-stream

# 部署（在 demo 目录内）
cd demos/tool-calling-stream && pnpm deploy
```

MCP 示例部署后通常以 `/sse` 作为连接端点，可直接粘贴到 MCP Inspector 或 Claude 等客户端中验证。

---

## 5. 如何选择起点

| 你的目标 | 推荐起点 |
| --- | --- |
| 最小可用的文本 API | `text-generation` |
| 流式输出的聊天接口 | `text-generation-stream` |
| 工具调用 + 多步执行 | `tool-calling-stream` |
| JSON 结构化抽取 | `structured-output` |
| 多步骤确定性流程 | `parallelisation`（含 `step.do` 持久化） |
| 有状态会话/定时任务 | `agent-scheduler` |
| 把服务暴露给 AI 客户端 | `remote-mcp-server`（带 OAuth）或 `remote-mcp-authless` |
| 带前端的产品原型 | `ui-worker`、`vision`、`mcp-client` |

上一篇：[共享库](./05-shared-libraries.md) · 下一篇：[Playground](./07-playground.md)
