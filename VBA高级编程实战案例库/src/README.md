# src —— 可导入的模块骨架

本目录把案例库的代码整理成**能直接被 VBE 导入**的模块文件，避免逐个复制粘贴 40 多次。

- `.bas` → 标准模块（导入方式：VBE → 文件 → 导入文件）
- `.cls` → 类模块（同上）

## 一、当前状态：骨架

每个文件都包含：VB 工程头、依赖声明、来源章节、完整的公共接口签名。

**已完成完整实现的模块（21 个）**——核心层 + 第 5 章，导入即可用：

| 模块 | 职责 |
| --- | --- |
| `modBench.bas` | 高精度计时 |
| `modLogger.bas` + `clsLogger.cls` | 分级日志 |
| `modTrace.bas` + `modError.bas` | 调用栈 + 统一错误出口 |
| `modRangeIO.bas` + `modArray2D.bas` + `clsStringBuilder.cls` | 数据读写与数组运算 |
| `clsGuard.cls` + `modGuard.bas` | 资源守卫（自动恢复界面状态） |
| `clsConfig.cls` + `modApp.bas` | 单例配置中心 |
| `clsBuffer.cls` + `clsBufferPool.cls` | 缓冲区对象池 |
| `clsList.cls` | 可枚举集合类（唯一必须整份导入的，依赖 `Attribute` 行）|
| `clsDb.cls` | ADO 数据访问：连接工厂 / 查询 / 参数化 / 事务 |
| `clsRegex.cls` | 正则封装（提取、替换、转义） |
| `clsJsonParser.cls` + `modJson.bas` | JSON 解析与序列化 |
| `modBinary.bas` + `modCsv.bas` | 文本编码、二进制、CSV 状态机读写 |

**其余 30 个仍是骨架**：过程体内是 `' TODO 案例 X.Y`，实现代码在正文对应章节，粘贴即可编译。

需要把某一部分填成完整实现，按章告诉我即可（例如「补全第 5 章」）。

## 二、导入顺序

VBA 的模块引用是编译期解析的，**导入顺序无所谓**，但编译前必须保证「被引用的模块都存在」，否则会报「用户定义类型未定义」。

推荐按依赖从底向上导入，每导入一批就 `调试 → 编译 VBAProject` 一次：

| 批次 | 文件 | 说明 |
| --- | --- | --- |
| 1 | `modBench.bas`、`modLogger.bas` + `clsLogger.cls` | 最底层，几乎人人依赖 |
| 2 | `modTrace.bas`、`modError.bas` | 错误与调用栈 |
| 3 | `modRangeIO.bas`、`modArray2D.bas`、`clsStringBuilder.cls` | 数据处理基础 |
| 4 | `clsGuard.cls`、`modGuard.bas` | 资源守卫 |
| 5 | `clsConfig.cls`、`modApp.bas`、`clsBuffer.cls`、`clsBufferPool.cls` | 单例与池 |
| 6 | 其余按需 | 接口、数据访问、交互、工程化 |

## 三、文件清单

### 标准模块（`bas/`，25 个）

| 文件 | 章节 | 状态 |
| --- | --- | --- |
| `modBench.bas` | 1.4 | **完整** |
| `modRangeIO.bas` | 1.1 | **完整** |
| `modArray2D.bas` | 1.2 | **完整** |
| `modProcessorFactory.bas` | 2.1 | 骨架 |
| `modApp.bas` | 2.5 | **完整** |
| `modTrace.bas` | 3.1 | **完整** |
| `modError.bas` | 3.1 | **完整** |
| `modLogger.bas` | 3.2 | **完整** |
| `modGuard.bas` | 3.3 | **完整** |
| `modWin32.bas` | 4.1 | 骨架（API 声明已完整） |
| `modFileDialog.bas` | 4.2 | 骨架 |
| `modIni.bas` | 4.3 | 骨架（API 声明已完整） |
| `modRegistry.bas` | 4.3 | 骨架 |
| `modSchedulerHost.bas` | 4.4 | 骨架 |
| `modJson.bas` | 5.4 | **完整** |
| `modBinary.bas` | 5.5 | **完整** |
| `modCsv.bas` | 5.5 | **完整** |
| `modRibbon.bas` | 6.1 | 骨架 |
| `modProgress.bas` | 6.3 | 骨架 |
| `modUndo.bas` | 6.4 | 骨架 |
| `modAssert.bas` | 7.1 | 骨架 |
| `modTestRunner.bas` | 7.1 | 骨架 |
| `modTests_Array2D.bas` | 7.1 | 骨架 |
| `modVbide.bas` | 7.2 | 骨架 |
| `modPluginHost.bas` | 7.3 | 骨架 |

### 类模块（`cls/`，26 个）

| 文件 | 章节 | 状态 |
| --- | --- | --- |
| `clsStringBuilder.cls` | 1.3 | **完整** |
| `IProcessor.cls` / `CsvProcessor.cls` / `JsonProcessor.cls` | 2.1 | 骨架 |
| `clsBuffer.cls` / `clsBufferPool.cls` | 2.3 | **完整** |
| `IObserver.cls` / `clsEventBus.cls` | 2.4 | 骨架 |
| `clsConfig.cls` | 2.5 | **完整** |
| `clsList.cls` | 2.2 | **完整** |
| `clsLogger.cls` | 3.2 | **完整** |
| `clsGuard.cls` | 3.3 | **完整** |
| `clsScheduledTask.cls` / `clsScheduler.cls` | 4.4 | 骨架 |
| `clsDb.cls` | 5.1 / 5.2 | **完整** |
| `clsRegex.cls` | 5.3 | **完整** |
| `clsJsonParser.cls` | 5.4 | **完整** |
| `clsDynamicButton.cls` | 6.2 | 骨架 |
| `clsProgress.cls` | 6.3 | 骨架 |
| `clsUndoEntry.cls` / `clsUndoManager.cls` | 6.4 | 骨架 |
| `clsTestResult.cls` | 7.1 | 骨架 |
| `IPlugin.cls` / `clsPluginInfo.cls` | 7.3 | 骨架 |
| `clsHttpResponse.cls` / `clsHttpClient.cls` | 7.4 | 骨架 |

## 四、编译前必做的三件事

1. **新建 `.xlsm`，不要在 `.xlsx` 里做**——`.xlsx` 不保存 VBA 工程。
2. **信任设置**：`文件 → 选项 → 信任中心 → 信任中心设置 → 宏设置 → 勾选「信任对 VBA 工程对象模型的访问」`。案例 7.1 的测试发现和 7.2 的 VBIDE 自动化都依赖它。
3. **引用**：本骨架全部使用后期绑定（`CreateObject`），默认**不需要**添加任何引用。只有 `clsDynamicButton` 用到 MSForms，Excel 宿主自带，无需额外引用。

## 五、几个已知的「必须自己建」的东西

| 缺失项 | 说明 |
| --- | --- |
| `frmProgress` 窗体 | 案例 6.3 依赖，需手工新建：`lblMsg` / `fraBar` / `lblBar` / `btnCancel` 四个控件 + `Public Event Cancelled` |
| `frmFieldPicker` 窗体 | 案例 6.2 依赖，控件清单见正文 |
| `customUI14.xml` | 案例 6.1 依赖，需用 Custom UI Editor 或手工改 zip 注入 |
| `_Config` 工作表 | 案例 2.5 依赖，4 列：`Key / Value / Type / Scope`，建议隐藏 |

## 六、关于文件编码（重要）

本目录文件是 **UTF-8（无 BOM）**，这样在 VS Code、GitHub、记事本里都能正常显示中文。

但 VBE 的「导入文件」是按**系统 ANSI 代码页**（中文 Windows 即 GBK）读取的，直接导入会出现中文注释乱码。代码本身全为 ASCII，照样能编译运行，只有 `modFileDialog` 里几个中文默认参数（如 `"选择文件"`）会变成乱码。

三种处理方式，任选其一：

1. **导入前转码**（推荐）：用记事本打开 `.bas` → 另存为 → 编码选 `ANSI` → 再导入。
2. **导入后不管**：注释乱码不影响编译，需要时在 VBE 里手动修一下几处中文默认值。
3. **批量转码**：在 `src` 目录下执行

```bash
python3 -c "
import glob,io
for p in glob.glob('bas/*.bas')+glob.glob('cls/*.cls'):
    t=io.open(p,encoding='utf-8').read()
    io.open(p,'w',encoding='cp936',newline='\n').write(t)
"
```

> 转码后文件在 UTF-8 编辑器里会显示为乱码，属正常现象。建议先备份一份 UTF-8 版本。

## 七、骨架的编译验证

导入后执行 `调试 → 编译 VBAProject`：

- 通过：说明所有类型引用都齐全，可以开始填 TODO。
- 报「用户定义类型未定义」：说明某个 `.cls` 没导入，按第三节清单补齐。
- 报「对象模块必须实现接口成员」：说明改了 `IProcessor` / `IObserver` 的签名，但实现类没跟着改。
