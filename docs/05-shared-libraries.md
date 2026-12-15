# 05 · 共享库（libs）

> 目录：[`libs/`](../libs) · 全部 `private: true`，不发布到 npm，供示例、测试与内部工具复用

| 库 | 包名 | 入口文件 | 测试 |
| --- | --- | --- | --- |
| logger | `logger` | [`libs/logger/src/logger.ts`](../libs/logger/src/logger.ts) | — |
| middleware | `middleware` | [`libs/middleware/src/auth-api-key.ts`](../libs/middleware/src/auth-api-key.ts) | — |
| utils | `utils` | [`libs/utils/src/fsm.ts`](../libs/utils/src/fsm.ts) | ✅ `fsm.test.ts` |
| test-utils | `test-utils` | [`libs/test-utils/src/DevServerTestHelper.ts`](../libs/test-utils/src/DevServerTestHelper.ts) | — |

---

## 1. logger

极简的带颜色日志封装，主要用于脚手架和 CLI 输出。

### API

```ts
import { log } from "logger";

log.success("pnpm install completed");
log.info("Updating template: demos/foo");
log.warn("lockfile missing");
log.error("pnpm install failed");
```

| 方法 | 输出流 | 颜色 | 前缀 |
| --- | --- | --- | --- |
| `success` | `console.log` | 绿 | `√` |
| `info` | `console.log` | 青 | `i` |
| `warn` | `console.warn` | 黄 | `!` |
| `error` | `console.error` | 红 | `×` |

每条日志格式为 `[ISO 时间戳] 符号 消息`，消息后可附加任意 `...args`。

### 类型

[`types.ts`](../libs/logger/src/types.ts) 定义 `Logger` 接口，四个方法签名均为 `(message: string, ...args: unknown[]) => void`。

> 注意：`package.json` 中 `main` 指向 `src/index.ts`，但目录中只有 `logger.ts` / `types.ts`。若按包名直接导入，需要先补一个 `index.ts` 再导出 `log`；仓库内其它代码目前通过相对路径引用。

---

## 2. middleware

面向 Hono 的 API Key 鉴权中间件。

```ts
import { authApiKey } from "middleware";

app.use("/api/*", authApiKey);
```

### 行为

```mermaid
flowchart TD
    A["请求进入 authApiKey"] --> B{"env.ENVIRONMENT === 'development'"}
    B -->|是| C["直接 next()"]
    B -->|否| D{"env.API_KEY 是否存在"}
    D -->|否| E["500 { error: 'API key not set' }"]
    D -->|是| F{"x-api-key 头是否匹配"}
    F -->|否| G["401 { error: 'Invalid API key' }"]
    F -->|是| H["next()"]
```

| 条件 | 结果 |
| --- | --- |
| `ENVIRONMENT === "development"` | 跳过鉴权 |
| 未配置 `API_KEY` | 500 `API key not set` |
| `x-api-key` 不匹配 | 401 `Invalid API key` |
| 匹配 | 放行 |

适用于示例中“本地免鉴权、生产强制 Key”的场景。

---

## 3. utils · 类型安全有限状态机

[`libs/utils/src/fsm.ts`](../libs/utils/src/fsm.ts) 提供一个**由配置生成**的状态机，特点是：

- 迁移方法名由 `action` 自动 camelCase 化；
- `to` 可以是字符串或（异步）函数，函数参数类型会被推断到生成的方法上；
- 支持 `from` 中的 `*` 通配（如 `parent.*`）；
- 通过命名约定自动调用 `onExitXxx` / `onEnterXxx` 钩子；
- 内部使用 Promise 队列（互斥锁）串行化迁移，避免并发状态错乱。

### 配置类型

```ts
interface TransitionConfig {
  action: string;
  from: string;                                            // 支持 "*" 通配
  to: string | ((...args: any[]) => string | Promise<string>);
}

interface FSMConfig {
  init: string;
  transitions: readonly TransitionConfig[];
  methods?: Record<string, (...args: any[]) => any>;       // 钩子/自定义方法
}
```

### 使用示例

```ts
import { generateMachine } from "utils";

const machine = generateMachine({
  init: "idle",
  transitions: [
    { action: "start", from: "idle", to: "running" },
    { action: "finish", from: "running", to: (result: string) => (result ? "done" : "failed") },
    { action: "reset", from: "*", to: "idle" },
  ],
  methods: {
    async onEnterRunning() { console.log("开始执行"); },
    async onExitRunning() { console.log("离开执行态"); },
  },
});

await machine.start();
await machine.finish("ok");
console.log(machine.state); // "done"
```

### 状态图（示例）

```mermaid
stateDiagram-v2
    [*] --> idle
    idle --> running: start
    running --> done: finish(result非空)
    running --> failed: finish(result为空)
    done --> idle: reset
    failed --> idle: reset
```

### 迁移执行流程

```mermaid
flowchart TD
    A["调用 machine.<action>(...args)"] --> B["进入 transitionLock 队列"]
    B --> C{"state 是否匹配 from（支持 glob）"}
    C -->|否| D["静默返回（不抛错）"]
    C -->|是| E["await onExit<PascalCase(from)>"]
    E --> F{"to 是函数 ?"}
    F -->|是| G["await to.apply(machine, args)"]
    F -->|否| H["newState = to"]
    G --> I{"newState 是 string ?"}
    H --> I
    I -->|否| J["抛错：did not return a valid state string"]
    I -->|是| K["machine.state = newState"]
    K --> L["await onEnter<PascalCase(newState)>"]
    L --> M["完成，释放队列"]
```

### 关键实现点

| 点 | 说明 |
| --- | --- |
| 方法名生成 | `toCamelCase`：`prd_ready_for_review` → `prdReadyForReview` |
| 钩子名生成 | `toPascalCase`；`from` 中的 `*` 会被去掉 |
| glob 支持 | 仅 `*`（匹配任意字符序列），编译为正则 `^...$` |
| 互斥 | `transitionLock = transitionLock.then(performTransition)`，并用 `.catch(() => {})` 防止一次失败断链 |
| 状态不匹配 | **静默返回**，不抛异常——调用方需自行检查 `machine.state` |
| 方法绑定 | `config.methods` 中的函数会被 `bind(machine)`，因此可使用 `this.state` |

---

## 4. test-utils · `DevServerTestHelper`

用于**集成/冒烟测试**：启动本地 dev server → 等待可访问 → 返回 URL → 测试结束关闭。

```ts
import { DevServerTestHelper } from "../../../libs/test-utils/src/DevServerTestHelper";

const helper = new DevServerTestHelper();
const url = await helper.start();   // 例：http://localhost:53211

// ...调用 fetch(url)...

helper.stop();                       // 发送 SIGTERM
```

| 方法 | 行为 |
| --- | --- |
| `start()` | `getPort()` 取空闲端口 → `spawn("npm", ["run", "dev", "--", "--port=PORT"], { shell: true, stdio: "ignore" })` → `waitOn({ resources: [url] })` → 返回 URL |
| `stop()` | 若进程存在则 `kill("SIGTERM")` |

### 注意事项

- 依赖被测项目存在 `dev` 脚本且支持 `--port` 参数；
- 输出被 `stdio: "ignore"` 丢弃，启动失败时缺少日志，排查需临时改为 `inherit`；
- `waitOn` 默认无超时上限，建议在测试中为 `beforeAll` 设置 timeout（参考 `demos/tool-calling-stream/smoke/index.test.ts` 中的 45s）。

---

## 5. 共享库的使用现状

| 库 | 被谁使用 |
| --- | --- |
| logger | `tools/create-demo`、`tools/aicli` 等 CLI |
| middleware | 需要 API Key 保护的示例 Worker |
| utils | FSM 示例/测试（`libs/utils/src/fsm.test.ts`） |
| test-utils | demos 的 `smoke/*.test.ts` |

`packages/*`（发布包）**不依赖任何 libs**，以保证对外发布时的最小依赖面。

上一篇：[ai-gateway-provider](./04-ai-gateway-provider.md) · 下一篇：[示例应用](./06-demos.md)
