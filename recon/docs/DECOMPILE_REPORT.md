# DECOMPILE_REPORT — DesktopHeart 整工程级反编译尝试

生成：2026-12-18（decompile-harvester）｜状态：**partial**（元数据/签名/全量索引 100% 拿到；托管方法体 IL 0% 恢复；Ghidra 批量脚本就绪未运行）

## 1. 结论摘要

| 目标 | 结果 | 证据 |
|---|---|---|
| IL2CPP 元数据解析（v31.1 / Unity 6000.0.67f1） | **成功** | 16,612 类型 / 144,127 方法 / 93,267 字段 / 28,647 属性；130,932 个有代码方法槽（去重 103,515 个 code RVA）/ 13,195 no-body |
| Cpp2IL 整工程 DLL（`dll_il_recovery`） | **成功产出** 77 个 DLL（9.88MB），**但方法体全部是 `throw null;` 桩** | 用 ilspycmd 8.2.0.7535 抽查 `CharacterExpressionController`（60 个体全 throw null、0 IL 指令）、`CharacterTouchController`（26/26）、`ConversationController`（75/75）；IL 恢复=0 |
| Cpp2IL Diffable C# | **成功产出** 10,477 个 .cs（22.75MB），签名/字段/特性齐全，**无方法体** | `recon\decompiled\cpp2il_cs\DiffableCs\Assembly-CSharp\DesktopCompanionMvp\DesktopCompanionFeatureUIController.cs`（123,556 字节，纯声明） |
| Cpp2IL ISIL | **成功产出** 13,085 个 .txt（450.94MB），**逐方法 x86 汇编**（非伪代码） | `cpp2il_isil\IsilDump\Assembly-CSharp\DesktopCompanionMvp\DesktopCompanionFeatureUIController.txt` 单文件 8.03MB，含 `Disassembly:` 块 |
| Il2CppDumper v6.7.46（net6） | **成功**：`dump.cs` 27,923,728B、`il2cpp.h` 36,111,800B、`script.json` 62,508,130B、`stringliteral.json` 3,374,522B、`DummyDll\` 78 个 DLL（30,154,240B） | 进程末尾 `Console.ReadKey` 在重定向下抛异常（退出码 -532462766），属于收尾交互，产物已完整落盘 |
| 全量方法索引 | **成功** | `recon\decompiled\METHOD_INDEX.md`（68KB）、`METHOD_INDEX_classes.csv`（1.42MB，16,612 行）、`METHOD_INDEX_stats.json` |
| Ghidra 批处理 | 脚本与 how-to 就绪，**未启动冷导入**（按时间上限要求） | `ghidra_batch_howto.md`、`batch_decompile.ps1`、`make_ghidra_worklist.py`、`DecompileSelected.java`；plan 模式实测 5 类→124 个去重函数地址 |

**“重建项目源码”判定**：拿到的是一座**完整的类/成员/签名/RVA 地图 + 逐方法原生汇编**，而不是可编译的 C# 方法体。Cpp2IL 的 dummy DLL 可被 ILSpy 完整反编译出类型结构，但每个方法 `throw null;`，所以不能作为“源码基线”直接改逻辑；行为等价须走 **Ghidra 反编译（脚本已备）或继续用 `ai_emotion\reconstructed` 的手工等价实现**。全量 C# 等价重写的工作量估计见 `METHOD_INDEX.md` 第 6 节（约 27–47 人周；主干闭环 8–12 人周）。

## 2. 各工具尝试明细

### 2.1 Cpp2IL

- 版本选择：GitHub `releases/latest` 只返回 2022.0.7（旧，不支持 v31）；改为取 **2022.1.0-pre-release.21**（2026-02-22，支持 Unity 6000 元数据 v31）。下载：`recon\tools\decompile\bin\Cpp2IL.exe`（15,137,811B，SHA256 `663FB432433B4371FD1EE0EBC321A8FFF2A9AAC5AC4230C843F9E03DDEE4E04C`）。首次直连超时，用户提供代理 `127.0.0.1:7897` 后成功。
- 命令行：`Cpp2IL.exe --game-path <游戏目录> --exe-name "DesktopHeart_(DLsite)" --output-as <fmt> --output-to <dir> --verbose`。
  - `--exe-name` 要**不带 `.exe`**（第一次带 `.exe` 时 Cpp2IL 拼成 `.exe.exe` 报 “Invalid game-path or exe-name”）。
- 检测：Unity `6000.0.67f1`、metadata `31.1`；CodeRegistration VA `0x18294F2F0`（拒绝了 9953 类型的错误候选 `0x18294F2E0`），77 个 codegen 模块，Assembly-CSharp 26,564 个方法指针；总运行约 9–20 秒/格式，内存未受限（未开 low-memory）。
- 三种输出（都在 `recon\decompiled\` 下）：

| 输出 | 目录 | 文件数 | 体积 | 内容 |
|---|---|---:|---:|---|
| `dll_il_recovery` | `cpp2il_dll_il\` | 77 DLL | 9.88MB | 元数据重建的托管程序集：类型/字段/属性/特性完整；`Assembly-CSharp.dll` 2.26MB；方法体为 `throw null;` 桩 |
| `diffable-cs` | `cpp2il_cs\` | 10,477 .cs | 22.75MB | 与 DLL 等价的纯声明 C#，按 namespace 分目录 |
| `isil` | `cpp2il_isil\` | 13,085 .txt | 450.94MB | 逐方法原生 x86 汇编（`Type:` / `Method:` / `Disassembly:` 分段） |

- 日志：`recon\tools\decompile\cpp2il_*.log`（dll_il / diffable-cs / isil / help）。日志显示 `Filling method bodies (in parallel)...66.3ms`，与“无 IL 体”的抽查一致——Cpp2IL 对 Unity 6000 新指令序列没有产出可回写 IL。
- 附带：`ilspycmd 8.2.0.7535` 装在 `recon\tools\decompile\bin\ilspy\`（net6 兼容；最新 ilspycmd 需要 net8/net9，net6 工具安装报错，指定 8.2.0.7535 成功）。

### 2.2 Il2CppDumper（选做，已完成）

`Il2CppDumper.exe <GameAssembly.dll> <global-metadata.dat> <outdir>`（net6 包 v6.7.46，`DOTNET_ROOT=H:\tools\dotnet6`）。输出目录 `recon\decompiled\il2cppdumper\`，日志 `recon\tools\decompile\il2cppdumper.log`。`dump.cs` 27.9MB，含 RVA 偏移注释与完整签名；`DummyDll\Assembly-CSharp.dll` 6.77MB 同样是无体桩。`script.json` 可作为 Ghidra/IDA 脚本的符号与 RVA 来源（62.5MB）。

### 2.3 METHOD_INDEX（由 evidence JSON 生成，脚本可重跑）

生成器：`recon\tools\decompile\make_method_index.py`（读取 UTF-16 的 `evidence\F261216R3-il2cpp-evidence.json`；约 3 秒）。

- 总量：16,612 类型、144,127 方法（code 130,932 / no-body 13,195）、93,267 字段、28,647 属性、399 事件、160,495 参数；唯一 code RVA 103,515。
- **DesktopCompanionMvp**：1,132 个顶层类 + 553 个空命名空间嵌套类型 = **1,685 类型**；**22,548 方法（22,450 有代码）**、24,161 字段、5,081 属性。另有大量枚举（0 方法）与 SaveData 记录类型。
- 程序集：`Assembly-CSharp.dll` 2,370 类型是游戏自有部分（DesktopCompanionMvp 类型在其中）；其余 1.43 万类型为 mscorlib/System.*/UnityEngine.*/Newtonsoft.Json/MagicaCloth2/Unity.InferenceEngine 等运行库（重写时直接换等价库，不必复原）。
- 报告内容：19 个关键系统（Bootstrap、Touch、Reaction、Expression、LipSync、Gaze、Mode、FeatureUI、Reward、Conversation/AI、Affection、Avatar、Webcam/Camera/Clip、Admin、ContentPack、Save、Input、Show、DesktopIntegration），每系统列出命中类、方法/有代码/字段/属性数、按方法数排序的前若干类及其**代表方法名 + RVA**；另含最大 40 类表、其他程序集相关候选（ChatCompletionsRequest 等名称匹配）、从零重写的 11 个模块与工作量粗估。
- 已知限制与口径：
  - evidence JSON 不含“方法参数类型/完整签名”，索引里代表方法的参数名来自 parameter 段（最多 4 个），完整签名请查 `metadata\dump_skeleton.cs` 或 `il2cppdumper\dump.cs`。
  - 同名方法名大量来自属性访问器（get_/set_）与编译器生成（`<...>`）；代表 RVA 只跳过 `<...>`、`.ctor/.cctor`，未跳过 getter/setter。
  - “有代码方法”=二进制 methodPointers 槽位非零并给出 RVA；共享方法体导致 130,932 槽位只对应 103,515 个唯一 RVA；泛型实例、adjustor thunk、invoker 未链接（evidence limitations 原文如此）。
  - Webcam 相关在脚本层没有名为 Webcam 的类，摄像头/截取由 `CameraShot*`、`PhotoShotCamera`、`DesktopFrameGrabber`、`ClipCapture*`、`ClipAudioRecorder`、`Mp4ClipWriter` 等承担（索引中已归入 “Webcam / 摄像头与视频”）。

### 2.4 Ghidra 批处理（脚本就绪，未实跑）

- 环境：`H:\ghidra\ghidra_12.2_PUBLIC`、JDK 21 `H:\ghidra\jdk-21.0.13+9`（`java` 不在 PATH）；现有工程 `H:\ghidra\proj\{eaac,grfn}.gpr` 与本游戏无关；未发现运行中的 java/ghidra 进程。
- 本轮只交付：`recon\tools\decompile\ghidra_batch_howto.md`（两阶段建工程→批量、REA 与 headless 两种调用、环境变量表、坑与优先级）、`batch_decompile.ps1`（`-Mode plan|rea|headless`，从 evidence 自动生成 worklist，支持 `-Classes/-ClassRegex/-AllGame/-CreateProject/-DryRun`，REA 逐函数写 JSON，headless 走自定义脚本）、`make_ghidra_worklist.py`、`DecompileSelected.java`（DecompInterface 批量伪代码输出）。
- 验证：`powershell -NoProfile -ExecutionPolicy Bypass -File batch_decompile.ps1 -Mode plan -Classes CharacterTouchController,CharacterGazeController,DesktopCompanionModeController,AutomaticEventTimeline,ConversationController` → 生成 124 个去重函数（`worklist_sample.tsv`，示例 `0x180371cc0 CharacterGazeController.get_Mode`），打印冷导入与批量命令，无 Ghidra 进程启动。
- 未运行原因：首次导入 53.5MB IL2CPP DLL 预计 10–30+ 分钟，超过本角色 6 分钟硬上限与 20 分钟总时限；脚本已支持后续单跑并断点续跑（跳过已存在输出）。

## 3. 产物路径

```
H:\F261216R3-rework\recon\
├─ DECOMPILE_REPORT.md                     ← 本报告
├─ decompiled\
│  ├─ METHOD_INDEX.md                      ← 关键系统索引（68KB）
│  ├─ METHOD_INDEX_classes.csv             ← 全量类表（16,612 行）
│  ├─ METHOD_INDEX_stats.json              ← 机器可读统计（含各系统类列表与 RVA）
│  ├─ cpp2il\                              ← （预留目录，本轮实际产出在下三个）
│  ├─ cpp2il_dll_il\     77 DLL            ← Cpp2IL IL-recovery 桩 DLL
│  ├─ cpp2il_cs\DiffableCs\                ← 10,477 个声明 .cs
│  ├─ cpp2il_isil\IsilDump\                ← 13,085 个 x86 汇编 .txt
│  └─ il2cppdumper\                       ← dump.cs / il2cpp.h / script.json / stringliteral.json / DummyDll
└─ tools\decompile\
   ├─ bin\Cpp2IL.exe, bin\ilspy\, bin\Il2CppDumper\   （工具，约 50MB）
   ├─ make_method_index.py, make_ghidra_worklist.py
   ├─ batch_decompile.ps1, DecompileSelected.java
   ├─ ghidra_batch_howto.md
   ├─ worklist_sample.tsv
   ├─ cpp2il_*.log, il2cppdumper.log, cpp2il_help.txt, *_release(s).json
   └─ _probe*.py / _classlist.txt（探针中间物，可删）
```

未触碰 `game\`、`ai_emotion\`、`recon\export`、`recon\host`、`recon\UnityProject`；`H:` 剩余约 800+GB，写入 <0.5GB。没有启动游戏。

## 4. 下一步建议（按性价比）

1. **优先用现成资产，不再重复整工程反编译**：签名查 `metadata\dump_skeleton.cs` / `il2cppdumper\dump.cs`，方法定位查 `METHOD_INDEX.md`；需要行为时对单个方法看 `cpp2il_isil` 汇编（x86，已按 `Class/Method` 分段）或 `script.json` RVA + Ghidra。
2. **建 Ghidra 工程一次**（约 10–30 分钟，单独安排）：按 `ghidra_batch_howto.md` 用 `-Mode headless -CreateProject` 或手工 `analyzeHeadless -import`；然后用 `-Mode rea`/`headless` 批量跑 `CharacterTouchController→CharacterReactionController→ReactionExpressionController→CharacterExpressionController→CharacterGazeController→AffectionLevelController`（约 500–700 个去重函数），与 `ai_emotion\reconstructed`（EmotionEngine/TouchRouter/TakeoverPolicy/ChatCompletionsRequest）交叉验证。
3. 若能接受外部服务：用 il2cppdumper 的 `script.json` 直接在 IDA/Ghidra 中按 RVA 反编译；或用 Cpp2IL 的未来版本再试 `dll_il_recovery`（本版对 Unity 6000 只回退为桩）。
4. 重建排期按 `METHOD_INDEX.md` 第 6 节模块走；数据定义类（*Definition/*Database/*SaveData，多为 getter/setter 和字段）可优先用声明 .cs 自动生成 POCO，再手工补加载/校验逻辑。

## 5. 限制与未知

- `dll_il_recovery` 失败原因未定位到 Cpp2IL 内部具体指令处理器（日志无报错，仅结果全为桩），只能确认输出为空方法体；未尝试降级/升级其它 Cpp2IL 版本或手动 ISIL→IL 转译。
- Cpp2IL 的 `isil` 输出是原始 x86 反汇编，不是伪代码；Ghidra 伪代码质量与类型恢复程度未实测（未跑冷导入）。
- 索引基于 evidence JSON 的 RVA；实际反编译时以 Ghidra 分析出的函数边界/地址为准（共享体去重可能少计别名）。
- 未做“源码行级”还原；原工程无 pdb/调试信息可利用（未见相关文件）。
