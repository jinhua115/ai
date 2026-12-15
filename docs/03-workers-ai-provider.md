# 03 · workers-ai-provider 模块详解

> 源码目录：[`packages/workers-ai-provider`](../packages/workers-ai-provider) · 版本 `0.7.2` · ESM only

## 1. 模块职责

把 **Cloudflare Workers AI**（以及 AutoRAG）适配为 **Vercel AI SDK** 的模型提供商。对外提供两个工厂函数：

- `createWorkersAI(options)`：文本生成 / 向量 / 图像
- `createAutoRAG(options)`：基于 AutoRAG 的检索增强生成

它不封装 HTTP 协议本身（那是 AI SDK 的事），只负责：
1. 把 AI SDK 的 prompt / 参数翻译成 Workers AI 的输入；
2. 支持 binding 与 REST 两种调用通道；
3. 把 Workers AI 的响应（含 SSE）翻译回 AI SDK 的类型。

---

## 2. 文件结构与职责

| 文件 | 行数 | 职责 |
| --- | --- | --- |
| [`src/index.ts`](../packages/workers-ai-provider/src/index.ts) | 179 | 公共入口：`createWorkersAI`、`createAutoRAG`、配置类型 |
| [`src/workersai-chat-language-model.ts`](../packages/workers-ai-provider/src/workersai-chat-language-model.ts) | 281 | `WorkersAIChatLanguageModel`：`LanguageModelV1` 实现 |
| [`src/workers-ai-embedding-model.ts`](../packages/workers-ai-provider/src/workers-ai-embedding-model.ts) | 89 | `WorkersAIEmbeddingModel`：`EmbeddingModelV1<string>` 实现 |
| [`src/workersai-image-model.ts`](../packages/workers-ai-provider/src/workersai-image-model.ts) | 114 | `WorkersAIImageModel`：`ImageModelV1` 实现 |
| [`src/autorag-chat-language-model.ts`](../packages/workers-ai-provider/src/autorag-chat-language-model.ts) | 171 | `AutoRAGChatLanguageModel`：基于 `aiSearch` 的 RAG 模型 |
| [`src/convert-to-workersai-chat-messages.ts`](../packages/workers-ai-provider/src/convert-to-workersai-chat-messages.ts) | 133 | AI SDK prompt → Workers AI messages，并抽取图片 |
| [`src/map-workersai-finish-reason.ts`](../packages/workers-ai-provider/src/map-workersai-finish-reason.ts) | 47 | finish_reason 归一化 |
| [`src/map-workersai-usage.ts`](../packages/workers-ai-provider/src/map-workersai-usage.ts) | 15 | token 用量归一化 |
| [`src/streaming.ts`](../packages/workers-ai-provider/src/streaming.ts) | 62 | `getMappedStream`：SSE → `LanguageModelV1StreamPart` |
| [`src/utils.ts`](../packages/workers-ai-provider/src/utils.ts) | 287 | `createRun`（REST 模拟）、工具调用/文本处理等 |
| [`src/workersai-models.ts`](../packages/workers-ai-provider/src/workersai-models.ts) | 19 | 由 `AiModels` 推导模型名联合类型 |
| [`src/workersai-chat-settings.ts`](../packages/workers-ai-provider/src/workersai-chat-settings.ts) | 19 | `WorkersAIChatSettings` |
| [`src/autorag-chat-settings.ts`](../packages/workers-ai-provider/src/autorag-chat-settings.ts) | 14 | `AutoRAGChatSettings` |
| [`src/workersai-chat-prompt.ts`](../packages/workers-ai-provider/src/workersai-chat-prompt.ts) | 33 | Workers AI 消息结构 |
| [`src/workersai-error.ts`](../packages/workers-ai-provider/src/workersai-error.ts) | 15 | 基于 zod 的 JSON 错误响应处理器 |
| [`src/workersai-image-config.ts`](../packages/workers-ai-provider/src/workersai-image-config.ts) | 5 | 图像模型配置类型 |
| [`src/workersai-image-settings.ts`](../packages/workers-ai-provider/src/workersai-image-settings.ts) | 3 | 图像模型设置类型 |

---

## 3. 公共 API（`src/index.ts`）

### 3.1 `createWorkersAI(options: WorkersAISettings): WorkersAI`

```ts
// 模式一：Worker 内 binding
const workersai = createWorkersAI({ binding: env.AI });

// 模式二：任意 JS 运行时 + 凭证
const workersai = createWorkersAI({
  accountId: process.env.CLOUDFLARE_ACCOUNT_ID!,
  apiKey: process.env.CLOUDFLARE_API_KEY!,
  gateway: { id: "my-gateway" }, // 可选
});
```

内部流程：

```mermaid
flowchart TD
    A["createWorkersAI(options)"] --> B{"options.binding ?"}
    B -->|是| C["binding = options.binding"]
    B -->|否| D["binding = { run: createRun({accountId, apiKey}) }"]
    C --> E["构造 createChatModel / createImageModel / createEmbeddingModel"]
    D --> E
    E --> F["返回可调用 provider 函数"]
    F --> G["provider(modelId, settings) → chat"]
    F --> H["provider.chat / embedding / textEmbedding / textEmbeddingModel / image"]
```

关键点：

- 返回的 `provider` 是**函数对象**，既能 `workersai(modelId)`，也能 `workersai.chat(modelId)`。
- 若用 `new` 调用会抛错：`The WorkersAI model function cannot be called with the new keyword.`
- `options.gateway` 会被透传给每个模型实例；模型调用时 `settings.gateway` 可覆盖它（`this.config.gateway ?? gateway`）。

### 3.2 `createAutoRAG(options: AutoRAGSettings): AutoRAGProvider`

```ts
const autorag = createAutoRAG({ binding: env.AI.autorag("my-rag") });
const result = await streamText({ model: autorag(), prompt: "..." });
```

- `AutoRAGSettings = { binding: AutoRAG }`。
- 模型名被硬编码为 `@cf/meta/llama-3.3-70b-instruct-fp8-fast`（见 `createAutoRAG` 内部）。
- provider 可调用：`autorag(settings?)` 或 `autorag.chat(settings?)`。

### 3.3 导出的类型

| 类型 | 说明 |
| --- | --- |
| `WorkersAISettings` | 互斥联合：`{ binding }` 或 `{ accountId, apiKey }`，并可附加 `gateway?: GatewayOptions` |
| `WorkersAI` | provider 接口：可调用签名 + `chat` / `embedding` / `textEmbedding` / `textEmbeddingModel` / `image` |
| `AutoRAGSettings` | `{ binding: AutoRAG }` |
| `AutoRAGProvider` | 可调用签名 + `chat` |

> 注意：`provider.imageModel` 在实现中被赋值，但**未声明在 `WorkersAI` 接口上**，TypeScript 中不可见。

---

## 4. 类参考

### 4.1 `WorkersAIChatLanguageModel`

实现 `LanguageModelV1`。

| 成员 | 类型 | 说明 |
| --- | --- | --- |
| `specificationVersion` | `"v1"` | 固定 |
| `defaultObjectGenerationMode` | `"json"` | 结构化输出默认走 JSON |
| `modelId` | `TextGenerationModels` | 模型名（类型受 `AiModels` 约束） |
| `settings` | `WorkersAIChatSettings` | 模型级设置 |
| `provider`（getter） | `string` | 固定为 `"workersai.chat"` |

**私有方法 `getArgs(options)`**：根据 `mode.type` 生成请求参数与 warnings。

| `mode.type` | 生成的参数 | 备注 |
| --- | --- | --- |
| `regular` | `baseArgs + prepareToolsAndToolChoice(mode)` | 常规对话 / 工具调用 |
| `object-json` | `baseArgs + response_format: { type: "json_schema", json_schema }`，`tools: undefined` | `generateObject` |
| `object-tool` | `baseArgs + tool_choice: "any" + tools: [mode.tool]` | 工具模式的结构化输出 |
| `object-grammar` | 抛出 `UnsupportedFunctionalityError` | Workers AI 不支持 |

`baseArgs` 包含：`max_tokens`、`model`、`random_seed`、`safe_prompt`、`temperature`、`top_p`。

**`doGenerate(options)` 实际发送给 `binding.run` 的输入：**

```ts
{
  max_tokens, messages, temperature, tools, top_p,
  ...(imagePart ? { image: Array.from(imagePart.image) } : {}),
  response_format,
}
```

第三个参数为 `{ gateway, ...passthroughOptions }`（`gateway` 与 `safePrompt` 被从 settings 中剔除）。

返回值：

```ts
{
  finishReason, rawCall: { rawPrompt, rawSettings }, rawResponse: { body },
  text, toolCalls, reasoning, usage, warnings,
}
```

**`doStream(options)` 的两条路径：**

| 条件 | 行为 |
| --- | --- |
| `args.tools?.length && lastMessageWasUser(messages)` | 先 `doGenerate`，再把结果手工拆成 `text-delta` / `tool-call` / `reasoning` / `finish` 事件（不支持真实流式工具调用） |
| 其他 | `binding.run(..., { stream: true })` → `getMappedStream(new Response(stream))` |

### 4.2 `WorkersAIEmbeddingModel`

实现 `EmbeddingModelV1<string>`。

| 成员 | 说明 |
| --- | --- |
| `specificationVersion` | `"v1"` |
| `modelId` | `EmbeddingModels` |
| `provider`（getter） | `"workersai.embedding"` |
| `maxEmbeddingsPerCall`（getter） | 默认：`@cf/baai/bge-large-en-v1.5` 为 1500，其余 3000；可被 settings 覆盖 |
| `supportsParallelCalls`（getter） | 默认 `true`；可覆盖 |
| `doEmbed({ values })` | 超限抛 `TooManyEmbeddingValuesForCallError`；否则 `binding.run(modelId, { text: values }, opts)`，返回 `{ embeddings: response.data }` |

### 4.3 `WorkersAIImageModel`

实现 `ImageModelV1`。

| 成员 | 说明 |
| --- | --- |
| `specificationVersion` | `"v1"` |
| `maxImagesPerCall`（getter） | 默认 1，可被 settings 覆盖 |
| `provider`（getter） | `"workersai.image"` |
| `doGenerate({ prompt, n, size, aspectRatio, seed })` | 解析 `size` 为 `width`/`height`；`aspectRatio` 仅产生 warning；按 `n` 并发 `binding.run`；把 `ReadableStream<Uint8Array>` 合并为 `Uint8Array` |

### 4.4 `AutoRAGChatLanguageModel`

实现 `LanguageModelV1`，但数据来源是 `AutoRAG.aiSearch`。

| 方法 | 行为 |
| --- | --- |
| `getArgs(options)` | 与 chat 类似，但把 `messages` 直接用 `convertToWorkersAIChatMessages(prompt)` 的返回值填充 |
| `doGenerate(options)` | 把消息拼成 `"role: content"` 文本作为 `query` 调 `binding.aiSearch({ query })`；返回 `text: output.response`，`sources` 由 `output.data` 映射（`id=file_id`、`url=filename`、`providerMetadata.attributes.score`） |
| `doStream(options)` | `binding.aiSearch({ query, stream: true })` → `getMappedStream(response)` |

---

## 5. 函数参考

### 5.1 `utils.ts`

| 函数 | 签名要点 | 说明 |
| --- | --- | --- |
| `createRun(config)` | `{ accountId, apiKey } → AiRun` | 用 REST API 模拟 `Ai.run`。将 `options` 中除 `gateway/prefix/extraHeaders/returnRawResponse` 外的键值 `toString()` 后拼进 query string；非可字符串化值抛错。返回 `Response` / `ReadableStream` / `data.result` |
| `prepareToolsAndToolChoice(mode)` | `regular` 模式 → `{ tool_choice, tools }` | `required` → `"any"`；`tool` → 过滤出指定工具并强制 `"any"`；空数组 → `undefined` |
| `lastMessageWasUser(messages)` | `boolean` | 判断最后一条消息角色 |
| `mergePartialToolCalls(partialCalls)` | 内部 | 按 `index` 合并流式工具调用分片 |
| `processToolCall(toolCall)` | → `LanguageModelV1FunctionToolCall` | 兼容 OpenAI 风格 `{function,id}` 与 `{name,arguments}` |
| `processToolCalls(output)` | → 工具调用数组 | 支持 `output.tool_calls` 与 `output.choices[0].message.tool_calls` |
| `processPartialToolCalls(partialToolCalls)` | 合并 + 标准化 | 流式收尾时使用 |
| `processText(output)` | → `string \| undefined` | 优先 `choices[0].message.content`；否则 `output.response`（对象会被 `JSON.stringify`） |

`AiRun` 接口通过重载表达三种返回类型：`returnRawResponse` → `Response`；`stream: true` → `ReadableStream`；否则 → `postProcessedOutputs`。

### 5.2 `convert-to-workersai-chat-messages.ts`

`convertToWorkersAIChatMessages(prompt)` → `{ messages, images }`。

| prompt role | 转换规则 |
| --- | --- |
| `system` | `{ role: "system", content }` |
| `user` | 文本 part 拼接；`image` part 中的 `Uint8Array` 被抽出到 `images`，正文不保留图片占位 |
| `assistant` | 文本 / reasoning 拼接为 `content`；`tool-call` part 转换为 `tool_calls[]`（`id` 固定为 `"null"`） |
| `tool` | 每个结果转为 `{ role: "tool", name, content: JSON.stringify(result) }` |

### 5.3 `streaming.ts` — `getMappedStream(response)`

流程：

1. `events(response)` 逐条读取 SSE；
2. 跳过空 data，遇到 `[DONE]` 结束；
3. `chunk.usage` → 更新 usage；`chunk.tool_calls` → 累积分片；
4. `chunk.response` 或 `chunk.choices[0].delta.content` → `text-delta`；
5. `chunk.choices[0].delta.reasoning_content` → `reasoning`；
6. 结束时输出合并后的 `tool-call` 事件；
7. 最后 `finish` 事件，`finishReason` **固定为 `"stop"`**。

### 5.4 映射函数

`mapWorkersAIFinishReason(input)` 支持传入字符串、`null`/`undefined`，或整个响应对象（自动从 `choices[0].finish_reason` 或 `finish_reason` 提取）。

| Workers AI | AI SDK |
| --- | --- |
| `stop` | `stop` |
| `length` / `model_length` | `length` |
| `tool_calls` | `tool-calls` |
| `error` | `error` |
| `other` | `other` |
| `unknown` | `unknown` |
| 其他 / 缺失 | `stop`（向后兼容） |

`mapWorkersAIUsage(output)` → `{ promptTokens, completionTokens }`，缺失时均为 0。

### 5.5 模型名类型推导

`workersai-models.ts` 通过条件类型从全局 `AiModels` 派生出三个联合类型：

```ts
type value2key<T, V> = { [K in keyof T]: T[K] extends V ? K : never }[keyof T];

export type TextGenerationModels = Exclude<value2key<AiModels, BaseAiTextGeneration>,
                                         value2key<AiModels, BaseAiTextToImage>>;
export type ImageGenerationModels = value2key<AiModels, BaseAiTextToImage>;
export type EmbeddingModels = value2key<AiModels, BaseAiTextEmbeddings>;
```

因此模型名在编译期即可校验；新增模型依赖 `@cloudflare/workers-types` 的更新。

---

## 6. AI SDK → Workers AI 参数映射

| AI SDK 入参 | Workers AI 字段 | 是否生效 |
| --- | --- | --- |
| `maxTokens` | `max_tokens` | 是 |
| `temperature` | `temperature` | 是 |
| `topP` | `top_p` | 是 |
| `mode.tools` / `toolChoice` | `tools` / `tool_choice` | 是（见 `prepareToolsAndToolChoice`） |
| `mode` (`object-json`) | `response_format` | 是 |
| 消息中的 `image` | `image: number[]` | 是（仅 1 张） |
| `frequencyPenalty` | — | 否，仅 warning |
| `presencePenalty` | — | 否，仅 warning |
| `seed` | `random_seed`（构造了但未发送） | **当前未生效** |
| `settings.safePrompt` | `safe_prompt`（构造了但未发送） | **当前未生效**（`doGenerate` 中从透传选项剔除，`doStream` 中会作为透传选项转发） |
| `settings` 其余键 | `binding.run` 第三参 → REST 模式下变成 query 参数 | 是 |

---

## 7. 能力支持矩阵

| 能力 | 支持 | 入口 |
| --- | --- | --- |
| 文本生成（非流式） | ✅ | `workersai(modelId)` + `generateText` |
| 文本生成（流式） | ✅ | `streamText` |
| 工具调用（非流式） | ✅ | `regular` 模式 |
| 工具调用（流式） | ⚠️ 模拟 | 检测到 tools + user 时退化为“非流式 + 拆事件” |
| 结构化输出（JSON） | ✅ | `generateObject` |
| 结构化输出（grammar） | ❌ | 抛 `UnsupportedFunctionalityError` |
| 多模态输入（图片） | ⚠️ 单图 | `content: [{ type: "image" }]` |
| 图像生成 | ✅ | `workersai.image(...)` + `experimental_generateImage` |
| 文本向量 | ✅ | `workersai.embedding(...)` + `embed/embedMany` |
| 推理内容（reasoning） | ⚠️ 透传 | `reasoning_content` / `output.choices[0].message.reasoning_content` |
| AutoRAG | ✅ | `createAutoRAG` |
| AI Gateway 选项 | ✅ | `gateway` 字段透传 |

---

## 8. 关键实现细节与坑位

1. **工具调用的流式降级**：Workers AI 在“带工具且最后一条是用户消息”时无法可靠流式返回工具调用，因此实现选择先非流式生成再模拟流，避免 AI SDK 侧解析失败。
2. **`providers` 与 `gateway` 的优先级**：模型级 `settings.gateway` 优先于 provider 级 `options.gateway`。
3. **REST 模式的 query 编码**：`createRun` 会把除保留键外的所有 options 拼成 query string，因此像 `aBool: true` 会变成 `aBool=true`；对象值会经 `toString()` 变成 `[object Object]`，应避免。
4. **错误处理**：`workersAIFailedResponseHandler` 使用 zod 校验 `{ code, message, object: "error", param, type }` 结构；目前未被模型类直接引用，可作为自定义错误处理的基础。
5. **AutoRAG 的 `rawPrompt` 形态**：`getArgs` 中 `messages` 被赋值为 `{ messages, images }` 对象，导致 `rawCall.rawPrompt` 不是消息数组，属于待修正的小问题。
6. **`specificationVersion` 固定为 `v1`**：与 AI SDK v4 的 provider 规范绑定，升级 AI SDK 大版本时需要同步迁移。

---

## 9. 扩展指南

**新增一个模态模型**（例如重排序）：

1. 在 `src/` 新建 `workersai-rerank-model.ts`，实现对应 AI SDK 接口（若 AI SDK 无接口，则定义自定义类）。
2. 在 `index.ts` 的 `WorkersAI` 接口中添加工厂方法，并在 `createWorkersAI` 中挂到 `provider` 上。
3. 复用 `createRun` / binding 的 `run`，保持双模式一致。
4. 在 `test/` 下用 `msw` 模拟 REST 响应补测试。

**新增一个 Workers AI 模型名**：通常无需改代码——`TextGenerationModels` 由 `@cloudflare/workers-types` 的 `AiModels` 自动派生，升级类型包即可。

下一篇：[ai-gateway-provider 模块详解](./04-ai-gateway-provider.md)
