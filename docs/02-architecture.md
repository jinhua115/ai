# 02 · 整体架构

## 1. 分层视图

```mermaid
flowchart TB
    subgraph App["应用层（demos / playground / 你的 Worker）"]
        direction LR
        A1["纯 Fetch Worker"]
        A2["Hono HTTP 服务"]
        A3["Agent（Durable Object）"]
        A4["McpAgent + OAuthProvider"]
        A5["WorkflowEntrypoint"]
        A6["React 前端 + Worker API"]
    end

    subgraph SDK["SDK 层（packages/*，发布到 npm）"]
        direction LR
        P1["workers-ai-provider<br/>chat / embedding / image / AutoRAG"]
        P2["ai-gateway-provider<br/>多模型聚合 + 回退"]
    end

    subgraph AISDK["AI SDK 抽象层（外部依赖）"]
        V1["LanguageModelV1 / EmbeddingModelV1 / ImageModelV1"]
        V2["generateText / streamText / generateObject / embed / generateImage"]
    end

    subgraph CF["Cloudflare 平台"]
        B1["AI Binding（env.AI）"]
        B2["Workers AI REST API"]
        B3["AI Gateway"]
        B4["AutoRAG"]
        B5["Durable Objects / KV / Workflows"]
    end

    A1 --> AISDK
    A2 --> AISDK
    A3 --> P1
    A4 --> B5
    A5 --> P1
    A6 --> P1

    AISDK --> P1
    AISDK --> P2
    V2 --> V1

    P1 -->|binding 模式| B1
    P1 -->|REST 模式| B2
    P1 -->|gateway 选项| B3
    P1 -->|AutoRAG| B4
    P2 -->|binding.run 或 fetch| B3

    A3 --> B5
    A5 --> B5
```

**要点**：

- `packages/*` 只依赖 AI SDK 的**接口**（`@ai-sdk/provider`、`@ai-sdk/provider-utils`），不依赖具体运行时。
- `ai-gateway-provider` 在 `package.json` 中声明了 `ai` 依赖（当前源码未直接 import，主要用于与上层 AI SDK 版本对齐）。
- 应用层不直接接触 Workers AI 的原始响应格式，全部由 provider 归一化为 AI SDK 类型。

---

## 2. 运行时拓扑

### 2.1 Binding 模式（Worker 内，推荐）

```mermaid
sequenceDiagram
    participant C as 客户端
    participant W as "Worker (Hono)"
    participant P as WorkersAIChatLanguageModel
    participant B as "env.AI (binding)"
    participant M as Workers AI 模型

    C->>W: POST / { prompt }
    W->>P: workersai("@cf/meta/llama-3.3-70b-instruct-fp8-fast")
    W->>P: generateText/streamText(...)
    P->>P: convertToWorkersAIChatMessages(prompt)
    P->>B: binding.run(modelId, inputs, { gateway, ...settings })
    B->>M: 推理
    M-->>B: 结果 / SSE 流
    B-->>P: 对象 / ReadableStream
    P->>P: 映射 finishReason / usage / text / toolCalls
    P-->>W: AI SDK 结果
    W-->>C: JSON 或 DataStream
```

### 2.2 REST 模式（Node / 任意 JS 运行时）

```mermaid
sequenceDiagram
    participant S as Node 脚本
    participant P as WorkersAIChatLanguageModel
    participant R as "createRun()"
    participant API as api.cloudflare.com

    S->>P: createWorkersAI({ accountId, apiKey })
    P->>R: binding.run(modelId, inputs, options)
    R->>R: 将 passthrough options 编码为 query string
    R->>API: POST /client/v4/accounts/{id}/ai/run/{model}?...
    API-->>R: { result: ... } 或 SSE body
    R->>R: returnRawResponse? / stream? / result
    R-->>P: 对象 / ReadableStream
    P-->>S: AI SDK 结果
```

> `createRun` 的返回值分派规则：`options.returnRawResponse === true` → 原始 `Response`；`inputs.stream === true` → `response.body`；否则 → `data.result`。

### 2.3 AI Gateway 模式

```mermaid
sequenceDiagram
    participant App as 应用
    participant G as AiGatewayChatLanguageModel
    participant M1 as 候选模型 1
    participant M2 as 候选模型 2
    participant GW as AI Gateway
    participant R as 真实 Provider

    App->>G: aigateway([M1, M2]) 后调用 generateText
    G->>M1: doGenerate(options)
    M1->>M1: config.fetch 被替换 → 捕获 Request 并抛内部错误
    G->>M2: doGenerate(options)
    M2->>M2: 同样捕获请求
    G->>G: 将 [{provider, endpoint, headers, query}] 组包
    G->>GW: binding.run(body) 或 POST /v1/{account}/{gateway}
    GW->>R: 按顺序尝试候选模型
    R-->>GW: 第 N 个成功
    GW-->>G: Response + 头 cf-aig-step: N
    G->>G: 把 Response 作为第 N 个模型的 config.fetch 返回值
    G->>M2: 再次 doGenerate(options) 完成解析（假设 N=2）
    M2-->>App: 标准化结果
```

---

## 3. 依赖关系图

### 3.1 workspace 包依赖

```mermaid
graph LR
    subgraph published["发布包"]
        WAP["workers-ai-provider"]
        AGP["ai-gateway-provider"]
    end

    subgraph internal["内部库（private）"]
        LOG["logger"]
        MW["middleware"]
        UT["utils (fsm)"]
        TU["test-utils"]
    end

    subgraph external["外部依赖"]
        ASP["@ai-sdk/provider"]
        ASPU["@ai-sdk/provider-utils"]
        AI["ai"]
        HONO["hono"]
        ZOD["zod"]
        AGENTS["agents"]
        MCP["@modelcontextprotocol/sdk"]
        OAuth["@cloudflare/workers-oauth-provider"]
        FES["fetch-event-stream"]
    end

    WAP --> ASP
    WAP --> ASPU
    WAP --> FES
    AGP --> ASP
    AGP --> ASPU
    AGP --> AI

    MW --> HONO
    UT --> ZOD

    demos_node["demos/*"] --> WAP
    demos_node --> AI
    demos_node --> HONO
    demos_node --> ZOD
    demos_node --> AGENTS
    demos_node --> MCP
    demos_node --> OAuth
```

> 说明：`libs/*` 目前没有被 `packages/*` 引用，主要服务于示例与测试；`packages/*` 保持零内部依赖，便于单独发布。

### 3.2 典型 demo 的依赖画像

| Demo 类型 | 依赖组合 |
| --- | --- |
| 基础文本 | `ai` + `workers-ai-provider` + `hono` |
| 工具调用 | 上述 + `zod` |
| MCP Server | `agents` + `@modelcontextprotocol/sdk` + `@cloudflare/workers-oauth-provider` + `zod` |
| MCP Client | `agents`（`agents/mcp/client`） |
| UI 应用 | React 19 + Vite + `@cloudflare/vite-plugin` + `hono` |
| Workflow | `cloudflare:workers`（`WorkflowEntrypoint`）+ `ai` + `workers-ai-provider` |

---

## 4. 核心调用链（源码级）

### 4.1 `generateText`（非流式）

1. AI SDK 调用 `WorkersAIChatLanguageModel.doGenerate(options)`。
2. `getArgs(options)` 依据 `mode.type` 生成参数：
   - `regular` → `prepareToolsAndToolChoice(mode)`
   - `object-json` → `response_format: { type: "json_schema", json_schema }`
   - `object-tool` → `tool_choice: "any"` + 单个工具
   - `object-grammar` → 抛 `UnsupportedFunctionalityError`
3. `convertToWorkersAIChatMessages(prompt)` 转消息并抽出图片。
4. `binding.run(modelId, inputs, opts)`。
5. `mapWorkersAIFinishReason` / `mapWorkersAIUsage` / `processText` / `processToolCalls` 归一化。
6. 返回 `{ finishReason, text, toolCalls, usage, rawCall, rawResponse, warnings, reasoning? }`。

### 4.2 `streamText`

1. `doStream` 同样先 `getArgs` 与消息转换。
2. **分支 A（工具 + 最后一条是 user）**：调用 `doGenerate`，再把完整结果拆成 `text-delta`、`tool-call`、`reasoning`、`finish` 事件，模拟成流（Workers AI 在该场景不会可靠地流式产出工具调用）。
3. **分支 B**：`binding.run(..., { stream: true })` → `getMappedStream(new Response(stream))`。
4. `getMappedStream` 用 `fetch-event-stream` 的 `events()` 解析 SSE，逐块 `enqueue`。

### 4.3 图像与向量

- 图像：`WorkersAIImageModel.doGenerate` → 按 `n` 并发调用 `binding.run` → 每个结果是 `ReadableStream<Uint8Array>` → 合并为 `Uint8Array`。
- 向量：`WorkersAIEmbeddingModel.doEmbed` → 校验 `maxEmbeddingsPerCall`（bge-large 1500，其余 3000）→ `binding.run(modelId, { text: values })` → 返回 `{ embeddings: response.data }`。

### 4.4 AutoRAG

`AutoRAGChatLanguageModel` 不走 `binding.run`，而是 `binding.aiSearch({ query })`；`doGenerate` 把 `messages` 拼成 `"role: content"` 文本作为 query，并把 `output.data` 映射为 AI SDK 的 `sources`。

---

## 5. 构建与产物

| 项目 | 构建命令 | 产物 |
| --- | --- | --- |
| `workers-ai-provider` | `tsup src/index.ts --dts --sourcemap --format esm --target es2020` | `dist/index.js` + `.d.ts` + sourcemap |
| `ai-gateway-provider` | `tsup src/index.ts --dts --sourcemap --format cjs,esm --target es2020` | `dist/index.js`、`dist/index.mjs` + `.d.ts` |
| demos | `vite build`（`@cloudflare/vite-plugin` 接管 Worker 打包） | `.wrangler` / `dist`，由 Wrangler 部署 |
| playground | `vite build && wrangler deploy` | SPA 静态资源 + Worker |

根 `package.json` 的 `postinstall: nx run-many --target=build --projects='packages/*'` 保证本地安装后即可直接引用构建产物。

---

## 6. 配置边界

| 配置 | 作用域 | 说明 |
| --- | --- | --- |
| `wrangler.jsonc` 的 `ai.binding` | Worker | 声明 AI binding（示例中统一命名为 `AI`） |
| `compatibility_flags: ["nodejs_compat"]` | Worker | 多数示例启用 |
| `.dev.vars`（由脚手架生成） | 本地开发 | 存放 `CLOUDFLARE_ACCOUNT_ID`、`CLOUDFLARE_API_TOKEN`、`OPENAI_API_KEY` 等 |
| `ENVIRONMENT` + `API_KEY` | `libs/middleware` | `development` 时跳过鉴权；否则校验 `x-api-key` |
| `GatewayOptions` | provider 调用层 | `skipCache`、`cacheTtl`、`cacheKey`、`metadata` 等 |

---

## 7. 架构层面的已知约束

1. **Workers AI 不支持的能力需显式降级**：`object-grammar` 模式抛错；`frequencyPenalty` / `presencePenalty` 以 warning 形式返回而不生效。
2. **图片输入仅支持 1 张**：`doGenerate` / `doStream` 中图片数量不为 0 或 1 时直接抛错。
3. **流式 finishReason 固定为 `stop`**：`getMappedStream` 未从 chunk 中推导真实结束原因。
4. **AI Gateway provider 依赖各 provider 的 `config.fetch`**：若第三方 provider 未暴露 `config.fetch`，会提示“currently not supported”。
5. **`ai-gateway-provider` 的 README 落后于实现**：README 称“仅支持非流式”，但代码中 `doStream` 已实现并有测试覆盖。
6. **`remote-mcp-auth0` 为嵌套结构**：`pnpm-workspace.yaml` 显式纳入其子目录，根级不使用统一 workspace 声明。

下一篇：[workers-ai-provider 模块详解](./03-workers-ai-provider.md)
