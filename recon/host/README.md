# DesktopHeartRebuild.Host — 独立主机雏形（不依赖 Unity / BepInEx）

目标：用自写 .NET 6 控制台程序直接读取导出的资源目录，并在本地重新实现
「触摸 → 情绪 → 表情/台词/动作决策 → 指令 JSON」链路；TTS 与动作执行留出接口，
方便后续接到真实播放器或重新封装的 Unity 运行时。

## 目录

```
recon\host\
  README.md                                 本文件
  TTS_INTEGRATION.md                        TTS 接口接线说明
  DesktopHeartRebuild.Host\                 工程（net6.0, 无 NuGet 依赖）
    DesktopHeartRebuild.Host.csproj
    Program.cs                              CLI: --selftest / --assets <dir> --list [--json] / --demo
    AssetManifest.cs                        资源扫描 + 文本资源探测
    ExpressionSelector.cs                   情绪数值 → 主情绪 + 表情 id
    DialogueService.cs                      一轮对话→指令（say/expression/dance/pose/reward_scene/tool/mini_action）
    TtsStub.cs                              ITtsSynthesizer + SilentWavTtsStub（静音 WAV，PCM16/16k/mono）
    HostJson.cs                             统一 JSON 选项（camelCase, CJK 不转义, null 省略）
    SelfTest.cs                             89 条断言，自包含（仅用临时夹具，跑完删除）
    Reconstructed\                          从 ai_emotion\reconstructed 复制的 4 个文件（头部有 PROVENANCE 注释）
      EmotionEngine.cs  TouchRouter.cs  TakeoverPolicy.cs  ChatCompletionsRequest.cs
```

## 复用的重构源码（逐字节复制，仅加头部注释）

来源：`H:\F261216R3-rework\ai_emotion\reconstructed\`

| 文件 | 用途 |
| --- | --- |
| `EmotionEngine.cs` | 10 维情绪状态、衰减、触摸冲量、重复软上限、规则层 `RuleActions`、`PickExpression` |
| `TouchRouter.cs` | 触摸事件窗口、同部位 8s 重复计数 |
| `TakeoverPolicy.cs` | AI 模式 / 原生对话抑制开关，`WithAiDialogue` 窗口 |
| `ChatCompletionsRequest.cs` | `ChatMessage` 定义（`EmotionEngine` 依赖）；也为后续接 LLM 保留 |

## 主机新增逻辑

- **ExpressionSelector**：阈值与 sidecar 的 `rule_rules` 一致；多个阈值同时满足时取
  「超出阈值幅度最大」的情绪作为主情绪（强 Crotch Stroke → aroused 而不是 shy），
  主表情走 `EmotionEngine.PickExpression`，无匹配时回退 `Normal/Default/Neutral` 或空。
- **DialogueService.BuildTurn(touch, now, requestRewardScene)**：
  1. `EmotionEngine.ApplyEvents` 更新快照/增量（同一实例跨轮保持状态与衰减）；
  2. 先处理 `requestRewardScene`：槽空闲则发射 `reward_scene` 并置 `RewardSceneBusy`，
     已占用则记入 `skipped`（`mutex:reward_scene_busy`）；
  3. 表情指令：优先按 `RuleActions` 顺序发射（冷却/顺序沿用 sidecar），无规则触发时按主情绪发射；
  4. `say` 指令在 `TakeoverPolicy.WithAiDialogue` 回调里生成（`nativeGateOpenedDuringSay=true`），
     台词来自本地分情绪台词库（待机/开心/害羞/生气/困倦/动情各 3 句，确定性游标轮换）；
  5. 主动作计划：`shy→mini_action fidget`、`angry→mini_action turn_away`、`tired→mini_action doze_off`、
     `happy→dance dance_happy`、`aroused→pose pose_aroused`；`reward_scene` 占用时动作指令跳过并记入 `skipped`；
  6. 输出 `TurnResult` JSON（含 snapshot/delta/instructions/skipped/两处门控布尔）。
- **动作 kind** 对齐现有 sidecar：`say`、`expression`、`dance`、`pose`、`reward_scene`、`tool`、`mini_action`。
  `tool` 已在 `HostInstruction.SupportedKinds` 中登记，当前本地规则未产生该 kind，留给宿主执行器/LLM 扩展。
- **AssetManifest**：只读递归扫描给定根目录（AssetRipper 的 `Assets` 或 `recon\export\raw`），
  跳过重解析点/不可访问目录；按类别与扩展名统计数量与字节数；对前 12 个文本候选
  （json/yaml/yml/asset/txt/bytes/csv/tsv/xml/md/ini/cfg）各读至多 256 KiB 并尝试解析：
  JSON 输出顶层类型/键名，YAML/`.asset` 输出头部标记与前几行，检测到 NUL/控制字节则标为二进制跳过。
  目录缺失（或未给）时返回 `exists=false` 的空清单并给出 `ASSETS SKIP` 说明，退出码仍为 0。

## 运行

```powershell
$dn = 'H:\tools\dotnet6\dotnet.exe'
$proj = 'H:\F261216R3-rework\recon\host\DesktopHeartRebuild.Host'
& $dn build $proj -c Release
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --selftest
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --assets 'H:\F261216R3-rework\recon\export\raw' --list
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --assets '<AssetRipper>\Assets' --list --json
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --demo
```

## 产物

- `..\build_release.log`、`..\selftest_output.txt`（89 PASS / 0 FAIL）
- `..\assets_export_list.txt`（export\raw 尚不存在 → ASSETS SKIP）
- `..\assets_game_data_list.txt`（对原游戏 `DesktopHeart_(DLsite)_Data` 的只读冒烟扫描）
- `..\demo_turns.json`（三轮 TurnResult 示例）
- `..\HOST_REPORT.md`（汇总报告）

## 后续接入点

1. **资源**：AssetRipper 导出落地后重新跑 `--assets ... --list`，由 `AssetManifest` 扩展到
   按类型构建索引（TextAsset JSON → 台词/触发配置；Texture → 表情 id 映射；Audio → 语音片段）。
2. **TTS**：实现 `ITtsSynthesizer`（edge-tts / Windows SAPI），替换 `DialogueService` 构造参数；
   详见 `TTS_INTEGRATION.md`。
3. **播放/执行器**：读取 `TurnResult.Instructions`，按 `kind` 分派到动画/表情/音效/台词展示；
   `RewardSceneBusy` 与宿主动作占用状态保持同步，`say` 的 `nativeGateOpenedDuringSay` 可映射回 Unity 补丁门控。
4. **LLM（可选）**：`Reconstructed\ChatCompletionsRequest.cs` 已可构造 OpenAI 兼容请求；
   把 `EmotionEngine.TakePendingLlmEvents()` 的触摸队列发给模型、用 `ApplyDelta` 回灌情绪即可。
