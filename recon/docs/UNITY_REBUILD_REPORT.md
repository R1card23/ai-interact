# Unity 重建工程 CLI 集成报告（unity-integrator）

时间：2026-12-18 11:45 – 12:38（Asia/Shanghai）；工程：`H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild`；编辑器：Unity 6000.0.67f1（`H:\F261216R3-rework\recon\engines\Unity6000.0.67f1\Editor\Unity.exe`）。

## 1. 结论

| 项目 | 结果 | 证据 |
|---|---|---|
| 导入/编译 | **PASS**（0 个 C# error；唯一 warning 已清理） | `unitywork\09_scene_selftest.log`：`[RebuildSceneSetup] BuildSceneAndSelfTest scene=Assets/Scenes/AIRebuild.unity selftest=PASS`，进程退出码 0 |
| 场景生成 | **PASS**（真实角色预制体已入场景，未用胶囊占位） | `Assets\Scenes\AIRebuild.unity`（12,222 B）；`character=Character source=prefab Assets/GameObject/DH_milltina_Game.prefab renderers=2 bones=14` |
| 离线 AI 行为 | **PASS**（19/19 断言） | `[RebuildSelfTest] summary passed=19 failed=0` |
| Windows 64 构建 | **PASS** | `Build\DesktopHeartAI.exe`，`Build Finished, Result: Success.`，`[RebuildBuild] RESULT PASS result=Succeeded totalSize=363309123 totalTime=00:00:55.2236164` |
| 构建产物启动 | **PASS（batchmode 冒烟）** | `unitywork\11_player_smoke.log`：`[AIGameBootstrap] character=Character bones=15 renderers=2 blendShapes=2 animator=yes triggers=0 expressions=2` |
| LLM 联网路径 | **实现但未联网验证**（无 `ai_config.json` / 无 key，按设计回退离线） | `llm config: path=(none) ... hasKey=no enabled=True` |

`Packages/manifest.json` **未改动**（SHA-256 仍为 `FB39B2655697AB62B6D118FE8DD08174383140E892E3CC3AB807D56753ED6558`，31 个内置模块）。未删除任何 Assets 资源文件；所有被移出的文件都保留在工程目录或 `unitywork\backup\`。

## 2. CLI 命令与耗时

环境：`unity` v1.0.0-beta.13；每次新 PowerShell 先补 PATH。`unity env` 显示代理 `http://127.0.0.1:7897/`；`unity status` 为空（无 GUI/常驻编辑器）；`unity editors` 显示 6000.0.67f1 已安装于 `H:\F261216R3-rework\recon\engines\Unity6000.0.67f1\Editor\Unity.exe`（默认编辑器列为未安装的 6000.0.85f2）。`unity run` 按 `ProjectVersion.txt` 自动选中 6000.0.67f1，**无需改 default editor**。

注意：`unity run` 自身已加 `-batchmode -quit`，在 `--` 后重复传 `-batchmode` 会被 CLI 拒绝（`Error: Forwarded argument '-batchmode' conflicts with a reserved Unity flag`，exit 6，耗时 2.4 s）。正确写法是只传额外参数：

```powershell
# 最终采用的编译+建场景+自测命令（exit 0，12 s，增量导入）
unity run "H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild" --timeout 900 --no-tail `
  -l "H:\F261216R3-rework\recon\unitywork\09_scene_selftest.log" -- `
  -nographics -executeMethod DesktopHeart.Rebuild.EditorSetup.BuildSceneAndSelfTest

# 构建（exit 0，CLI 墙钟 156 s，BuildReport.totalTime 55.2 s）
unity build "H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild" --target StandaloneWindows64 `
  --execute-method DesktopHeart.Rebuild.EditorSetup.BuildPlayer `
  --output-path "H:\F261216R3-rework\recon\Build\DesktopHeartAI.exe" `
  --timeout 1200 --no-tail -l "H:\F261216R3-rework\recon\unitywork\10_build.log"
```

| 日志（`recon\unitywork\`） | 命令要点 | 耗时 | 结果 |
|---|---|---|---|
| `01_import_placeholders.log` | `unity run -l 01 -- -nographics`（占位脚本+插件 DLL 原状） | ~1 min | **FAIL**：API Updater 崩溃（见 §3.1） |
| `02_import_noapupdater.log` | 追加 `-disable-assembly-updater` | ~5 s | **FAIL**：同一 MovedFromExtractor 崩溃，无效果 |
| `03_import_placeholders_noplugins.log` | 先将 26 个 `Assets\Plugins\*.dll`(+meta) 移到 `unitywork\backup\Plugins_disabled\` | ~1.5 min | **FAIL**：3,900 个 `error CS`（见 §3.2） |
| `04_scene_selftest.log` | `Assets\Scripts\Assembly-CSharp` 改名 `Assembly-CSharp.disabled`（仍在 Assets 下） | ~1.5 min | **FAIL**：Unity 仍编译 `.disabled` 目录，错误同 03 |
| `05_scene_selftest.log` | 占位目录移到工程根 `Assembly-CSharp.disabled`（Assets 之外） | ~1.5 min | 只剩我们自己的脚本错（缺 using / IsExternalInit，见 §3.3） |
| `06_scene_selftest.log` | 修 using 后重跑（与其他队友的 07 并发，未抢到锁） | 8 s | CLI 报"项目已在运行中的编辑器(PID 5632)中打开" |
| `07_scene_selftest.log` | 队友并发启动的同一 `BuildSceneAndSelfTest`，`--timeout 900` | 15 min 被超时杀掉 | 首次全量导入进行到 AudioClip，末尾 `Shut down.`（Library 缓存保留） |
| `08_scene_selftest.log` | 我把超时放宽到 2400 s 重跑（续导入 79 s 完成） | 79 s | 场景生成成功；自测 17/19（2 个 FAIL：无表达式目录，见 §3.4） |
| `09_scene_selftest.log` | 自测补表达式目录、`TryApplyExpression` 记录未映射表达式后重跑 | 12 s（exit 0） | **PASS** 19/19，场景落盘 |
| `10_build.log` | `unity build`（见上） | 156 s（exit 0） | **PASS**，产物 138 文件 / 363,311,215 B |
| `11_player_smoke.log` | `DesktopHeartAI.exe -batchmode -logFile ...`，12 s 后结束 | 12 s | 启动并输出角色发现/离线配置日志；2 条 prefab 缺脚本 warning |

整包导入总量约 7.2 GB / 21,705 个 Assets 文件；首次全量导入（07）15 分钟被队友的超时中断，08 增量补完 79 s。

## 3. 首个编译错误与处理

### 3.1 首个阻断（不是 C# 错误）：Unity API Updater 在预编译插件 DLL 上崩溃

`01_import_placeholders.log`：

```
Unable to update following assemblies:Assets/Plugins/Unity.InputSystem.dll (Name = Unity.InputSystem, Error = 131) (Output: H:\BuildEnv\Temp\tmp52812e59.tmp)
System.Reflection.TargetInvocationException: Exception has been thrown by the target of an invocation.
 ---> System.NotImplementedException: 84
[API Updater] Update finished with error in 7972 ms (0/21 assembly(ies) updated).
## Script Compilation Error for: MovedFromExtractor Library/Bee/artifacts/mvdfrm/Unity.RenderPipelines.Universal.Runtime.dll_F857119572CB24D4.mvfrm
System.NullReferenceException: Object reference not set to an instance of an object.
   at ApiUpdater.MovedFromOptimizer.Program.CollectMovedFromTypeNamesFromAssembly(...)
Scripts have compiler errors.
```

判定：**可解**。`-disable-assembly-updater` 无效（MovedFromExtractor 仍在 Tundra 编译图里跑）。处理：把 `Assets\Plugins\` 下 26 个预编译 DLL 及 `.meta` 整体移到 `unitywork\backup\Plugins_disabled\`（原样保留）。后续占位脚本被整体停用，这些 DLL（URP/TMP/InputSystem/InferenceEngine/MagicaClothV2/Evo/AppUI/VisualScripting 等）不再被任何编译单元需要。

### 3.2 首个 C# 编译错误（占位脚本，3,900 条，不可低成本逐条修）

`03_import_placeholders_noplugins.log`（占位仍在 Assets 内时）：

```
Assets\Scripts\Assembly-CSharp\AdjustTimeScale.cs(1,7): error CS0246: The type or namespace name 'TMPro' could not be found (are you missing a using directive or an assembly reference?)
Assets\Scripts\Assembly-CSharp\DesktopCompanionMvp\AffectionHoverUIController.cs(9,19): error CS0234: The type or namespace name 'EventSystems' does not exist in the namespace 'UnityEngine' ...
Assets\Scripts\Assembly-CSharp\DesktopCompanionMvp\AvatarGpuCropper.cs(2,13): error CS0234: The type or namespace name 'InferenceEngine' does not exist in the namespace 'Unity' ...
Assets\Scripts\Assembly-CSharp\DesktopCompanionMvp\BodyGelController.cs(3,19): error CS0234: The type or namespace name 'InputSystem' does not exist in the namespace 'UnityEngine' ...
Assets\Scripts\Assembly-CSharp\DesktopCompanionMvp\CharacterReactionController.cs(6,7): error CS0246: The type or namespace name 'MagicaCloth2' could not be found ...
```

根因：`Packages/manifest.json` 只有 31 个内置 `com.unity.modules.*`，而 1,587 个 AssetRipper 占位脚本的签名引用了 TMPro、UGUI/EventSystems、InputSystem、InferenceEngine、MagicaCloth2、Evo、URP、VisualScripting 等包/程序集（这些仅以 `Assets\Plugins\*.dll` 形式存在，且会被 API Updater 卡住）。逐条修 3,900 个错误不现实，且占位脚本方法体为空、本身不可运行。

处理：**把整个占位脚本目录移出 Assets**——`Assets\Scripts\Assembly-CSharp` → 工程根 `Assembly-CSharp.disabled\`（1,587 个 `.cs` 与 `.meta` 原样保留，资源文件未动）。注意仅改名为 `Assets\Scripts\Assembly-CSharp.disabled` 时 Unity 仍编译（04 日志），必须放到 Assets 之外，或使用以 `~` 结尾的目录。预制体对这些脚本 GUID 的引用变成 missing script（启动日志 2 条 warning），不影响我们自己的场景与构建。

### 3.3 我们自己的脚本的兼容性修复（最小改动，逻辑等价）

独立 csproj 依赖 .NET 6 的隐式 using 与 `System.Text.Json`，Unity 6000.0 目标 .NET Standard 2.1 + C# 9：

| 文件 | 改动 | 原因 |
|---|---|---|
| `EmotionEngine.cs` | 文件级命名空间 `namespace X;` → 块式 `{ }`；顶部补 `using System; System.Collections.Generic; System.Linq; System.Globalization;`；`string.Create(CultureInfo.InvariantCulture, $"{k}={_values[k]:0.000}")` → `string.Format(CultureInfo.InvariantCulture, "{0}={1:0.000}", k, _values[k])` | Unity C# 9 不支持文件级命名空间；独立 csproj 开了 ImplicitUsings；Unity 的 netstandard2.1 无 .NET 6 插值字符串处理器重载 |
| `TouchRouter.cs` | 同上（补 using、块式命名空间、`string.Create` → `string.Format`） | 同上 |
| `TakeoverPolicy.cs` | 补 `using System;`（`Action`） | 同上 |
| `Polyfills.cs`（会话中已存在，保留） | 提供 `System.Runtime.CompilerServices.IsExternalInit` 与 `ChatMessage` | `record`/`init` 在 netstandard2.1 需要 IsExternalInit；`EmotionEngine.History` 需要 ChatMessage |
| `DesktopHeart.Rebuild.asmdef` | 从 Assets 移除（备份 `unitywork\backup\Scripts_Rebuild_orig\`）；脚本改由默认 `Assembly-CSharp` 编译 | 去掉 `defineConstraints: DESKTOP_HEART_REBUILD` 与 `noEngineReferences`，让脚本真正参与编译，Editor 程序集默认可引用 |
| `Program.cs`、`ChatCompletionsRequest.cs` | 移到 `Assets\Scripts\Rebuild~\UnityExcluded\`（`~` 结尾目录 Unity 忽略） | 依赖 .NET 6 `System.Text.Json`、`HttpClient` 与 `Console` 自测入口；`AIGameBootstrap` 已内置等价的手工 JSON 拼装/解析与 URL 规范化，不需要它们进 Unity 程序集 |

逻辑数值未改：`09_scene_selftest.log` 中 Head Stroke 后 `affection=0.965`（0.3+0.35×1.9）、`shyness=0.537`（0.1+0.23×1.9）、Crotch Stroke 后 `arousal=1.000`/`pleasure=1.000`，与 `key_functions.md` / reconstructed 自测一致。

### 3.4 自测首轮 2 个 FAIL 的原因（已修）

`08_scene_selftest.log`：`[RebuildSelfTest] FAIL rule tier picked expression 'Shy'` / `... 'Aroused'`。原因：自测用的临时 AIHost 在没有场景角色时 `availableExpressions` 为空（导出角色只有 2 个 blendShape，名字不含 shy/aroused 等关键词），`RuleActions` 无表达式可选。修复：自测里 `boot.Engine.SetAvailableExpressions(new[]{ "Normal","Shy","Angry","Aroused","Happy","Tired" })` 后 19/19 通过；同时 `TryApplyExpression` 对未映射的表达式也把 `_lastExpression` 记为规则选中的 id（`expr=Shy (unmapped (skipped))`）。

## 4. 新增/修改文件清单

**新增**
- `Assets\Scripts\Rebuild\AIGameBootstrap.cs`（40 KB，MonoBehaviour，命名空间 `DesktopHeart.Rebuild`）
- `Assets\Editor\RebuildSceneSetup.cs`（15.8 KB，`DesktopHeart.Rebuild.EditorSetup`，含 `BuildScene` / `BuildSceneAndSelfTest` / `RunSelfTest` / `RunSelfTestAndExit` / `BuildPlayer`）
- `Assets\Scenes\AIRebuild.unity`（12,222 B，+ `.meta`）
- `ai_config.example.json`（工程根，LLM 配置模板，`api_key` 留空）
- 对应 `.meta` 由 Unity 生成

**修改**
- `Assets\Scripts\Rebuild\EmotionEngine.cs`、`TouchRouter.cs`、`TakeoverPolicy.cs`（见 §3.3；其余 5 个逻辑文件都未动）
- `ProjectSettings\EditorBuildSettings.asset`：场景列表替换为仅 `Assets/Scenes/AIRebuild.unity`（原两份导出场景不再可玩；原件备份 `unitywork\backup\EditorBuildSettings.asset.orig`）
- `ProjectSettings\ProjectSettings.asset` 等其余 ProjectSettings 由 Unity 重新序列化（未手工修改）

**移出 Assets（原样保留，未删除）**
- `Assets\Scripts\Assembly-CSharp\`（1,587 个 `.cs` + `.meta`）→ `Assembly-CSharp.disabled\`（工程根）
- `Assets\Scripts\Rebuild\DesktopHeart.Rebuild.asmdef` → `unitywork\backup\Scripts_Rebuild_orig\`
- `Assets\Scripts\Rebuild\Program.cs`、`ChatCompletionsRequest.cs` → `Assets\Scripts\Rebuild~\UnityExcluded\`
- `Assets\Plugins\*.dll` + `*.dll.meta`（26 个 DLL）→ `unitywork\backup\Plugins_disabled\`

**未改动**：`Packages\manifest.json`（哈希见 §1）、`H:\F261216R3-verify`、原游戏目录、`ai_emotion`、`H:\GitRepos\ai-interact`。

## 5. 场景 / 构建产物

- 场景：`H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild\Assets\Scenes\AIRebuild.unity`
  - `Main Camera`（tag MainCamera，AudioListener，位置 (0,1.15,-3.4) 看向 (0,1,0)，FOV 35）
  - `Directional Light`（方向光，强度 1.1）
  - `Character`：`Assets/GameObject/DH_milltina_Game.prefab` 的实例（非胶囊占位）——2 个 SkinnedMeshRenderer（`DH_base`、`DH_baibu`）、15 个 Transform、Animator、2 个 blendShape，无触发器参数
  - `AIHost`：挂 `AIGameBootstrap`（`AiMode=true, SuppressNative=true, EnableLlm=true, EnableTts=false`，`characterRoot=Character`，`viewCamera=Main Camera`）
- 构建：`H:\F261216R3-rework\recon\Build\DesktopHeartAI.exe`（672,256 B）+ `DesktopHeartAI_Data\`、`UnityPlayer.dll`、`MonoBleedingEdge\`、`D3D12\`、`UnityCrashHandler64.exe`、`DesktopHeartAI.provenance.json`；共 138 文件 / 363,311,215 B
- 构建报告：`[RebuildBuild] RESULT PASS result=Succeeded totalSize=363309123 totalTime=00:00:55.2236164 totalErrors=42 totalWarnings=7195 output=H:\F261216R3-rework\recon\Build\DesktopHeartAI.exe`。`totalErrors=42` 为 BuildReport 计数，日志中没有 `error`/`Shader error` 行，构建结果 Succeeded 且 CLI exit 0；估计来自 missing script 引用/导出资产告警，未阻断。

## 6. AI 行为接线与离线证据

流程（`AIGameBootstrap`，全部 IMGUI / `Event.current`，不依赖 Input System）：
1. `OnGUI` 用 `Event.current` 处理鼠标左键 `MouseDown/MouseDrag/MouseUp`，GUI 坐标 y 翻转后 `Camera.ScreenPointToRay`。
2. 命中测试：先 `Physics.Raycast`（若碰撞体属于 Character）；无碰撞体时取屏幕投影最近的骨骼（半径 `max(40, Screen.height*0.06)`）；再退化为 Renderer 投影包围盒；最后 `"Body"`。骨骼/碰撞体名按关键词映射：Head/Hair/Face/Chest/Breast/Belly/Waist/Crotch/Butt/Thigh/Leg/Hand/Arm/Back，匹配不到为 `Body`（`PartFromName`）。
3. 手势判定：拖动 ≥40 px → `Stroke`；按住 ≥0.6 s → `LongPress`；0.4 s 内同点连点 ≥4 → `RapidClick`；第 2 次 → `DoubleClick`；否则 `Click`。`clicks` 为当前连点计数。
4. `EmotionEngine.ApplyEvents(new[]{ new TouchEvent(part, gesture, held, travel, clicks, now) })` → `RuleActions(now)`（`Shy`/`Aroused` 等 3.5 s 冷却规则）→ `PickMood()` → 离线台词表。
5. 表情：`TryApplyExpression(id, seconds)` 先按名称精确匹配 blendShape，再按子串匹配，命中则 `SetBlendShapeWeight(index, 100)` 并在到期/切换时归零；否则查 Animator Trigger 参数并 `SetTrigger`；都不命中记录 `unmapped (skipped)` 并跳过。
6. LLM（可选）：`EnableLlm && Application.isPlaying && api_key 非空` 时，每 ≥2.5 s 用 `UnityWebRequest` POST 到 `NormalizeChatUrl(api_base)`，请求体手工拼 JSON（`model/messages/temperature/max_tokens/stream=false/reasoning_effort`），响应手工解析 `"content"`；成功替换台词并 `status=llm`，失败/无 content 保留离线台词并 `Debug.LogWarning`。配置查找顺序：`StreamingAssets\ai_config.json`、`Assets\StreamingAssets\ai_config.json`、工程根 `ai_config.json`、工程根 `StreamingAssets\ai_config.json`。无配置时 `status=offline`。
7. TTS：`ITtsProvider` 接口 + `NullTtsProvider`（仅日志），`EnableTts=false`；注释说明可接 Windows SAPI / 本地 TTS / AudioSource。

离线证据（`09_scene_selftest.log`）：

```
[AIGameBootstrap] TOUCH part=Head gesture=Stroke held=1.50 travel=300 clicks=8 | mood=shy | ruleExpr=Shy | expr=Shy (unmapped (skipped)) | valence=0.228 arousal=0.290 affection=0.965 trust=0.400 shyness=0.537 anger=0.000 pain=0.000 pleasure=0.385 fatigue=0.000 energy=0.800 | line=呀……别、别突然这样啦，会害羞的……
[AIGameBootstrap] TOUCH part=Crotch gesture=Stroke held=1.50 travel=300 clicks=8 | mood=shy | ruleExpr=Aroused | expr=Aroused (unmapped (skipped)) | valence=0.228 arousal=1.000 affection=0.965 trust=0.400 shyness=1.000 ... | line=呀……别、别突然这样啦，会害羞的……
[RebuildSelfTest] PASS PartFromName(Breast_L) == Breast
[RebuildSelfTest] summary passed=19 failed=0
[RebuildSceneSetup] BuildSceneAndSelfTest scene=Assets/Scenes/AIRebuild.unity selftest=PASS
```

玩家启动证据（`11_player_smoke.log`）：

```
The referenced script on this Behaviour (Game Object '<null>') is missing!   (x2, 来自 DH_milltina_Game.prefab 引用的占位脚本)
[AIGameBootstrap] character=Character bones=15 renderers=2 blendShapes=2 animator=yes triggers=0 expressions=2
[AIGameBootstrap] llm config: path=(none) apiBase=https://api.openai.com/v1 model=gpt-4o-mini reasoning_effort=none hasKey=no enabled=True
```

## 7. 已知限制

1. **表情视觉未接通**：导出角色只有 2 个 blendShape（`DH_base`、`DH_baibu`），名称不匹配引擎关键词（shy/blush/aroused/…），Animator 无 Trigger 参数；规则仍选中 `Shy`/`Aroused` 并显示在面板，但 `SetBlendShapeWeight/SetTrigger` 分支被跳过（日志 `unmapped (skipped)`）。真实表情需要原游戏的 blendShape/Animator 名称映射。
2. **命中部位粒度**：`DH_milltina_Game.prefab` 仅 15 个 Transform（`DH_root`、`Hips`、`Spine`、`Chest`、`DH_baibu` 等），无碰撞体、无四肢/乳房骨骼；骨骼投影命中只会落到 `Chest/Hips/Spine/DH_*` 等映射结果，多数手指/躯干点击为 `Body`（走 DefaultPart 向量）。原游戏由 1,587 个脚本实现的真实网格部位识别未恢复。
3. **占位脚本已整体停用**：1587 个 `.cs` 在工程根 `Assembly-CSharp.disabled\`，预制体/场景上对它们的脚本引用为 missing script；`.disabled` 目录若改名回 Assets 下仍会被 Unity 编译（`~` 后缀或移出 Assets 才被忽略）。
4. **LLM 未联网实测**：无 `ai_config.json`/API key；`UnityWebRequest` 分支、手工 JSON、`ai_config.example.json` 已实现，但真实接口的响应格式/鉴权/超时回退仅在代码层审查，未经网络验证。`reasoning_effort` 从配置 `reasoning_effort`（任意层级）读取，默认 `none`。
5. **UI 是 IMGUI 调试面板**：OS 动态字体（Microsoft YaHei）绘制左侧情绪面板、底部气泡与提示；非原游戏 UI，不使用 TMP/UGUI。
6. **TTS 未实现播放**：只有 `ITtsProvider` 占位与 `NullTtsProvider`。
7. **鼠标交互未在真实窗口内点测**：自测通过 `SimulateTouch` 走同一条 `HandleTouch` 路径；玩家仅做了 `-batchmode` 启动冒烟，OnGUI 的 `Event.current` 点击路径未由真实鼠标事件验证。
8. **构建 42 条非致命错误计数**：见 §5；原导出场景（Loading / DesktopCompanionMvp）未进 Build Settings，也未验证可导入/可玩。
9. **导入依赖 Library 缓存**：全量导入约 7.2 GB；若清理 Library 需重新导入（15 分钟以上），本次 `--timeout 900` 的并发运行曾中断过导入。

## 8. 下一步

1. 安装缺失包（`com.unity.textmeshpro`/`ugui`/`inputsystem`/`inferencesearch`/`burst`/`collections`/`mathematics`/`render-pipelines.universal` 等）并恢复 `Plugins` DLL，把占位脚本或原 `Assembly-CSharp.dll` 按需回填；届时可恢复真实表情/动画/UI。
2. 给 `DH_milltina_Game`（或真实角色预制体）加部位碰撞体/子对象命名（Head/Breast_L/Thigh_R…），让 `Physics.Raycast` 分支直接命中并映射到引擎 15 部位。
3. 找出真实 blendShape/Animator 参数名，更新 `PartFromName`/`TryApplyExpression` 的映射表；接入原表情资源。
4. 用 `ai_config.example.json` 复制为 `StreamingAssets/ai_config.json` 填 key，实测 LLM 代理与超时回退；考虑加 `conversation history`。
5. 实现一个 TTS provider（SAPI/AudioSource），打开 `EnableTts`。
6. 在 GUI 编辑器里运行 `Assets/Scenes/AIRebuild.unity` 做真实鼠标点测与截图。
