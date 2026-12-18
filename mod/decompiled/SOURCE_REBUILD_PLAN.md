# 从“源码重编译” DesktopHeart 的可行路径与边界

## 1. 结论先行

**不能把 IL2CPP 原生 `GameAssembly.dll` 1:1 反编译回原始 Unity 工程再用 C# 原样重编译。** 原因不是工具不足，而是构建链本身丢掉了可逆信息：

- Unity 先把 C# 脚本编译成 IL，再由 IL2CPP 转成 C++，再由 MSVC 编译成 x64 原生机器码；原始 C# 源码、IL、托管元数据均不在最终游戏里。
- 包内的 `BepInEx\interop\Assembly-CSharp.dll` 等是 **IL2CPP interop 包装程序集**，方法体是 `il2cpp_runtime_invoke(...)` 调用，反编译只能得到类型/字段/方法签名和默认参数，**得不到业务逻辑**。
- `global-metadata.dat` 保留类型名、方法名、字段名、字符串字面量、方法 RVA 等，但**没有方法体 IL**。
- 原生函数体需要 Ghidra/IDA 反编译成伪代码，再人工还原成 C#；字符串字面量、泛型实例、静态初始化、异常路径、Unity 序列化引用等都需要额外还原和运行验证。

可落地的是两条路线：

| 路线 | 内容 | 可行性/工作量 |
|---|---|---|
| **A. 等价逻辑重建（推荐）** | 用纯 C# (.NET 6) 重写目标子系统逻辑（已做 AI 情绪/触摸/抑制/请求构造），配合现有 BepInEx 插件与 Python 侧车运行在原游戏上 | 已具备可编译自测的样例；继续补齐其余逻辑属于中等工作量 |
| **B. 完整 Unity 工程等价重建** | AssetRipper 导出场景/预制体/资源，按元数据骨架和 Ghidra 伪代码重写脚本层，在 Unity `6000.0.67f1` 中重建可运行工程 | 工程量大；从“能编译”到“行为等价可玩”成本很高 |

**本仓库当前成果服务路线 A 和路线 B 的前期：**
- `reconstructed\DesktopHeart.Reconstructed`：可编译、93 条自测通过的纯 C# 核心逻辑。
- `decompiled\asm\*`：20 个关键函数的原生反汇编（含提前返回块）。
- `decompiled\key_functions.md`：调用链/分支/字段偏移/与插件侧车 API 对应关系（静态推断）。
- `tools\decompile\ghidra_seeds.txt`：109,313 条 `地址 → Type$$Method` 种子；Ghidra 单函数首跑在 10 分钟限时内未完成（见 `decompiled\ghidra_attempt.md`）。

---

## 2. 证据链与可复用资产

| 资产 | 位置/规模 | 用途 |
|---|---|---|
| 带 BepInEx 的克隆 | `H:\F261216R3-verify` | 运行/验证；只读参考；`BepInEx\interop` 提供签名 |
| 原游戏只读参考 | `H:\F261216R3\...` | 资源导出的原始来源 |
| IL2CPP 元数据证据 | `evidence\F261216R3-il2cpp-evidence.json`（约 96 MB） | `types/methods/fields/string_literals/method_addresses`，可做全量类型/字符串查询 |
| 签名骨架 | `metadata\dump_skeleton.cs`（19,460,019 字节，303,845 行，约 16,612 个类型、130,932 个带 RVA 的方法条目） | 重建 C# 类型的字段/方法/重载/参数/RVA |
| interop 程序集 | `BepInEx\interop\Assembly-CSharp.dll` 等 | `ilspycmd` 反编译签名、默认参数、常量；不能提供方法体逻辑 |
| 关键函数反汇编 | `decompiled\asm\*.asm`、`_index.tsv` | 触摸/语音/气泡/表情/独白/反应入口 |
| Ghidra 种子 | `tools\decompile\ghidra_seeds.txt`（109,313 行） | Ghidra 函数命名/地址还原 |
| 游戏版本证据 | `globalgamemanagers` 内字符串 `6000.0.67f1` | 重建 Unity 工程需用 Unity 6000.0.67f1（至少同主/次版本，最好精确版本） |
| AssetRipper | 本轮在 `H:\` 与 PATH 中未发现；需另行准备 | 导出场景/预制体/资源为可导入的 Unity 工程 |

说明：`dump_skeleton.cs` 的“带 RVA 方法条目”多于不同 RVA，因为共享泛型/共享方法体重复出现在多个签名下；共享 RVA 不能当成同一 C# 方法。

---

## 3. 路线 A：纯 C# 等价逻辑重建（已在做）

目标不是重建整个游戏，而是把可观察行为等价地重写为可单独测试、无 Unity 依赖的 .NET 6 类库/程序。

已落地（`reconstructed\`）：

- `EmotionEngine.cs`：10 维情绪向量、基线、按维时间常数指数衰减（dt 上限 30s/次）、部位+手势+held/travel/clicks 强度冲击、同部位 8s 重复疲劳、clamp、规则阈值/冷却/关键词表情选择、待发 LLM 事件队列。
- `TouchRouter.cs`：事件历史、8s 窗口、同部位重复计数、统计。
- `TakeoverPolicy.cs`：`AiMode && SuppressNative && !AllowAiDialogue` 门控及 `WithAiDialogue` 作用域。
- `ChatCompletionsRequest.cs`：URL 归一化（根路径/`v1`/`chat/completions`）、请求体字段、`max_tokens` 自定义字段、`json_mode`、`extra_body`/`extra_headers`、请求对象构造。
- `Program.cs` + `build_test.txt`：Release 构建 0 error、0 warning；93 条断言全通过。

后续可继续补：

1. 从 `sidecar\emotion_server.py` 余下部分移植：JSON 提取、规则/LLM 动作构造与历史维护、消息构造、动作队列上限、HTTP handler；或继续把 sidecar 保留为 Python 服务，只用本工程做等价逻辑库。
2. 为 `EmotionEngine` 增加与 Python 侧车的逐项差分测试（读取同一 config，输入同一事件序列，比对向量/动作）。
3. 若目标是把插件逻辑也纯化：移植 `AIEmotionBehaviour` 的 tick/session/action 执行状态机（需保持 Unity 接口，纯逻辑部分可放本工程）。
4. 包成类库（`Microsoft.NET.Sdk`、`OutputType=Library`）供 Unity 工程或测试项目引用。

边界：路线 A 得到的是“等价逻辑源码”，不是游戏本体重编译；它依赖原游戏/插件提供触摸、表情、气泡等运行时接口。

---

## 4. 路线 B：完整 Unity 工程等价重建

### 4.1 总体步骤

**Phase 0：冻结证据与版本**
- 记录游戏版本、Unity 版本（`6000.0.67f1`）、BepInEx/Interceptor 版本、`GameAssembly.dll`/`global-metadata.dat` 哈希。
- 备份存档（已有 `save_backup`）；所有实验在克隆/导出目录进行，不改 `H:\F261216R3-verify` 原目录。

**Phase 1：AssetRipper 导出资源**
1. 准备 AssetRipper（GUI 或 CLI），输入游戏目录（含 `GameAssembly.dll` 与 `DesktopHeart_(DLsite)_Data`），导出 Unity 工程。
2. 导出内容重点检查：
   - `Assets/Scenes`、`Prefabs`、`ScriptableObjects`（表情数据库、反应定义、语音库、服装/道具配置等）；
   - `AnimatorController`、AnimationClip、Timeline/Playable、材质/Shader/纹理/音频；
   - `ProjectSettings`、Packages 依赖线索；
   - AssetRipper 生成的脚本 stub/占位 DLL。
3. 若导出缺场景或脚本引用断裂，记录缺失类型列表；这一步决定后续类型恢复优先级。
4. 输出放入独立目录（建议 `reconstructed\unity_export\` 或单独磁盘目录），不覆盖原游戏。

**Phase 2：脚本层重建**
1. 以 `dump_skeleton.cs` 为类型清单，按命名空间/类型拆分生成 C# 骨架：字段名/类型、方法签名/重载/参数、属性、事件、枚举、常量。
2. 用 `ilspycmd` 反编译 interop DLL 补齐：
   - 字段初始值、方法默认参数、property/event 实现形式；
   - interop 里暴露的 `[CallerCount]`、`[CachedScanResults]` 等辅助信息可定位热点，但不含方法体逻辑。
3. 建立方法级还原队列：
   - 先用 `tools\decompile\ghidra_seeds.txt` + Ghidra/REA 获取全部函数的伪代码；
   - 按“核心循环/驱动脚本 → 数据模型 → UI/辅助”优先级排列（例如 `CharacterTouchController`、`CharacterExpressionController`、`DesktopCompanionPresentationController`、`CompanionVoiceLine`、`ConversationReactionSpeaker`、`CharacterReactionAudioController`、`AffectionLevelController`、存档/设置/服装/场景管理）；
   - 每条 Ghidra 伪代码人工改写成 C#，对 IL2CPP 编译器辅助（元数据初始化、写屏障、`il2cpp_runtime_invoke`、空引用抛异常）直接丢弃或换成正常 C# 语义；
   - 字段偏移只作交叉验证，不写进 C#（C# 靠字段名）。
4. 字符串/配置数据恢复：
   - `evidence\F261216R3-il2cpp-evidence.json` 的 `string_literals`；
   - `.rdata` 与 metadata usage 槽（静态反汇编只能看到槽指针，需运行时或解析初始化表才能对应到实际字面量）；
   - AssetRipper 导出的 ScriptableObject 文本通常已含实际对话/台词/表情 ID。
5. 类型/序列化对接：
   - Unity 场景/预制体按 **类型名 + 字段名** 绑定脚本；重建的类必须与导出场景里的 MonoBehaviour/ScriptableObject 类名、命名空间、字段名（及字段类型兼容）一致；
   - AssetRipper 生成的脚本 stub 与我们的骨架合并，补全 `[SerializeField]`、public 字段、`RequireComponent`、`AddComponentMenu` 等属性（属性若 metadata 中无自定义特性信息，只能依据场景行为推断）；
   - GUID 变化由 Unity 重新生成即可，但要保证脚本类存在且 `.meta` 导入成功。
6. 包/渲染依赖：
   - 依据元数据命名空间（如 `UnityEngine.InputSystem`、TextMeshPro、URP/内置管线）安装对应 Unity 包；
   - 如使用 IL2CPP 才有的原生调用（罕见），用等价 C#/Unity API 替换或直接省略该分支。
7. 增量验证：
   - 每完成一批脚本即用 Unity 6000.0.67f1 打开工程，清零编译错误；
   - 运行场景，对比原游戏日志（`BepInEx\LogOutput.log`）与功能：加载、触摸、表情、语音、存档、设置、换装；
   - 对关键数值逻辑（情绪/反应权重/冷却/时长）可复用本仓库自测和差分测试。

### 4.2 工作量估算（粗估）

| 阶段 | 工作 | 粗估 |
|---|---|---|
| AssetRipper 导出 | 工具准备、导出、缺失检查 | 数小时～1 天 |
| Unity 工程骨架 | 版本对齐、包、目录、导入导出资源 | 0.5～2 天（依赖 Shader/URP/TMP 是否匹配） |
| 类型骨架生成 | 骨架 C# 文件 + interop 签名合并 | 1～3 天（脚本生成后仍需大量手工修） |
| 核心逻辑还原 | 触摸/表情/气泡/语音/反应/好感等核心类 | 数周～数月，取决于总方法数（骨架约 13 万方法条目，含大量 UI/辅助/泛型共享） |
| 外围系统 | 存档、设置、换装、场景流程、UI | 数周 |
| 资源/引用修复 | 材质、Shader、TMP、Animator、ScriptableObject 绑定 | 数天～数周 |
| 行为等价测试 | 与原游戏逐场景对比 | 数周 |

结论：**做到“能生成一个可编译 Unity 工程”是数天级；做到“完整可玩且行为等价”是数周到数月级，且方法与资源两侧都可能有长期尾项。** 如果目标只是研究/修改 AI 情绪与触摸交互，路线 A 的投入产出比远高于完整重编译。

### 4.3 明确边界

1. **不存在“反编译出原 C# 源码”这一步**：得到的是签名（metadata/interop）+ 原生伪代码（Ghidra）+ 资源（AssetRipper）的混合证据，C# 由人工/半自动重写。
2. **不能保证 1:1 行为**：浮点精度、Update 顺序、协程调度、随机数、动画事件、物理/射线、UI 布局、存档字段顺序等都可能导致差异；需要运行对比。
3. **序列化兼容是硬约束**：字段名/类型变化会导致场景/ScriptableObject 丢引用；为“代码整洁”重命名字段会破坏已有资产绑定。
4. **Ghidra 伪代码不是 C#**：控制流/结构体/委托/闭包/异常/字符串恢复都有失真；本仓库 `key_functions.md` 已标注所有静态推断项。
5. **IL2CPP 原生专有能力不可逆**：若游戏含原生插件、平台相关代码、加密/反篡改、原生音频/图形扩展，重写时只能用等价行为替代，不能保证一致。
6. **AssetRipper 是独立前置工具**：本轮环境中未发现可用的 AssetRipper/AssetStudio；需要先解决工具与 Unity 6000.0.67f1 编辑器环境。
7. **资源授权/使用范围由实际项目决定**；以上是技术路径与成本判断，不改变原游戏资产的权利归属。

---

## 5. 建议的下一步（按优先级）

1. **把当前反汇编/自测交付固化**：`reconstructed\build_test.txt`、`decompiled\key_functions.md`、`tools\decompile\README.md`、`ghidra_seeds.txt` 已可复现。
2. **延长 Ghidra 首跑时间**：至少 30 分钟后台跑一次 `decompile 0x180607460`，或先 `analyzeHeadless -import` 预热项目；成功后立刻跑 `decompile-all` 小范围。
3. **建立全量方法索引**：从 `dump_skeleton.cs` + evidence JSON 生成 CSV（类型、方法、签名、RVA、文件偏移、是否共享体），并把 Ghidra 种子映射合并到索引；这是后续还原队列的入口。
4. **准备 AssetRipper 并做一次导出试验**：确认导出的场景/预制体/脚本 stub 清单，统计 `MonoBehaviour` 引用的脚本类型与缺失类型，得到真实工作量基线。
5. **决定是否继续路线 B**：若只改 AI 触摸/情绪/语音抑制，继续扩展 `DesktopHeart.Reconstructed` + 插件/侧车；若目标是完整重编译，则以 AssetRipper 导出结果为输入建立 Unity `6000.0.67f1` 工程。
