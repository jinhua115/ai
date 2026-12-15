# 04 · ai-gateway-provider 模块详解

> 源码目录：[`packages/ai-gateway-provider`](../packages/ai-gateway-provider) · 版本 `0.0.11` · CJS + ESM

## 1. 模块职责

把 **Cloudflare AI Gateway** 包装成 AI SDK 的 `LanguageModelV1`，核心能力是：

- **多 provider 聚合**：一次传入多个模型（如 Anthropic + OpenAI），由 AI Gateway 负责路由；
- **自动回退**：候选模型按数组顺序作为优先级，前一个失败时网关自动尝试下一个；
- **请求级控制**：缓存、TTL、自定义 key、元数据、日志、超时、重试策略；
- **双通道**：`accountId + apiKey`（REST）或 AI Gateway binding（Worker 内）。

---

## 2. 文件结构

| 文件 | 行数 | 职责 |
| --- | --- | --- |
| [`src/index.ts`](../packages/ai-gateway-provider/src/index.ts) | 281 | 错误类型、`AiGatewayChatLanguageModel`、`createAiGateway`、`parseAiGatewayOptions` |
| [`src/providers.ts`](../packages/ai-gateway-provider/src/providers.ts) | 64 | 受支持 provider 的 URL 识别与 endpoint 转换表 |

---

## 3. 核心思路：请求捕获 + 网关聚合 + 响应回放

`AiGatewayChatLanguageModel` 并不自己构造各家的 HTTP 请求，而是**借第三方 provider 之手**生成请求，再拦截下来交给网关。

```mermaid
flowchart TD
    A["aigateway([modelA, modelB])"] --> B["AiGatewayChatLanguageModel(models, config)"]
    B --> C["processModelRequest(options, method)"]
    C --> D["遍历每个模型"]
    D --> E["替换 model.config.fetch：记录请求并抛 AiGatewayInternalFetchError"]
    E --> F["调用 model.doGenerate / doStream"]
    F --> G["收集 requests[]（url + Request + provider）"]
    G --> H["按 providers 正则匹配 → endpoint + provider name"]
    H --> I["读取 request.body → query 对象"]
    I --> J{"config 中有 binding ?"}
    J -->|是| K["binding.run(bodyArray)"]
    J -->|否| L["POST gateway.ai.cloudflare.com/v1/{accountId}/{gateway}"]
    K --> M["读取响应头 cf-aig-step"]
    L --> M
    M --> N["把响应塞回第 N 个模型的 config.fetch"]
    N --> O["再次调用该模型的 doGenerate / doStream 得到标准结果"]
```

### 3.1 第一步：拦截请求

```ts
model.config.fetch = (url, request) => {
  requests.push({ modelProvider: model.provider, request, url });
  throw new AiGatewayInternalFetchError("Stopping provider execution...");
};

try {
  await model[modelMethod](options);
} catch (e) {
  if (!(e instanceof AiGatewayInternalFetchError)) throw e;
}
```

- 抛自定义错误是为了在真正发网之前**中断** provider；
- 若某个 provider 的 `config` 不含 `fetch` 字段，则直接报“currently not supported”。

### 3.2 第二步：解析请求

对每个捕获到的 request：

1. 遍历 `providers` 表，用正则匹配 URL，取**最后一个命中**的配置；
2. `transformEndpoint(url)` 去掉各家 base URL，得到网关需要的相对 endpoint；
3. 用 `streamToObject(request.body)`（`new Response(stream).json()`）把请求体转成对象；
4. 组装 `{ endpoint, headers, provider, query }`。

### 3.3 第三步：发送到网关

| 配置 | 发送方式 |
| --- | --- |
| `{ binding }` | 给每个 body 合并 `parseAiGatewayOptions()` 生成的 headers 后调用 `binding.run(updatedBody)` |
| `{ accountId, gateway, apiKey? }` | `POST https://gateway.ai.cloudflare.com/v1/{accountId}/{gateway}`，body 为整个数组；附加 `Content-Type: application/json` 与 `cf-aig-authorization: Bearer {apiKey}` |

### 3.4 第四步：错误识别

| HTTP 状态 | 响应特征 | 抛出 |
| --- | --- | --- |
| 400 | `success === false` 且 `error[0].code === 2001` | `AiGatewayDoesNotExist("This AI gateway does not exist")` |
| 401 | `success === false` 且 `error[0].code === 2009` | `AiGatewayUnauthorizedError("Your AI Gateway has authentication active, but you didn't provide a valid apiKey")` |

其他状态交由后续模型解析阶段处理。

### 3.5 第五步：定位成功模型并回放

```ts
const step = Number.parseInt(resp.headers.get("cf-aig-step") ?? "0");
if (!this.models[step]) throw new Error("Unexpected AI Gateway Error");

this.models[step].config = {
  ...this.models[step].config,
  fetch: () => Promise.resolve(resp),
};

return this.models[step][modelMethod](options);
```

`cf-aig-step` 表示实际完成请求的候选下标，因此“回退”对客户端是透明的：最终解析仍由真实命中的那个 provider 完成。

---

## 4. 类与类型参考

### 4.1 `AiGatewayChatLanguageModel`

| 成员 | 说明 |
| --- | --- |
| `specificationVersion` | `"v1"` |
| `defaultObjectGenerationMode` | `"json"` |
| `models` | `InternalLanguageModelV1[]`（候选模型，带可选 `config.fetch`） |
| `config` | `AiGatewaySettings` |
| `modelId`（getter） | 第一个模型的 `modelId`；空数组抛错 |
| `provider`（getter） | 第一个模型的 `provider`；空数组抛错 |
| `processModelRequest(options, method)` | 核心流程（见上） |
| `doGenerate(options)` | 委托 `processModelRequest(options, "doGenerate")` |
| `doStream(options)` | 委托 `processModelRequest(options, "doStream")` |

### 4.2 错误类型

| 类 | 用途 |
| --- | --- |
| `AiGatewayInternalFetchError` | 内部信号，用于中断 provider 执行；不应暴露给调用方 |
| `AiGatewayDoesNotExist` | 网关不存在（400 / code 2001） |
| `AiGatewayUnauthorizedError` | 网关开启了鉴权但未提供有效 apiKey（401 / code 2009） |

### 4.3 配置类型

```ts
type AiGatewayReties = {           // 注意：源码中拼写为 Reties
  maxAttempts?: 1 | 2 | 3 | 4 | 5;
  retryDelayMs?: number;
  backoff?: "constant" | "linear" | "exponential";
};

type AiGatewayOptions = {
  cacheKey?: string;
  cacheTtl?: number;
  skipCache?: boolean;
  metadata?: Record<string, number | string | boolean | null | bigint>;
  collectLog?: boolean;
  eventId?: string;
  requestTimeoutMs?: number;
  retries?: AiGatewayReties;
};

type AiGatewayAPISettings = { gateway: string; accountId: string; apiKey?: string; options?: AiGatewayOptions };
type AiGatewayBindingSettings = { binding: { run(data: unknown): Promise<Response> }; options?: AiGatewayOptions };
type AiGatewaySettings = AiGatewayAPISettings | AiGatewayBindingSettings;
```

### 4.4 `parseAiGatewayOptions(options): Headers`

把请求级选项转成 AI Gateway 识别的请求头：

| 选项 | Header | 取值 |
| --- | --- | --- |
| `skipCache: true` | `cf-skip-cache` | `"true"` |
| `cacheTtl` | `cf-cache-ttl` | 数字字符串 |
| `metadata` | `cf-aig-metadata` | `JSON.stringify(metadata)` |
| `cacheKey` | `cf-aig-cache-key` | 原值 |
| `collectLog` | `cf-aig-collect-log` | `"true"` / `"false"`（`undefined` 时不下发） |
| `eventId` | `cf-aig-event-id` | 原值 |
| `requestTimeoutMs` | `cf-aig-request-timeout` | 数字字符串 |
| `retries.maxAttempts` | `cf-aig-max-attempts` | 数字字符串 |
| `retries.retryDelayMs` | `cf-aig-retry-delay` | 数字字符串 |
| `retries.backoff` | `cf-aig-backoff` | `constant` / `linear` / `exponential` |

---

## 5. 受支持 provider 注册表

[`src/providers.ts`](../packages/ai-gateway-provider/src/providers.ts) 定义了 URL → 网关 endpoint 的转换规则：

| name | 匹配 URL 前缀 | endpoint 转换 |
| --- | --- | --- |
| `openai` | `https://api.openai.com/` | 去掉前缀 |
| `deepseek` | `https://api.deepseek.com/` | 去掉前缀 |
| `anthropic` | `https://api.anthropic.com/` | 去掉前缀 |
| `google-ai-studio` | `https://generativelanguage.googleapis.com/` | 去掉前缀 |
| `grok` | `https://api.x.ai/` | 去掉前缀 |
| `mistral` | `https://api.mistral.ai/` | 去掉前缀 |
| `perplexity-ai` | `https://api.perplexity.ai/` | 去掉前缀 |
| `replicate` | `https://api.replicate.com/` | 去掉前缀 |
| `groq` | `https://api.groq.com/openai/v1/` | 去掉前缀 |
| `azure-openai` | `https://{resource}.openai.azure.com/openai/deployments/{deployment}/{rest}` | 转换为 `{resource}/{deployment}/{rest}`（命名捕获组） |

> 新增 provider：在数组中追加 `{ name, regex, transformEndpoint }` 即可；同时需确认该 provider 的 AI SDK 实现暴露了 `config.fetch`。

---

## 6. 使用方式

### 6.1 API Key 模式

```ts
import { createAiGateway } from "ai-gateway-provider";
import { createOpenAI } from "@ai-sdk/openai";
import { createAnthropic } from "@ai-sdk/anthropic";

const aigateway = createAiGateway({
  accountId: "my-account-id",
  gateway: "my-gateway",
  apiKey: "my-cloudflare-api-key",
  options: { skipCache: true },
});

const model = aigateway([
  createAnthropic({ apiKey: "..." })("claude-3-5-haiku-20241022"),
  createOpenAI({ apiKey: "..." })("gpt-4o-mini"),
]);
```

### 6.2 Binding 模式

```ts
const aigateway = createAiGateway({
  binding: env.AI.gateway("my-gateway"),
  options: { cacheTtl: 3600 },
});
```

### 6.3 请求级选项

```ts
createAiGateway({
  binding: env.AI.gateway("my-gateway"),
  options: {
    cacheKey: "my-custom-key",
    cacheTtl: 3600,
    metadata: { userId: "user123", requestType: "recipe" },
    retries: { maxAttempts: 3, retryDelayMs: 1000, backoff: "exponential" },
  },
});
```

### 6.4 流式

```ts
const result = streamText({ model: aigateway([openai("gpt-4o-mini")]), prompt: "..." });
for await (const chunk of result.textStream) process.stdout.write(chunk);
```

`doStream` 走的是同一条捕获/回放流程，网关返回的 SSE 响应会被原样回放给命中的模型解析。

---

## 7. 已知限制与注意事项

1. **依赖第三方 provider 的 `config.fetch`**：这是非公开约定，AI SDK provider 升级后可能失效；不支持时直接抛错。
2. **模型实例被就地修改**：`processModelRequest` 会覆盖 `model.config.fetch`，同一模型实例被多个网关/并发请求复用时存在竞态风险，建议专用实例。
3. **Binding 模式下 provider 请求头可能丢失**：`{ ...(obj.headers ?? {}) }` 对 `Headers` 实例做对象展开得到空对象；网关选项头通过 `headers.entries()` 另行合并，但 provider 自身设置的 `Authorization` 等头未必保留。
4. **`modelId` / `provider` 取第一个模型**：仅用于标识，不代表实际命中的模型；真实命中信息在 `cf-aig-step`。
5. **README 与实现不一致**：README 写“仅支持非流式”，但 `doStream` 已实现且有 `stream-text.test.ts` 覆盖。
6. **类型拼写**：导出类型名为 `AiGatewayReties`（非 `Retries`），属于既有 API，重命名会破坏兼容性。
7. **`azure-openai` 的 endpoint 形式**与其他 provider 不同（`resource/deployment/rest`），排查问题时需注意。

---

## 8. 测试覆盖

| 测试文件 | 覆盖点 |
| --- | --- |
| [`test/endpoint.test.ts`](../packages/ai-gateway-provider/test/endpoint.test.ts) | endpoint 转换与 provider 匹配 |
| [`test/text-generation.test.ts`](../packages/ai-gateway-provider/test/text-generation.test.ts) | 非流式生成、binding 与 REST 两种通道 |
| [`test/stream-text.test.ts`](../packages/ai-gateway-provider/test/stream-text.test.ts) | 流式 SSE 拼接、缺失 `response` 字段的容错、binding 流 |

测试使用 **MSW** 拦截 `https://gateway.ai.cloudflare.com/...`，因此无需真实凭证即可运行。

上一篇：[workers-ai-provider](./03-workers-ai-provider.md) · 下一篇：[共享库](./05-shared-libraries.md)
