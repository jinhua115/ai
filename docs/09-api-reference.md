# 09 · API 参考

本页汇总仓库对外暴露的所有 API（以 `packages/*` 的 `src/index.ts` 导出为准）以及共享库的可用接口。

---

## 1. workers-ai-provider

```ts
import {
  createWorkersAI,
  createAutoRAG,
  type WorkersAISettings,
  type WorkersAI,
  type AutoRAGSettings,
  type AutoRAGProvider,
} from "workers-ai-provider";
```

> 模型类（`WorkersAIChatLanguageModel`、`WorkersAIEmbeddingModel`、`WorkersAIImageModel`、`AutoRAGChatLanguageModel`）**未从包入口导出**，只能通过工厂函数获得实例。

### 1.1 `createWorkersAI(options: WorkersAISettings): WorkersAI`

**WorkersAISettings**

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `binding` | `Ai` | 二选一 | Worker 内 AI binding；与凭证互斥 |
| `accountId` | `string` | 二选一 | Cloudflare 账号 ID；必须与 `apiKey` 同时提供 |
| `apiKey` | `string` | 二选一 | Cloudflare API Token |
| `gateway` | `GatewayOptions` | 否 | 透传给 Workers AI 的 AI Gateway 选项 |

**返回的 `WorkersAI`**

| 成员 | 签名 | 返回 |
| --- | --- | --- |
| 调用 | `(modelId: TextGenerationModels, settings?: WorkersAIChatSettings)` | `WorkersAIChatLanguageModel` |
| `chat` | 同上 | 同上 |
| `embedding` | `(modelId: EmbeddingModels, settings?: WorkersAIEmbeddingSettings)` | `WorkersAIEmbeddingModel` |
| `textEmbedding` | 同上 | 同上 |
| `textEmbeddingModel` | 同上 | 同上 |
| `image` | `(modelId: ImageGenerationModels, settings?: WorkersAIImageSettings)` | `WorkersAIImageModel` |
| `imageModel` | 同上（运行时存在，类型未声明） | 同上 |

**WorkersAIChatSettings**

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `safePrompt` | `boolean` | 是否注入安全提示（`safe_prompt` 未进入实际 inputs，当前不生效） |
| `gateway` | `GatewayOptions` | 覆盖 provider 级 gateway |
| 其他任意键 | `StringLike` (`string \| { toString(): string }`) | 透传给 `binding.run` 第三参（REST 模式下进入 query string） |

**WorkersAIEmbeddingSettings**

| 字段 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `gateway` | `GatewayOptions` | — | 同上 |
| `maxEmbeddingsPerCall` | `number` | bge-large 1500 / 其他 3000 | 单次最大向量条数 |
| `supportsParallelCalls` | `boolean` | `true` | 是否支持并行调用 |
| 其他任意键 | `StringLike` | — | 透传 |

**WorkersAIImageSettings**

| 字段 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `maxImagesPerCall` | `number` | `1` | 单次最大图片数 |

> 注意：`WorkersAIChatSettings`、`WorkersAIEmbeddingSettings`、`WorkersAIImageSettings`、`AutoRAGChatSettings` 定义在各自模块文件中，但**未从包入口 re-export**。若需引用，可通过 `Parameters<WorkersAI["chat"]>[1]` 等方式从工厂签名中提取，或直接引用源码路径。

### 1.2 `createAutoRAG(options: AutoRAGSettings): AutoRAGProvider`

| 项 | 内容 |
| --- | --- |
| 参数 | `{ binding: AutoRAG }` |
| 调用方式 | `autorag(settings?)` 或 `autorag.chat(settings?)` |
| 内置模型 | `@cf/meta/llama-3.3-70b-instruct-fp8-fast`（硬编码） |
| `AutoRAGChatSettings` | `{ safePrompt?: boolean } & Record<string, StringLike>` |

### 1.3 模型实例成员速查

| 类 | 只读属性 | 方法 |
| --- | --- | --- |
| `WorkersAIChatLanguageModel` | `specificationVersion`、`defaultObjectGenerationMode`、`modelId`、`settings`、`provider` | `doGenerate(options)`、`doStream(options)` |
| `WorkersAIEmbeddingModel` | `specificationVersion`、`modelId`、`provider`、`maxEmbeddingsPerCall`、`supportsParallelCalls` | `doEmbed({ values })` |
| `WorkersAIImageModel` | `specificationVersion`、`modelId`、`settings`、`config`、`provider`、`maxImagesPerCall` | `doGenerate({ prompt, n, size, aspectRatio, seed })` |
| `AutoRAGChatLanguageModel` | `specificationVersion`、`defaultObjectGenerationMode`、`modelId`、`settings`、`provider` | `doGenerate(options)`、`doStream(options)` |

> 这些方法通常由 AI SDK 的 `generateText` / `streamText` / `embed` / `experimental_generateImage` 间接调用。

### 1.4 AI SDK 用法对照

| 想做的事 | AI SDK 函数 | provider 方法 |
| --- | --- | --- |
| 生成文本 | `generateText` | `workersai(modelId)` |
| 流式文本 | `streamText` | `workersai(modelId)` |
| 结构化 JSON | `generateObject` / `streamObject` | `workersai(modelId)` |
| 工具调用 | `generateText` / `streamText` + `tools` | `workersai(modelId)` |
| 图像生成 | `experimental_generateImage` | `workersai.image(modelId)` |
| 文本向量 | `embed` / `embedMany` | `workersai.embedding(modelId)` |
| RAG | `generateText` / `streamText` | `autorag()` |

---

## 2. ai-gateway-provider

```ts
import {
  createAiGateway,
  parseAiGatewayOptions,
  AiGatewayChatLanguageModel,
  AiGatewayInternalFetchError,
  AiGatewayDoesNotExist,
  AiGatewayUnauthorizedError,
  type AiGateway,
  type AiGatewaySettings,
  type AiGatewayAPISettings,
  type AiGatewayBindingSettings,
  type AiGatewayOptions,
  type AiGatewayReties,
} from "ai-gateway-provider";
```

### 2.1 `createAiGateway(options: AiGatewaySettings): AiGateway`

**AiGatewayAPISettings**

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `accountId` | `string` | 是 | Cloudflare 账号 ID |
| `gateway` | `string` | 是 | AI Gateway 名称 |
| `apiKey` | `string` | 否 | 网关开启鉴权时必填 |
| `options` | `AiGatewayOptions` | 否 | 请求级选项 |

**AiGatewayBindingSettings**

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `binding` | `{ run(data: unknown): Promise<Response> }` | 是 | 通常为 `env.AI.gateway("name")` |
| `options` | `AiGatewayOptions` | 否 | 请求级选项 |

**返回的 `AiGateway`**

| 成员 | 签名 |
| --- | --- |
| 调用 | `(models: LanguageModelV1 \| LanguageModelV1[]) => LanguageModelV1` |
| `chat` | 同上 |

> 传入数组时，**顺序即回退优先级**。

### 2.2 `AiGatewayOptions`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `cacheKey` | `string` | 自定义缓存键 |
| `cacheTtl` | `number` | 缓存秒数 |
| `skipCache` | `boolean` | 跳过缓存 |
| `metadata` | `Record<string, number \| string \| boolean \| null \| bigint>` | 请求元数据 |
| `collectLog` | `boolean` | 是否收集日志 |
| `eventId` | `string` | 事件 ID |
| `requestTimeoutMs` | `number` | 请求超时（毫秒） |
| `retries` | `AiGatewayReties` | 重试策略 |

`AiGatewayReties`：`{ maxAttempts?: 1|2|3|4|5; retryDelayMs?: number; backoff?: "constant"|"linear"|"exponential" }`

### 2.3 `parseAiGatewayOptions(options): Headers`

把选项转换为 `cf-*` / `cf-aig-*` 请求头（映射表见 [04 · ai-gateway-provider](./04-ai-gateway-provider.md#44-parseaigatewayoptionsoptions-headers)）。可用于自定义发送逻辑。

### 2.4 `AiGatewayChatLanguageModel`

| 成员 | 说明 |
| --- | --- |
| `constructor(models: LanguageModelV1[], config: AiGatewaySettings)` | 直接实例化（一般用 `createAiGateway`） |
| `modelId` / `provider` | 第一个候选模型的标识；空数组抛错 |
| `processModelRequest(options, "doGenerate" \| "doStream")` | 捕获 → 聚合 → 回放 |
| `doGenerate` / `doStream` | AI SDK 接口 |

### 2.5 错误

| 类 | 触发场景 | 建议处理 |
| --- | --- | --- |
| `AiGatewayDoesNotExist` | 400 且 `error[0].code === 2001` | 检查 `gateway` 名称与账号 |
| `AiGatewayUnauthorizedError` | 401 且 `error[0].code === 2009` | 检查 `apiKey` / binding 权限 |
| `AiGatewayInternalFetchError` | 内部流程信号 | 不应捕获；捕获到说明实现异常 |

---

## 3. 共享库 API

### 3.1 logger

```ts
import { log } from "logger";

log.success(message: string, ...args: unknown[]): void;
log.info(message: string, ...args: unknown[]): void;
log.warn(message: string, ...args: unknown[]): void;
log.error(message: string, ...args: unknown[]): void;
```

### 3.2 middleware

```ts
import { authApiKey } from "middleware";

authApiKey(c: Context<{ Bindings: any; Variables: any }>, next: () => Promise<void>): Promise<void | Response>;
```

依赖环境变量：`ENVIRONMENT`、`API_KEY`；请求头：`x-api-key`。

### 3.3 utils（FSM）

```ts
import { generateMachine, type FSMConfig, type TransitionConfig, type GeneratedMachine } from "utils";

function generateMachine<T extends FSMConfig>(config: T): GeneratedMachine<T>;
```

| 类型 | 说明 |
| --- | --- |
| `TransitionConfig` | `{ action, from, to }`，`to` 可为字符串或（异步）函数 |
| `FSMConfig` | `{ init, transitions, methods? }` |
| `GeneratedMachine<T>` | `{ state: string }` + 自动生成的迁移方法 + `methods` |

### 3.4 test-utils

```ts
import { DevServerTestHelper } from "test-utils";

class DevServerTestHelper {
  start(): Promise<string>;   // 返回 serverUrl
  stop(): void;
}
```

---

## 4. 环境与绑定

| 名称 | 类型 | 提供方 | 使用者 |
| --- | --- | --- | --- |
| `AI` | `Ai` binding | `wrangler.jsonc` → `ai.binding` | 所有使用 Workers AI 的 Worker |
| `AI.gateway(name)` | AI Gateway binding | 同上 | `ai-gateway-provider` 的 binding 模式 |
| `AI.autorag(name)` | AutoRAG binding | 同上 | `createAutoRAG` |
| `AutoRAG` / `AiModels` / `GatewayOptions` | 全局类型 | `@cloudflare/workers-types` | 编译期 |
| `CLOUDFLARE_ACCOUNT_ID` | `string` | `.dev.vars` / secret | REST 模式 |
| `CLOUDFLARE_API_TOKEN` | `string` | `.dev.vars` / secret | REST 模式 |
| `OPENAI_API_KEY` | `string` | `.dev.vars` | 使用 OpenAI 的示例 |
| `ENVIRONMENT` / `API_KEY` | `string` | Worker vars | `libs/middleware` |

---

## 5. 版本兼容性

| 组件 | 版本 | 兼容说明 |
| --- | --- | --- |
| `workers-ai-provider` | 0.7.2 | 面向 AI SDK v4（`LanguageModelV1` 等 v1 规范） |
| `ai-gateway-provider` | 0.0.11 | 依赖 `ai@^4.3.16`；依赖各 provider 的 `config.fetch` 私有字段 |
| `ai` | ^4.3.16 | 上层调用 API |
| `@cloudflare/workers-types` | ^4.20250701.0 | 决定可用模型名联合类型 |

> 升级 AI SDK 到 v5（`LanguageModelV2`）需要重写两个 provider 的接口实现，属于破坏性变更。

上一篇：[工具链、CI 与发布](./08-tooling-ci-release.md) · 下一篇：[测试体系](./10-testing.md)
