# 11 · 开发指南

## 1. 环境准备

| 要求 | 版本 | 说明 |
| --- | --- | --- |
| Node.js | 20.x | CI 使用 Node 20 |
| pnpm | 10.12.4 | 根 `package.json` 的 `packageManager` 字段 |
| Cloudflare 账号 | — | 需要 Workers AI 权限 |
| Wrangler | 随依赖安装（v4） | 部署与类型生成 |

```bash
git clone git@github.com:cloudflare/ai.git
cd ai
pnpm install          # postinstall 会自动构建 packages/*
wrangler login        # 部署/生成类型前需要
```

> 首次安装后 `packages/workers-ai-provider` 与 `packages/ai-gateway-provider` 已生成 `dist/`，demos 可直接引用。

---

## 2. 常用命令

| 目的 | 命令 |
| --- | --- |
| 启动某个 demo | `pnpm nx dev text-generation` |
| 运行测试（单次） | `pnpm nx test:ci workers-ai-provider` |
| 运行测试（watch） | `pnpm nx test workers-ai-provider` |
| 冒烟测试 | `pnpm nx test:smoke tool-calling`（需凭证） |
| 类型检查 | `pnpm nx type-check <project>` |
| 构建发布包 | `pnpm nx build workers-ai-provider` |
| 构建 demo | `pnpm nx build text-generation` |
| 全仓库格式化 | `pnpm format` |
| 全仓库 lint | `pnpm lint` / `pnpm lint:fix` |
| 批量检查 | `pnpm nx run-many -t lint test:ci type-check build -p "workers-ai-provider ai-gateway-provider"` |
| 新建示例 | `pnpm create-demo my-demo` |
| 重新生成 demo lockfile | `pnpm generate-npm-lockfiles` |
| 校验 demo lockfile | `pnpm lint-npm-lockfiles` |

---

## 3. 本地运行示例

```bash
pnpm nx dev text-generation
# Vite 会输出本地地址，通常为 http://localhost:5173
```

调用文本生成：

```bash
curl -X POST http://localhost:5173 \
  -H "Content-Type: application/json" \
  -d '{"prompt":"Write a haiku about Cloudflare"}'
```

调用流式工具示例：

```bash
curl -N -X POST http://localhost:5173 \
  -H "Content-Type: application/json" \
  -d '{"prompt":"What is the weather in London?"}'
```

> 流式接口返回时设置了 `Content-Type: text/x-unknown`、`content-encoding: identity`、`transfer-encoding: chunked`，用于避免中间层缓冲；用 `curl -N` 可看到逐块输出。

---

## 4. 凭证与环境变量

### 4.1 Binding 模式（推荐）

只需在 `wrangler.jsonc` 中声明：

```jsonc
{ "ai": { "binding": "AI" } }
```

本地 `pnpm nx dev` 时由 Cloudflare Vite 插件模拟 binding，无需 API Key。

### 4.2 REST 模式

需要 `.dev.vars`（已在 `.gitignore` 中）：

```ini
CLOUDFLARE_ACCOUNT_ID=xxxxxxxx
CLOUDFLARE_API_TOKEN=xxxxxxxx
```

生产环境：

```bash
wrangler secret put CLOUDFLARE_API_TOKEN
```

### 4.3 其它变量

| 变量 | 用途 |
| --- | --- |
| `OPENAI_API_KEY` | 使用 `@ai-sdk/openai` 的示例（`ui-worker`、`model-scraper` 等） |
| `GITHUB_TOKEN` | `model-scraper` 抓取模型数据 |
| `ENVIRONMENT=development` | 跳过 `libs/middleware` 的鉴权 |
| `API_KEY` | 生产环境 API Key |

---

## 5. 新建一个示例

```bash
pnpm create-demo my-demo
```

按提示：

1. 输入路径（默认 `./demos/my-demo`）；
2. 选择是否包含客户端脚手架；
3. 勾选依赖（`workers-ai-provider` / `agents` / MCP SDK / `zod` / `ai`）。

随后脚本会执行 `pnpm install`、`pnpm nx cf-typegen my-demo`、`biome format --write`，最后输出：

```bash
pnpm nx dev my-demo
```

> 若脚本在写入依赖版本时报错，参见 [08 · 已知问题](./08-tooling-ci-release.md#23-已知问题)。

### 5.1 手工创建的最小项目

```jsonc
// wrangler.jsonc
{
  "name": "my-demo",
  "main": "src/index.ts",
  "compatibility_date": "2025-01-29",
  "compatibility_flags": ["nodejs_compat"],
  "ai": { "binding": "AI" }
}
```

```ts
// src/index.ts
import { Hono } from "hono";
import { generateText } from "ai";
import { createWorkersAI } from "workers-ai-provider";

const app = new Hono<{ Bindings: Env }>();

app.post("/", async (c) => {
  const { prompt } = await c.req.json<{ prompt: string }>();
  const workersai = createWorkersAI({ binding: c.env.AI });
  const result = await generateText({
    model: workersai("@cf/meta/llama-3.3-70b-instruct-fp8-fast"),
    prompt,
  });
  return c.json(result);
});

export default { fetch: app.fetch };
```

```ts
// vite.config.ts
import { cloudflare } from "@cloudflare/vite-plugin";
import { defineConfig } from "vite";
export default defineConfig({ plugins: [cloudflare()] });
```

```ts
// vitest.config.ts
import { defineConfig } from "vitest/config";
export default defineConfig({ test: { passWithNoTests: true } });
```

---

## 6. 修改发布包并本地验证

```bash
# 1. 修改 packages/workers-ai-provider/src/*
pnpm nx build workers-ai-provider

# 2. 让某个 demo 使用本地源码（两种方式）
#    a) 直接改 import 为相对路径（参考 demos/image-generation/src/index.ts）
#    b) 使用 pnpm link/workspace 协议
pnpm nx dev tool-calling-stream
```

发布前检查：

```bash
pnpm nx run-many -t lint test:ci type-check build -p "workers-ai-provider ai-gateway-provider"
pnpm changeset        # 若影响发布包
```

---

## 7. 部署

```bash
cd demos/text-generation
pnpm deploy            # vite build && wrangler deploy
```

MCP 示例部署后：

1. 记录 Worker URL（如 `https://xxx.workers.dev`）；
2. 在 MCP Inspector / Claude 等客户端中填入 `https://xxx.workers.dev/sse`；
3. OAuth 示例会跳转到 `/authorize` 完成授权。

---

## 8. 故障排查

| 现象 | 可能原因 | 处理 |
| --- | --- | --- |
| `env.AI` 为 undefined | `wrangler.jsonc` 缺少 `ai.binding` | 添加 `"ai": { "binding": "AI" }` 并重新 `dev` |
| `Either a binding or credentials must be provided` | 既没传 binding 也没传 accountId/apiKey | 检查 `createWorkersAI` 参数 |
| `401` / `Invalid API key` | `libs/middleware` 校验失败 | 设置正确的 `x-api-key`，或本地设 `ENVIRONMENT=development` |
| `AiGatewayDoesNotExist` | 网关名或账号错误 | 核对 `gateway` / `accountId` |
| `AiGatewayUnauthorizedError` | 网关开启鉴权但未提供有效 apiKey | 补充 `apiKey` 或改用 binding |
| `provider "xxx" is currently not supported` | 该 provider 未暴露 `config.fetch` | 参考 [04 · 支持注册表](./04-ai-gateway-provider.md#5-受支持-provider-注册表) |
| 流式响应被整体缓冲 | 缺少 chunked 响应头 | 使用 `toDataStreamResponse({ headers: {...} })` 的既有写法 |
| `Multiple images are not yet supported as input` | 一次传入多张图片 | 改为单图 |
| `object-grammar mode` 报错 | Workers AI 不支持 grammar | 改用 `generateObject`（JSON） |
| `The lockfile (pnpm-lock.yaml) was not found / modified` | pre-push 钩子校验失败 | 提交更新后的锁文件，或检查是否误改依赖 |
| `npm package lock for ... is out of date` | 改了 demo 的 `package.json` | `pnpm generate-npm-lockfiles` |
| Llama Vision 首次调用失败 | 需要先接受 Meta 条款 | 参考 `demos/vision/src/server/index.ts` 中被注释的 `agree` 调用 |
| `pnpm nx dev` 端口占用 | 端口被占用 | `pnpm nx dev <demo> -- --port=5174` 或在 Vite 配置中指定 |
| Nx 任务结果异常 | 缓存陈旧 | `pnpm nx reset` 后重试 |

---

## 9. 贡献清单

1. Fork / 拉分支；
2. 修改代码，补充或更新测试；
3. 本地跑通：

   ```bash
   pnpm format
   pnpm lint
   pnpm nx affected -t lint test:ci type-check build
   ```

4. 若影响发布包，执行 `pnpm changeset` 并描述变更；
5. 若修改了 demo 的 `package.json`，执行 `pnpm generate-npm-lockfiles`；
6. 提交 PR 到 `main`。

Husky 的 `pre-push` 会在推送前执行 `pnpm install` 并校验 `pnpm-lock.yaml` 是否被隐式修改。

---

## 10. 下一步阅读

- 想理解 provider 内部实现：[03 · workers-ai-provider](./03-workers-ai-provider.md)
- 想做多模型容灾：[04 · ai-gateway-provider](./04-ai-gateway-provider.md)
- 想找现成模板：[06 · 示例应用](./06-demos.md)
- 想知道 CI 怎么跑：[08 · 工具链、CI 与发布](./08-tooling-ci-release.md)

上一篇：[测试体系](./10-testing.md) · 返回[文档首页](./README.md)
