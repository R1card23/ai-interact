# DesktopHeartRebuild — 重建 Unity 工程说明

## 1. 这是什么

本目录是原游戏《デスクトップハート ～PCに住んでる、お着替えっちな彼女～》的**离线重建工程**，由三部分组成：

1. **AssetRipper 2.0.0 导出的资产与脚本桩**
   - 源目录：`H:\F261216R3-rework\recon\export\DesktopHeartRebuild\ExportedProject`
   - 完整复制（robocopy /E，21,718 个文件、7,201,281,009 字节，与源一致）。
   - `Assets/` 下含 21,699 个文件（约 6.71 GiB）：Texture2D、AudioClip、AnimationClip、Mesh、Material、Shader、Prefab、MonoBehaviour、Resources、StreamingAssets、Plugins 等。
   - `Assets/Scripts/Assembly-CSharp/` 下有 **1,587 个占位 `.cs`**（AssetRipper 按 IL2CPP 元数据生成的类型骨架：字段/方法签名在，方法体为空，不是真实逻辑）。
   - `ProjectSettings/` 18 个文件，`Packages/manifest.json` 31 个内置 `com.unity.modules.*` 依赖。
2. **本项目加入的 AI/情绪逻辑源码**
   - 来自 `H:\F261216R3-rework\ai_emotion\reconstructed\`（原目录只读，未改动），复制到
     `Assets/Scripts/Rebuild/`，命名空间 `DesktopHeart.Reconstructed`：
     | 文件 | 字节 | 说明 |
     |---|---:|---|
     | `EmotionEngine.cs` | 16,008 | 情绪状态机：五维情绪、衰减、规则阈值、规则动作、版本 |
     | `TouchRouter.cs` | 3,810 | 触摸事件路由：事件日志、重复窗口内同部位重复计数 |
     | `TakeoverPolicy.cs` | 1,573 | AI 接管策略：`BlockNative` 判定与 `WithAiDialogue` 窗口 |
     | `ChatCompletionsRequest.cs` | 5,895 | OpenAI Chat Completions 请求构造、URL 规范化、配置选项 |
     | `Program.cs` | 18,259 | 无 Unity/无网络自检入口（`Main`，输出 `SELFTEST PASS/FAIL`） |
     | `DesktopHeart.Rebuild.asmdef` | — | 独立程序集定义（见 §3） |
   - 源文件 SHA-256（与 `ai_emotion\reconstructed` 逐一比对一致）：
     - `EmotionEngine.cs` `E459522B080284383CA5D71D06F61B3D0164B8B524647DBD8383B190B853AD95`
     - `TouchRouter.cs` `8895D64A47802BFDF78AA5172C8BD4D799D8C8633907792A840A380133AC0FDE`
     - `TakeoverPolicy.cs` `4948339BD00308B0DBF97D14CDB5CC6A67573F6AF95CAC9D51C5073D54DEDD05`
     - `ChatCompletionsRequest.cs` `736DE5400915FCC6783A173ACE44C1A74348438BE5979478D1FA042B2BD14ABD`
     - `Program.cs` `BBF50FF8F9DCEF9406F2CAB205301392CB43AA41C555A5776C643B377AC680E5`
   - **无类名/命名空间冲突**：占位脚本命名空间为空、`DesktopCompanionMvp`、`ES3Types`、`RootMotion*`、`Kirurobo`、`UnityTemplateProjects` 等；我们的类全部在 `DesktopHeart.Reconstructed`。1,587 个桩中不存在 `EmotionEngine` / `TouchRouter` / `TakeoverPolicy` / `ChatCompletionsRequest` / `ChatMessage` / `EmotionScale` / `RuleThresholds` / `EmotionConfig` / `RuleAction` / `TouchEvent` / `PartTouchStats` / `Program` 这些顶层类名文件。
3. **工程元数据**
   - `ProjectSettings/ProjectVersion.txt` 已写入：
     ```
     m_EditorVersion: 6000.0.67f1
     m_EditorVersionWithRevision: 6000.0.67f1 (78a1c2bbeb6a)
     ```
   - `Packages/manifest.json` 沿用导出原样（存在且合法 JSON，未改动；SHA-256 `FB39B2655697AB62B6D118FE8DD08174383140E892E3CC3AB807D56753ED6558`），31 个 `com.unity.modules.*` 依赖。

## 2. 如何用 Unity 6000.0.67f1 打开

1. 先安装 Unity 6000.0.67f1（Windows x64）并激活许可证（Unity Hub 登录或 `Unity.exe -batchmode -quit -username ... -password ...` / 手动许可证）。
2. Unity Hub → **Add → Add project from disk** → 选择：
   `H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild`
3. 或命令行（首次导入耗时较长，资产约 6.7 GiB）：
   ```
   "<Unity 安装目录>\Editor\Unity.exe" -projectPath "H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild"
   ```
4. 打开后如果提示工程版本/升级，选择继续使用 **6000.0.67f1**（不要升级到其它版本，AssetRipper 导出与 IL2CPP 元数据基于该版本）。
5. 首次导入会为所有资产和脚本生成 `.meta`（本工程当前没有为新加入的 `Assets/Scripts/Rebuild/*` 预置 `.meta`，由 Unity 自动生成）。

## 3. `Assets/Scripts/Rebuild/DesktopHeart.Rebuild.asmdef` 说明

- 目的：把这 5 个纯 C# 逻辑文件隔离成独立程序集 `DesktopHeart.Rebuild`（`noEngineReferences: true`，`autoReferenced: false`），**避免它们被编进 `Assembly-CSharp` 与 1,587 个占位脚本混编，也便于将来替换/关闭**。
- 当前带有 `defineConstraints: ["DESKTOP_HEART_REBUILD"]`：**在没有该脚本宏时 Unity 会跳过编译这个 asmdef**，所以工程可先正常打开，不会因为下面第 2 条的缺失引用而报编译错误。
- 要真正编译/运行这部分逻辑，按顺序做：
  1. **System.Text.Json 依赖**：`ChatCompletionsRequest.cs` 与 `Program.cs` 使用 `System.Text.Json`。Unity 的 `.NET Standard 2.1` 配置不内置该程序集，工程 `Assets/Plugins/` 也没有它。需要把 `System.Text.Json.dll`（netstandard2.0 版本及其依赖 `System.Memory`、`System.Buffers`、`System.Text.Encodings.Web`、`System.Runtime.CompilerServices.Unsafe`、`Microsoft.Bcl.AsyncInterfaces`、`System.Threading.Tasks.Extensions`，以实际 csproj 解析为准）放入 `Assets/Plugins/Rebuild/`；或者把副本改用工程已有的 `Newtonsoft.Json`（`Assets/Plugins/Newtonsoft.Json.dll`）。
  2. 在 **Project Settings → Player → Other Settings → Scripting Define Symbols**（或 `ProjectSettings/ProjectSettings.asset` 的 `scriptingDefineSymbols`）加入 `DESKTOP_HEART_REBUILD`；或者删除 asmdef 中的 `defineConstraints` 字段。
  3. 重新打开/刷新工程，确认 `DesktopHeart.Rebuild` 程序集编译通过。
- 自检程序 `Program.Main` 是控制台入口：在没有 Unity 环境时用 `H:\tools\dotnet6\dotnet.exe` 按 `H:\F261216R3-rework\ai_emotion\reconstructed\DesktopHeart.Reconstructed.csproj` 构建运行即可；在 Unity 里它只是程序集内的一个静态 `Main`，不会被自动执行。

## 4. 占位脚本桩需要替换

- `Assets/Scripts/Assembly-CSharp/` 的 1,587 个 `.cs` 是 AssetRipper 的**类型骨架**：类名、字段、方法签名、枚举值来自 IL2CPP 元数据，但所有方法体为空（`Start`/`Update` 等没有逻辑）。Prefab/场景对这些脚本的引用按 GUID 保存在 `Assets/Scripts/Assembly-CSharp/*.cs.meta` 中，**直接删除或改文件名会导致引用丢失**；替换逻辑时建议：
  - 逐个把真实逻辑填回同名桩文件（保持类名、文件名、`.meta` 不变）；或
  - 新建自己的脚本并保留桩文件（桩只作为类型/字段定义），在场景/Prefab 上改挂新组件；或
  - 对已有 `Assembly-CSharp.dll` 的原始 IL2CPP 二进制做 IL 还原/反编译后回填（超出本工程范围）。
- 我们的 `DesktopHeart.Reconstructed` 逻辑与占位脚本**没有类型冲突**，可按需在替换后的游戏脚本中调用（例如让对话/触摸脚本调用 `EmotionEngine`、`TouchRouter`、`TakeoverPolicy`）。
- 注意：`Program.cs` 里使用了 C# 10 顶层风格之外的常规写法；Unity 6000.0.67f1 支持 C# 9（部分 C# 10/11 语法），`record` 类型在 Unity 中可用（需 C# 9+），若遇到语言版本报错，请以 asmdef 隔离为前提检查。

## 5. 已知限制

- **占位脚本不是可运行逻辑**：1,587 个桩大量引用第三方命名空间（ES3、RootMotion、Kirurobo、Unity.VisualScripting、TMPro、UnityEngine.InputSystem、Unity.InferenceEngine、MagicaClothV2 等）。导出工程在 `Assets/Plugins/` 提供了一批预编译 DLL（`Unity.TextMeshPro.dll`、`Unity.InputSystem.dll`、`Unity.RenderPipelines.Universal.Runtime.dll`、`Newtonsoft.Json.dll`、`Unity.VisualScripting.Core.dll` 等），但 `Packages/manifest.json` 只声明内置模块，**没有声明 URP/TMP/InputSystem/VisualScripting/InferenceEngine/Burst/Collections 等包**；打开工程时可能出现缺失程序集/包解析/Shader 相关错误，需要按 Unity 报错补装对应包版本，或调整 Plugins 的引用方式。
- 部分占位脚本依赖的外部类型可能没有对应桩（如 ES3 以外的插件类型），需要时按报错补桩或替换；本题只保证文件已复制到位，不保证 1,587 个桩在 Unity 中 100% 编译通过。
- 资产层面（贴图/音频/动画/Prefab/场景）是 AssetRipper 的 YAML/二进制导出结果，**尚未在 Unity 中实际导入验证**；首次导入可能耗时长、占用额外磁盘（Library 缓存预计再增数 GiB）。
- 未启动原游戏、未修改原游戏目录、未修改 `ai_emotion` 源目录。
- 逻辑源码（`DesktopHeart.Reconstructed`）在未提供 `System.Text.Json` 且未设 `DESKTOP_HEART_REBUILD` 宏前不参与编译；这是有意的保护，避免阻塞工程打开。
- 本工程不含原游戏的 `Assembly-CSharp.dll` 真逻辑：IL2CPP 运行时元数据已由 AssetRipper 转为桩，真实行为需要另行回填（见 §4）。
- `ProjectSettings/EditorBuildSettings.asset` 等沿用导出值；若场景列表为空或路径仍指向导出机，需要在 Unity 里按 `Assets/_MainGame` 下实际场景重新配置 Build Settings。
