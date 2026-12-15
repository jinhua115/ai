# 07 · Playground（Workers AI Playground）

> 目录：[`playground/ai`](../playground/ai) · 包名 `@cloudflare/ai-playground`（private）

## 1. 概述

一个部署在 Cloudflare 上的 Workers AI 交互式调试台，用于：

- 选择 Workers AI 模型（含 LoRA 微调模型）与参数；
- 连接远程 **MCP Server**，自动发现工具并注入到推理请求；
- 在浏览器中流式查看生成结果；
- 查看/复制等价代码片段（`ViewCodeModal`）。

生产域名：`playground.ai.cloudflare.com`（见 `wrangler.jsonc` 的 `routes`）。

---

## 2. 技术栈与结构

```text
playground/ai
├── index.html
├── src/
│   ├── main.tsx                 # React 入口
│   ├── App.tsx                  # 主界面与推理调用
│   ├── ModelSelector.tsx        # 模型选择
│   ├── FinetuneSelector.tsx     # LoRA / 微调模型选择
│   ├── McpServers.tsx           # MCP Server 管理与工具列表
│   ├── OAuthCallbackPage.tsx    # MCP OAuth 回调页
│   ├── ViewCodeModal.tsx        # 展示等价代码
│   ├── Header.tsx / Footer.tsx / Icons.tsx
│   ├── models.ts                # 模型类型定义
│   ├── models.json              # 由脚本生成的模型清单
│   ├── index.css
│   └── server/index.ts          # Worker：POST /api/inference
├── scripts/fetch-models.ts      # 生成 models.json
├── tests/                       # Playwright E2E
├── vite.config.ts               # react + tailwind + cloudflare
├── wrangler.jsonc
└── playwright.config.ts
```

| 依赖 | 用途 |
| --- | --- |
| React 19 + Vite 7 | 前端 |
| Tailwind CSS 4（`@tailwindcss/vite`） | 样式 |
| `downshift` | 可搜索下拉选择器 |
| `react-router-dom` | 路由（含 OAuth 回调） |
| `react-hotkeys-hook` | 快捷键 |
| `use-mcp` | 浏览器端连接 MCP Server |
| `@ai-sdk/react` | 流式消息消费 |
| `workers-ai-provider` | Worker 侧调用 Workers AI |
| `@modelcontextprotocol/sdk` | MCP 工具类型 |

---

## 3. 架构

```mermaid
flowchart LR
    subgraph Browser["浏览器（React SPA）"]
        UI["App.tsx"]
        MS["McpServers.tsx / use-mcp"]
        MC["ModelSelector / FinetuneSelector"]
    end

    subgraph Worker["Worker（src/server/index.ts）"]
        API["POST /api/inference"]
        P["createWorkersAI({ binding: env.AI })"]
    end

    MCP["远程 MCP Server"]
    AI["Workers AI"]

    UI -->|"POST /api/inference"| API
    MS -->|"OAuth + SSE"| MCP
    MS -->|工具 schema| UI
    API --> P
    P --> AI
    AI -->|SSE| API
    API -->|DataStream| UI
```

### 3.1 Worker 端（[`src/server/index.ts`](../playground/ai/src/server/index.ts)）

- 仅暴露一个路由：`POST /api/inference`，其它路径返回 404；
- 入口使用 `export default { fetch }`，通过 `switch` 分发；
- 请求体类型 `PostInferenceBody`：

```ts
type PostInferenceBody = {
  lora: string | null;
  messages: UIMessage[];
  model: keyof AiModels;
  max_tokens: number;
  stream: boolean;
  system_message: string;
  tools: Tool[];          // MCP 工具
};
```

- **模型白名单校验**：`models.map(m => m.name)` 不包含请求模型时直接返回 400；
- **MCP 工具转换**：把 MCP 的 `inputSchema` 用 AI SDK 的 `jsonSchema()` 包装为工具参数；
- **流式响应**：`streamText({ ..., toolCallStreaming: false })` → `toDataStreamResponse()`，并显式设置：

```ts
headers: {
  "Content-Type": "text/x-unknown",
  "content-encoding": "identity",
  "transfer-encoding": "chunked",
}
```

这些头用于确保响应以 chunked 方式透传（与 demos 中的流式示例一致）。

### 3.2 前端

- `App.tsx` 维护消息列表、选中模型、系统提示词、MCP 工具集合；
- 连接 MCP 后，工具 schema 随请求一起发送到 `/api/inference`；
- `OAuthCallbackPage.tsx` 处理 MCP Server 的 OAuth 回调；
- `models.json` 提供模型元数据（名称、任务类型、是否支持 LoRA 等）。

---

## 4. 模型清单生成

[`scripts/fetch-models.ts`](../playground/ai/scripts/fetch-models.ts) 调用 Cloudflare API 拉取模型与公开微调列表，写入 `src/models.json`。

```bash
cd playground/ai
# scripts/.env 或环境变量中提供：
# CLOUDFLARE_API_TOKEN=...
# CLOUDFLARE_ACCOUNT_ID=...
npx tsx scripts/fetch-models.ts
```

内部请求：

- `GET /client/v4/accounts/{accountId}/ai/models/search`
- `GET /client/v4/accounts/{accountId}/ai/finetunes/public`

脚本中还维护了 `loraMappings`，用于把 LoRA 模型映射到其基础模型。

---

## 5. 运行与部署

```bash
# 开发（Vite + Cloudflare 插件）
cd playground/ai && pnpm start        # 等价于 vite dev，默认 http://localhost:5173

# 构建产物 + 部署
pnpm deploy                            # 先 clean，再 vite build && wrangler deploy

# 类型检查
pnpm type-check
```

`wrangler.jsonc` 关键配置：

```jsonc
{
  "name": "workers-ai-playground",
  "main": "src/server/index.ts",
  "compatibility_date": "2025-05-08",
  "compatibility_flags": ["nodejs_compat"],
  "workers_dev": false,
  "ai": { "binding": "AI" },
  "routes": [{ "pattern": "playground.ai.cloudflare.com", "custom_domain": true }],
  "assets": { "not_found_handling": "single-page-application" }
}
```

---

## 6. 测试

[`tests/mcp-servers.spec.ts`](../playground/ai/tests/mcp-servers.spec.ts) 使用 Playwright 验证 MCP Server 连接流程，配套 [`tests/fixtures.ts`](../playground/ai/tests/fixtures.ts)。

```bash
cd playground/ai
npx playwright test
```

> Playground 的测试**不在**根 Nx 的 `test:ci` 目标中（其 `package.json` 未定义 `test:ci`），需要单独运行。

---

## 7. 与 demos 的关系

| 维度 | Playground | demos |
| --- | --- | --- |
| 定位 | 单页调试台，面向终端用户 | 教程式最小示例，面向开发者 |
| 后端 | 一个 `/api/inference` 路由 | 每个 demo 独立路由与业务逻辑 |
| 工具 | 运行时从 MCP Server 动态发现 | 代码中静态定义（Zod schema） |
| 模型 | 全量模型清单 + LoRA | 硬编码单个模型 |
| 测试 | Playwright E2E | Vitest + 冒烟 |

上一篇：[示例应用](./06-demos.md) · 下一篇：[工具链、CI 与发布](./08-tooling-ci-release.md)
