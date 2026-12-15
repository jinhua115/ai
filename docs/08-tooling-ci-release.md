# 08 · 工具链、CI 与发布

## 1. 工作区与任务编排

### 1.1 pnpm workspace

[`pnpm-workspace.yaml`](../pnpm-workspace.yaml) 定义的成员：

```yaml
packages:
  - ./libs/*
  - ./demos/*
  - ./demos/remote-mcp-auth0/*      # 特例：Auth0 示例的两个子项目
  - ./packages/*
  - ./playground/*
  - ./tools/aicli
  - "!./demos/remote-mcp-auth0"
  - "!./demos/remote-mcp-auth0/docs"
onlyBuiltDependencies:
  - esbuild
  - workerd
```

### 1.2 Nx

[`nx.json`](../nx.json) 为 `build` / `lint` / `test` / `test:ci` / `types` / `type-check` 开启**任务缓存**。

推荐从根目录执行：

```bash
pnpm nx dev <project>                    # 开发
pnpm nx build <project>                  # 构建
pnpm nx test:ci <project>                # 单次测试
pnpm nx type-check <project>             # 类型检查
pnpm nx lint <project>                   # lint
pnpm nx run-many -t lint test:ci type-check build -p "a b"   # 批量
pnpm nx affected -t lint test:ci type-check build            # 仅受影响项目
```

### 1.3 根脚本

| 脚本 | 命令 | 说明 |
| --- | --- | --- |
| `create-demo` | `tsx ./tools/create-demo/index.ts` | 新建示例脚手架 |
| `format` | `biome format --write` | 全仓库格式化 |
| `lint` | `biome lint` | 全仓库 lint |
| `lint:fix` | `biome lint --fix` | 自动修复 |
| `postinstall` | `nx run-many --target=build --projects='packages/*'` | 安装后自动构建发布包 |
| `prepare` | `husky`（CI 中跳过） | 安装 Git Hooks |
| `generate-npm-lockfiles` | `aicli generate-npm-lockfiles` | 重新生成各 demo 的 `package-lock.json` |
| `lint-npm-lockfiles` | `aicli lint-npm-lockfiles` | 校验 lockfile 是否过期（CI 使用） |

---

## 2. `tools/create-demo` · 示例脚手架

```bash
pnpm create-demo my-demo
# 或 cd 到仓库根后
pnpm tsx tools/create-demo/index.ts my-demo
```

### 2.1 交互流程

```mermaid
flowchart TD
    A["intro：Creating a new demo project"] --> B["确定项目路径（参数或输入）"]
    B --> C{"是否需要客户端脚手架？"}
    C -->|是| D["scaffolding/worker-with-client"]
    C -->|否| E["scaffolding/worker"]
    D --> F["选择依赖（workers-ai-provider / agents / MCP SDK / zod / ai）"]
    E --> F
    F --> G["复制模板并用 EJS 渲染"]
    G --> H["写入 package.json.dependencies"]
    H --> I["pnpm install --child-concurrency=10"]
    I --> J["pnpm nx cf-typegen <name>"]
    J --> K["biome format --write"]
    K --> L["输出启动命令：pnpm nx dev <name>"]
```

### 2.2 模板

```text
tools/create-demo/scaffolding/
├── worker/                 # 纯 Worker
│   ├── .dev.vars.ejs
│   ├── .gitignore
│   ├── README.md.ejs
│   ├── biome.json.ejs
│   ├── package.json.ejs
│   ├── tsconfig.json.ejs
│   ├── vite.config.ts.ejs
│   ├── vitest.config.ts.ejs
│   └── wrangler.jsonc.ejs
└── worker-with-client/     # Worker + 客户端
    └── 同结构（额外前端脚手架）
```

模板使用 **EJS**（`ejs.render(templateContent, { projectName })`），所有 `.ejs` 后缀在输出时会被去掉（[`utils.ts`](../tools/create-demo/utils.ts)）。

生成的 `wrangler.jsonc` 默认包含：

```jsonc
{
  "name": "<projectName>",
  "main": "src/index.ts",
  "compatibility_date": "2025-02-24",
  "observability": { "enabled": true },
  "ai": { "binding": "AI" }
}
```

### 2.3 已知问题

- [`index.ts`](../tools/create-demo/index.ts) 从**根 `package.json` 的 `dependencies`** 读取依赖版本并写入新项目，但当前根 `package.json` 只有 `devDependencies` 与 `pnpm` 字段。按现有代码选择依赖时会在 `rootPackageJson.dependencies[dep]` 处抛错，需要先补根 `dependencies` 或将取值来源改为 `devDependencies`。
- [`utils.ts`](../tools/create-demo/utils.ts) 的文件拷贝分支中 `destStat` 可能未初始化（目标不存在时仍访问 `destStat!.isDirectory()`），校验自定义目标路径时需注意。

---

## 3. `tools/aicli` · 示例依赖锁管理

包名 `@repo/aicli`，基于 Commander + zx + zod。

| 命令 | 作用 |
| --- | --- |
| `aicli generate-npm-lockfiles` | 遍历 `demos/*/package.json`，计算 SHA-1，与 [`demos.json`](../demos.json) 对比；变化时删除 `node_modules`/`package-lock.json`，执行 `npm install` 重新生成，最后 `pnpm install` 还原工作区依赖 |
| `aicli lint-npm-lockfiles` | 仅比对哈希，若有 demo 的 `package.json` 变化但未重新生成 lockfile，则报错并 `exit 1` |

### 3.1 哈希机制

```mermaid
flowchart LR
    A["读取 demos.json"] --> B["遍历 demos/*"]
    B --> C["hashFile(package.json) → SHA-1"]
    C --> D{"与 demos.json 中记录一致？"}
    D -->|是| E["跳过"]
    D -->|否| F["更新哈希 + 重建 npm lockfile"]
    F --> G["写回 demos.json"]
```

这套机制保证示例在**不使用 pnpm** 的用户环境中也能通过 `package-lock.json` 复现安装。

---

## 4. 其它工具

| 工具 | 路径 | 作用 |
| --- | --- | --- |
| readme-generator | [`tools/readme-generator/readme-generator.ts`](../tools/readme-generator/readme-generator.ts) | 基于 Git diff 收集变更文件，调用 OpenAI 生成/更新各项目 README（输出带 `Last updated: <sha>` 注释） |
| Husky pre-push | [`.husky/pre-push`](../.husky/pre-push) | 推送前执行 `pnpm install`，若 `pnpm-lock.yaml` 哈希变化则阻断推送 |

---

## 5. 代码规范

### 5.1 Biome

[`biome.json`](../biome.json) 统一格式化与 lint：

| 配置 | 值 |
| --- | --- |
| 缩进 | 4 空格（`indentWidth: 4`） |
| 行宽 | 100 |
| 范围 | `demos/**`、`packages/**`、`libs/**`、`playground/**`、`tools/**` |
| 忽略 | `worker-configuration.d.ts`、`types/workerd.d.ts`、`tsconfig*.json`、`wrangler.json(c)`、`package.json` |
| 关闭的规则 | `noDebugger`、`noExplicitAny`、`noConfusingVoidType`、`noNonNullAssertion` |
| 启用的风格规则 | `noInferrableTypes`、`noParameterAssign`、`useAsConstAssertion`、`useSingleVarDeclarator` 等 |

### 5.2 TypeScript

| 配置 | 用途 |
| --- | --- |
| [`tsconfig.base.json`](../tsconfig.base.json) | `strict`、`ESNext`、`moduleResolution: bundler`、`verbatimModuleSyntax`、`noUnusedLocals/Parameters` |
| `tsconfig.browser.json` | 浏览器环境 |
| `tsconfig.node.json` | Node 环境 |
| `tsconfig.workerd.json` | workerd 运行时 |
| `packages/workers-ai-provider/tsconfig.json` | 额外启用 `types: ["@cloudflare/workers-types/experimental"]`，从而获得 `Ai`、`AiModels`、`GatewayOptions` 全局类型 |
| `packages/ai-gateway-provider/tsconfig.json` | `noUncheckedIndexedAccess: true` |

---

## 6. GitHub Actions

| 工作流 | 触发 | 关键步骤 |
| --- | --- | --- |
| [`ci.yml`](../.github/workflows/ci.yml) | push `main`、所有 PR | `pnpm install --frozen-lockfile` → `pnpm lint-npm-lockfiles` → `pnpm format` + `pnpm lint` → Nx SHAs → `pnpm nx affected -t lint test:ci type-check build`；缓存 `.nx` |
| [`prerelease.yml`](../.github/workflows/prerelease.yml) | PR、push `main`（仅 cloudflare 仓库） | 构建两个包 → `pnpm dlx pkg-pr-new publish './packages/*' --bin` 生成预览包 |
| [`release.yml`](../.github/workflows/release.yml) | push `main`（仅 cloudflare 仓库） | 构建两个包 → `changesets/action`：`version: ./.github/version-and-install.sh`、`publish: pnpm changeset publish` |
| [`smoke.yml`](../.github/workflows/smoke.yml) | 每日 00:00 UTC / 手动 | `pnpm nx run-many -t test:smoke`（需要真实 Cloudflare 凭证 Secrets） |

### 6.1 CI 依赖的 Secrets

| Secret | 用途 |
| --- | --- |
| `CLOUDFLARE_ACCOUNT_ID` | REST 调用 / 冒烟测试 |
| `CLOUDFLARE_API_TOKEN` | REST 调用 / 冒烟测试 |
| `NPM_PUBLISH_TOKEN` / `NPM_TOKEN` | npm 发布 |
| `CLOUDFLARE_AI_GITHUB_TOKEN` | Changesets 创建 PR |

---

## 7. 版本与发布（Changesets）

[`.changeset/config.json`](../.changeset/config.json)：

```json
{
  "changelog": ["@changesets/changelog-github", { "repo": "cloudflare/ai" }],
  "access": "public",
  "baseBranch": "main",
  "updateInternalDependencies": "patch",
  "privatePackages": { "tag": true, "version": true }
}
```

发布流程：

1. 修改影响发布包的代码后执行 `pnpm changeset`，选择包与版本级别并填写说明；
2. 提交 changeset 文件并合并到 `main`；
3. `release.yml` 调用 `pnpm changeset version`（见 [`version-and-install.sh`](../.github/version-and-install.sh)）生成版本 PR；
4. 合并版本 PR 后执行 `pnpm changeset publish` 发布到 npm。

只有 `package.json` 中带 `version` 字段的包会被发布；demos、libs、tools 均为 `private`，不参与发布。

---

## 8. 依赖更新与安全

- `pnpm-lock.yaml` 是唯一锁文件，Husky pre-push 会阻止“安装后锁文件被隐式修改”的推送；
- 每个 demo 另有 `package-lock.json`，由 `aicli` 维护；
- `pnpm.onlyBuiltDependencies` 限制允许执行安装脚本的依赖（`esbuild`、`workerd`、`msw`、`@tailwindcss/oxide`），降低供应链风险。

上一篇：[Playground](./07-playground.md) · 下一篇：[API 参考](./09-api-reference.md)
