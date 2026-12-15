# 10 · 测试体系

## 1. 测试分层

```mermaid
flowchart TB
    L1["单元 / 协议适配测试<br/>Vitest + MSW（无需凭证）"]
    L2["集成测试<br/>本地 dev server（部分示例）"]
    L3["冒烟测试 test:smoke<br/>真实 Workers AI 凭证 + 真实模型输出"]
    L4["E2E<br/>Playwright（playground）"]

    L1 --> L2 --> L3
    L4 -.-> L3
```

| 层级 | 位置 | 目的 | 依赖真实凭证 |
| --- | --- | --- | --- |
| 单元/协议 | `packages/*/test`、`libs/utils/src/fsm.test.ts` | 验证参数映射、流解析、错误分支 | 否（MSW mock） |
| 集成 | 部分 demo 的 `test/` | 验证 Worker 行为 | 视情况 |
| 冒烟 | `demos/*/smoke` | 验证真实模型可用性与输出质量 | 是 |
| E2E | `playground/ai/tests` | 验证 UI 与 MCP 连接 | 部分 |

---

## 2. 单元 / 协议测试（packages）

### 2.1 运行方式

```bash
pnpm nx test:ci workers-ai-provider
pnpm nx test:ci ai-gateway-provider
pnpm nx test:ci utils
```

各包 `vitest.config.ts` 均设置 `passWithNoTests: true`，便于 Nx 统一调度。

### 2.2 workers-ai-provider 覆盖范围

| 测试文件 | 行数 | 覆盖点 |
| --- | --- | --- |
| [`test/text-generation.test.ts`](../packages/workers-ai-provider/test/text-generation.test.ts) | 203 | 非流式生成、passthrough 选项进入 query string、不可字符串化选项报错 |
| [`test/stream-text.test.ts`](../packages/workers-ai-provider/test/stream-text.test.ts) | 1059 | SSE 解析、工具调用分片合并、结构化输出、异常 chunk 容错 |
| [`test/embeddings.test.ts`](../packages/workers-ai-provider/test/embeddings.test.ts) | 116 | 向量生成、批量上限 |
| [`test/structured-output.test.ts`](../packages/workers-ai-provider/test/structured-output.test.ts) | 117 | `generateObject` 的 `response_format` 映射 |
| [`test/map-workersai-finish-reason.test.ts`](../packages/workers-ai-provider/test/map-workersai-finish-reason.test.ts) | 296 | finish_reason 全映射表、对象/字符串两种入参 |
| [`test/utils.test.ts`](../packages/workers-ai-provider/test/utils.test.ts) | 153 | 工具选择映射、`processText` / `processToolCalls` 等纯函数 |

### 2.3 ai-gateway-provider 覆盖范围

| 测试文件 | 覆盖点 |
| --- | --- |
| [`test/endpoint.test.ts`](../packages/ai-gateway-provider/test/endpoint.test.ts) | URL 匹配与 endpoint 转换 |
| [`test/text-generation.test.ts`](../packages/ai-gateway-provider/test/text-generation.test.ts) | REST / binding 两种通道的非流式生成 |
| [`test/stream-text.test.ts`](../packages/ai-gateway-provider/test/stream-text.test.ts) | SSE 流式拼接、字段缺失容错 |

### 2.4 MSW 使用范式

```ts
import { HttpResponse, http } from "msw";
import { setupServer } from "msw/node";
import { afterAll, afterEach, beforeAll, describe, expect, it } from "vitest";

const server = setupServer(
  http.post(
    "https://api.cloudflare.com/client/v4/accounts/test-account-id/ai/run/@cf/meta/llama-3.3-70b-instruct-fp8-fast",
    () => HttpResponse.json({ result: { response: "Hello" } }),
  ),
);

beforeAll(() => server.listen());
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
```

流式场景直接返回 `text/event-stream` 响应：

```ts
server.use(
  http.post(url, () =>
    new Response('data: {"response":"Hi"}\n\ndata: [DONE]\n\n', {
      headers: { "Content-Type": "text/event-stream", "Transfer-Encoding": "chunked" },
    }),
  ),
);
```

**优点**：测试完全离线、可断言请求细节（如 `new URL(request.url).searchParams`），适合验证 provider 的协议翻译逻辑。

---

## 3. 集成 / 冒烟测试（demos）

### 3.1 两套 Vitest 配置

| 配置 | 用途 | 特点 |
| --- | --- | --- |
| `vitest.config.ts` | 默认测试 | 排除 `**/smoke/**` |
| `vitest.smoke.config.ts` | 冒烟测试 | 只跑真实 dev server 场景 |

```ts
// demos/tool-calling-stream/vitest.config.ts
export default defineConfig({
  test: {
    passWithNoTests: true,
    exclude: [...configDefaults.exclude, "**/smoke/**"],
  },
});
```

### 3.2 `DevServerTestHelper` 驱动的冒烟测试

以 [`demos/tool-calling-stream/smoke/index.test.ts`](../demos/tool-calling-stream/smoke/index.test.ts) 为代表：

```ts
const TEST_ITERATIONS = 4;
const PASSING_THRESHOLD = 0.75;   // 4 次中至少 3 次命中关键词

beforeAll(async () => {
  serverUrl = await helper.start();
}, 45000);

test("London 应返回下雨", async () => {
  await runReliabilityTest({
    testName: "London Weather Test",
    prompt: "What is the weather in London?",
    expectedKeywords: ["rain", "raining", "rainy"],
  });
}, { timeout: 90000 });
```

设计要点：

- 大模型输出具有随机性，因此采用**多次采样 + 成功率阈值**而非单次精确断言；
- 关键词匹配使用 `toLowerCase().includes()`，容忍措辞变化；
- 每个用例单独设置较长 timeout（90s），`beforeAll` 设 45s 等待 dev server 就绪。

### 3.3 `test:smoke` 现状

| 示例 | `vitest.smoke.config.ts` | `package.json` 中 `test:smoke` 脚本 |
| --- | --- | --- |
| `tool-calling` | ✅ | ✅ |
| `structured-output` | ✅ | ✅ |
| `tool-calling-stream` | ✅ | ❌（有冒烟文件但未接线） |

[`smoke.yml`](../.github/workflows/smoke.yml) 通过 `pnpm nx run-many -t test:smoke` 运行，因此只有配置了脚本的项目会被纳入。

冒烟测试需要：

```bash
export CLOUDFLARE_ACCOUNT_ID=...
export CLOUDFLARE_API_TOKEN=...
pnpm nx test:smoke tool-calling
```

---

## 4. Playground E2E

```bash
cd playground/ai
npx playwright test
```

| 文件 | 内容 |
| --- | --- |
| [`tests/mcp-servers.spec.ts`](../playground/ai/tests/mcp-servers.spec.ts) | MCP Server 连接与工具展示流程 |
| [`tests/fixtures.ts`](../playground/ai/tests/fixtures.ts) | 测试夹具 |
| [`playwright.config.ts`](../playground/ai/playwright.config.ts) | Playwright 配置 |

Playground 未定义 `test:ci`，不参与根 Nx 的 CI 任务。

---

## 5. 测试相关的已知限制

1. **多数 demo 未真正跑在 workerd 中**：虽然 `@cloudflare/vitest-pool-workers` 出现在 devDependencies，但现有 `vitest.config.ts` 均为普通 `defineConfig`，未配置 `pool: "@cloudflare/vitest-pool-workers"`。需要模拟 Workers 全局对象（KV、DO 等）时应显式接入。
2. **`test/tsconfig.json` 占位**：部分 demo 的 `test/` 仅有 tsconfig，实际用例位于 `smoke/`。
3. **冒烟测试依赖外部模型稳定性**：模型下线或限流会导致失败，因此采用阈值策略并安排在每日定时任务中。
4. **UI 测试覆盖有限**：Playground 仅覆盖 MCP 连接主流程。

---

## 6. 新增测试的建议路径

| 改动位置 | 建议测试 |
| --- | --- |
| `workers-ai-provider/src/*` | 在 `test/` 用 MSW 覆盖正常/异常/流式三类响应 |
| `ai-gateway-provider/src/*` | 断言发往网关的 body 数组、`cf-aig-step` 回放、错误码分支 |
| `libs/utils/src/fsm.ts` | 纯函数式状态机测试（已有 `fsm.test.ts` 可参考） |
| 新增 demo | 至少提供 `smoke/index.test.ts` 或在 `test/` 中覆盖核心路由 |
| Playground UI | 在 `tests/` 增加 Playwright 用例 |

上一篇：[API 参考](./09-api-reference.md) · 下一篇：[开发指南](./11-development-guide.md)
