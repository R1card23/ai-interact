# HOST_REPORT — DesktopHeartRebuild.Host 独立主机雏形（不依赖 Unity / BepInEx）

## 结论

| 项 | 结果 |
| --- | --- |
| 工程 | `H:\F261216R3-rework\recon\host\DesktopHeartRebuild.Host\DesktopHeartRebuild.Host.csproj`（net6.0，无 NuGet 依赖） |
| Release 构建 | **成功，0 警告 / 0 错误**（`H:\tools\dotnet6\dotnet.exe` 6.0.428，`build -c Release`，exit 0） |
| 产物 | `bin\Release\net6.0\DesktopHeartRebuild.Host.dll`（106,496 B，SHA256 `13E6AE3B4415327C91300B6B8AE20610555F49E4F550C90E12194D0A1B099602`）+ exe/pdb/runtimeconfig |
| `--selftest` | **PASS，89 断言全部通过，0 失败，exit 0**（自包含：只用临时夹具，跑完删除） |
| `--assets H:\F261216R3-rework\recon\export\raw --list` | 目录当时不存在（`recon\export` 存在但为空）→ 打印 `ASSETS SKIP ... not found`，空清单，exit 0 |
| 额外只读冒烟 | 对原游戏 `DesktopHeart_(DLsite)_Data` 扫描成功：29 文件 / 5,533,184,663 B（5.15 GiB），2 个 JSON 探测并解析成功 |
| 写入范围 | 仅 `H:\F261216R3-rework\recon\host\**` 与 `H:\F261216R3-rework\recon\HOST_REPORT.md`（另只读扫描了游戏 `_Data` 目录） |

## 交付物清单

| 文件 | 说明 |
| --- | --- |
| `recon\host\DesktopHeartRebuild.Host\DesktopHeartRebuild.Host.csproj` | .NET 6 控制台工程，`ImplicitUsings`/`Nullable`，无 PackageReference |
| `...\Program.cs` | CLI：`--selftest`、`--assets <dir> --list [--json]`、`--demo`、`--help` |
| `...\AssetManifest.cs` | 资源目录扫描（类别/扩展名直方图、字节统计、文本资源探测） |
| `...\ExpressionSelector.cs` | 10 维情绪 → 主情绪 + 表情 id（阈值对齐 sidecar `rule_rules`） |
| `...\DialogueService.cs` | 触摸→情绪→表达式/台词/动作计划，输出 `TurnResult` JSON 指令；reward_scene 互斥跳过 |
| `...\TtsStub.cs` | `ITtsSynthesizer` 接口 + `SilentWavTtsStub`（静音 PCM16/16 kHz/mono WAV） |
| `...\HostJson.cs` | 统一 JSON 选项（camelCase、CJK 不转义、null 省略） |
| `...\SelfTest.cs` | 89 条断言的自包含自检 |
| `...\Reconstructed\EmotionEngine.cs` `TouchRouter.cs` `TakeoverPolicy.cs` `ChatCompletionsRequest.cs` | 从 `ai_emotion\reconstructed` **逐字节复制**（仅加头部 PROVENANCE 注释），来源见下 |
| `recon\host\build_release.log` | Release 构建原始输出 |
| `recon\host\selftest_output.txt` | `--selftest` 完整输出（100 行，89 PASS / 0 FAIL） |
| `recon\host\assets_export_list.txt` | `--assets recon\export\raw --list` 输出（ASSETS SKIP） |
| `recon\host\assets_game_data_list.txt` | 对原游戏 `_Data` 的只读冒烟扫描输出 |
| `recon\host\demo_turns.json` | `--demo` 三轮 `TurnResult` JSON 示例 |
| `recon\host\README.md` / `TTS_INTEGRATION.md` | 工程说明与 TTS 接线说明 |

## 源码复用（provenance）

`Reconstructed\*.cs` 复制自 `H:\F261216R3-rework\ai_emotion\reconstructed\`：

- `EmotionEngine.cs`：10 维情绪、指数衰减（dt 上限 30s）、触摸冲量（held/travel/clicks）、同部位重复软上限、`RuleActions` 冷却/顺序、`PickExpression` 关键词匹配。
- `TouchRouter.cs`：事件窗口（8s 含边界）、同部位重复计数。
- `TakeoverPolicy.cs`：`BlockNative = AiMode && SuppressNative && !AllowAiDialogue`、`WithAiDialogue` 开窗/恢复。
- `ChatCompletionsRequest.cs`：`EmotionEngine` 依赖的 `ChatMessage` 类型；同时保留给后续 LLM 接线。

原件未改动；副本仅加两行头部注释。

## 构建

```
cd H:\F261216R3-rework\recon\host\DesktopHeartRebuild.Host
H:\tools\dotnet6\dotnet.exe build -c Release --nologo
```

```
已还原 ...（用时 161 ms）
DesktopHeartRebuild.Host -> ...\bin\Release\net6.0\DesktopHeartRebuild.Host.dll
已成功生成。
    0 个警告
    0 个错误
```

（首次构建时 `EmotionEngine.cs` 引用的 `ChatMessage` 不在工程内 → CS0246；补复制 `ChatCompletionsRequest.cs` 后通过。）

## --selftest 结果

```
H:\tools\dotnet6\dotnet.exe .\bin\Release\net6.0\DesktopHeartRebuild.Host.dll --selftest
engine=clean-room-csharp-1.0 dialogue=host-dialogue-1.0 tts=stub:silent-wav-pcm16
...
SELFTEST PASS assertions=89 failed=0
EXIT=0
```

分节与代表断言（完整 100 行见 `recon\host\selftest_output.txt`）：

| 分节 | 断言数 | 代表 PASS |
| --- | --- | --- |
| emotion core（复用源码） | 13 | `9th same-part touch adds fatigue 0.01`；`strong Head Stroke shyness exact (intensity 1.9)`；`repeat window inclusive at 8s`；`shyness decays toward baseline (tau=60s)` |
| full chain 触摸→情绪→决策→指令→JSON | 22 | `strong Head Stroke resolves mood=shy`；`rule-tier expression instruction Shy 3.5s`；`shy mood plans mini_action fidget`；`gate is open inside WithAiDialogue while say is emitted`；`rule cooldown suppresses a second rule-tier expression at t=1.0`；`CJK dialogue is not \u-escaped in JSON` |
| mood coverage | 18 | `strong Crotch Stroke resolves mood=aroused (largest threshold margin)`；`rule tier also emits Shy expression (sidecar candidate order)`；`aroused mood plans pose instruction`；`happy mood plans dance instruction`；`tired → mini_action doze_off`；`angry → mini_action turn_away`；`empty expression catalog emits no expression instruction` |
| takeover policy / reward_scene mutex | 14 | `default policy blocks native dialogue`；`WithAiDialogue opens the gate inside the callback and restores it after`；`reward_scene busy: motion instructions skipped`；`dialogue + expression still run while reward_scene is busy`；`same-turn mood action is skipped behind the new reward_scene`；`motion resumes after RewardSceneBusy is released (t=4.5, cooldown elapsed)` |
| TTS stub | 9 | `WAV length = 44-byte header + PCM16 samples`；`WAV header is 16 kHz mono PCM16`；`MaxSeconds clamps stub duration to 2.0s`；`stub writes a playable silent wav to the requested path`；`already-cancelled token throws OperationCanceledException before writing a WAV` |
| asset manifest（临时夹具） | 10 | `scanner counts 4 files`；`category histogram Text=2 Texture=1 Audio=1`；`hello.json probed: json object keys=3 [name,version,tags]`；`lines.yaml probed: yaml header + first lines`；`only text-like candidates are probed (png/ogg excluded)` |
| missing assets directory | 3 | `missing directory -> empty manifest with exists=false`；`null assets root -> empty manifest with exists=false`；缺失目录 note 说明 skip |

分节合计 13+22+18+14+9+10+3 = **89**，与 `SELFTEST PASS assertions=89 failed=0` 一致。

## 资源扫描

### 1) `recon\export\raw`（当时未导出）

```
> DesktopHeartRebuild.Host.dll --assets H:\F261216R3-rework\recon\export\raw --list
assets root : H:\F261216R3-rework\recon\export\raw
exists      : false
ASSETS SKIP : assets directory not found: H:\F261216R3-rework\recon\export\raw; empty manifest (skip)
EXIT=0
```

`recon\export` 目录已存在但 `Get-ChildItem` 为 0 文件，`recon\export\raw` 不存在；按要求说明并跳过，不影响 `--selftest` 通过。待 AssetRipper 导出落地后可直接重跑同一命令（支持 `--json` 输出版本）。

### 2) 额外只读冒烟：原游戏 `DesktopHeart_(DLsite)_Data`

```
assets root : ...\DesktopHeart_(DLsite)_Data
exists      : true
files       : 29
bytes       : 5533184663 (5.15 GB)
by category :
  Other                  13 files      81.90 MB
  UnitySerialized        10 files       5.07 GB
  Script                  4 files       1.80 MB
  Text                    2 files      34.17 KB
by extension (top 30):
  (none) 5, .dat 5, .assets 4, .dll 4, .ress 4, .json 2, .resource 2, .config 1, .ico 1, .info 1
text probes : 2
  [ok] RuntimeInitializeOnLoads.json (30399 B, json) :: json object keys=1 [root]
  [ok] ScriptingAssemblies.json (4595 B, json) :: json object keys=2 [names,types]
EXIT=0
```

说明：扫描为只读，仅对前 12 个文本候选各读至多 256 KiB；5.15 GiB 来自 `.resS`/`.assets`/`.dat` 等 Unity 序列化数据，未展开解析。`.config/.ico/.info/(none)` 未归入已知类别，计入 Other；`.resS` 按 OrdinalIgnoreCase 归为 UnitySerialized。

## 主机逻辑要点

- **情绪**：`EmotionEngine` 原样复用，同一实例跨轮保持状态；每轮 `ApplyEvents` 内先按 dt（上限 30s）指数衰减回基线，再加 part+gesture 向量 × intensity（1 + 0.5·held/1.5 + 0.25·travel/300 + 0.15·clicks/8，上限 2.5）；同部位 8s 窗口内超过 8 次触发 over 惩罚（fatigue +0.08·over、valence −0.05·over、anger +0.03·over）。
- **决策**：`ExpressionSelector.Decide()` 用与 sidecar 一致的阈值（anger≥0.55、shyness≥0.5、fatigue≥0.65、pleasure≥0.55 且 arousal≥0.45、valence≥0.45 且 arousal<0.35、valence≤−0.45）；多阈值同时命中取超出幅度最大者为主情绪（强 Crotch Stroke：aroused 0.45 > shy 0.075 → `aroused`）。表情优先 `PickExpression` 关键词匹配；中性回退 `Normal/Default/Neutral`，非中性无匹配且存在中性表情时回退之；空目录不发 expression。
- **指令**：与 sidecar 动作 kind 对齐：`say`、`expression`、`dance`、`pose`、`reward_scene`、`tool`、`mini_action`（`SupportedKinds` 常量，自检断言所有产出 kind 均在列）。`tool` 已登记，当前本地规则未产出，留给宿主执行器/LLM 扩展。
- **一轮 `BuildTurn(touch, now, requestRewardScene=false)`**：
  1. reward_scene 请求：槽空闲 → 发 `{"kind":"reward_scene","id":"reward_scene_default","seconds":6,"reason":"requested"}` 并置 `RewardSceneBusy=true`；已占用 → 记入 `skipped`（`mutex:reward_scene_busy`）。
  2. 表情：优先按 `emotion.RuleActions(now)` 返回顺序逐条发 `expression`（reason `rule-tier`，冷却/候选顺序沿用 sidecar）；没有规则触发时按主情绪发 `expression`（3.5s，reason `mood:<mood>:<keyword|neutral|fallback|none>`）。
  3. `say`：在 `TakeoverPolicy.WithAiDialogue` 回调内生成（`nativeGateOpenedDuringSay=true`，回调外 `nativeBlockedOutside=true`），文本来自本地分情绪台词库（neutral/happy/shy/angry/tired/aroused 各 3 句日语短句，游标轮换），`source="local-linebank"`。
  4. 动作计划：`shy→mini_action fidget`、`angry→mini_action turn_away`、`tired→mini_action doze_off`、`happy→dance dance_happy`、`aroused→pose pose_aroused`（4s）；`RewardSceneBusy` 时跳过并记 `skipped`（`mutex:reward_scene_busy`），台词/表情照常执行。
  5. 输出 `TurnResult`：version/now/touch/mood/moodReason/expression/snapshot/delta/instructions/skipped/nativeBlockedOutside/nativeGateOpenedDuringSay。
- **JSON 示例**（`demo_turns.json` 第一轮，Shy）：

```json
{
  "mood": "shy",
  "moodReason": "shyness=0.537>=0.500",
  "expression": "Shy",
  "snapshot": { "valence": 0.228, "arousal": 0.29, "affection": 0.965, "trust": 0.4, "shyness": 0.537, "anger": 0, "pain": 0, "pleasure": 0.385, "fatigue": 0, "energy": 0.8 },
  "instructions": [
    { "kind": "expression", "id": "Shy", "seconds": 3.5, "reason": "rule-tier" },
    { "kind": "say", "id": "line_shy_0", "text": "んっ……ちょっと、急に触らないでよ。", "reason": "mood:shy", "source": "local-linebank" },
    { "kind": "mini_action", "id": "fidget", "seconds": 4, "reason": "mood:shy" }
  ],
  "skipped": [],
  "nativeBlockedOutside": true,
  "nativeGateOpenedDuringSay": true
}
```

## TTS 预留

- 接口：`ITtsSynthesizer { string Name; bool IsStub; Task<TtsResult> SynthesizeAsync(TtsRequest, CancellationToken); }`，`TtsRequest(Text, VoiceId, Rate, OutputWavPath, MaxSeconds)`。
- 当前实现 `SilentWavTtsStub`：按 `0.15 + 0.075×字符数/rate` 秒（夹到 0.15–MaxSeconds）生成静音 WAV（PCM16、16 kHz、mono、44 字节头），可写往 `OutputWavPath`；取消令牌预先已触发时在写文件前抛 `OperationCanceledException`。
- 替换方式：实现 `ITtsSynthesizer`（edge-tts / Windows SAPI），传入 `new DialogueService(engine, tts: yourTts)`；详见 `recon\host\TTS_INTEGRATION.md`。`DialogueService` 会把 `say.Text` 交给宿主，宿主再调用 TTS 并把 `WavPath` 交给 Unity/播放器。

## 已知边界与后续

1. **导出资源未就绪**：`recon\export\raw` 当前不存在（`export` 为空目录），AssetManifest 只在自检临时夹具和原游戏 `_Data` 上验证过统计/探测；AssetRipper `Assets` 目录落地后直接重跑 `--assets <dir> --list` 即可。尚未实现贴图/音频/TextAsset 的内容导入与按 id 建索引。
2. **原型范围**：不含 Unity 运行时、窗口/渲染、音频播放与输入注入；本程序只负责读资源摘要 + 决策并输出指令 JSON，执行器留给后续宿主/Unity 侧。
3. **未接 LLM**：当前为纯本地规则 + 本地台词库；`ChatCompletionsRequest.cs` 已随工程复制可复用，但未发起任何网络请求。
4. **ExpressionSelector 的主情绪选取**：按阈值超出幅度取最大者（文档化的有意设计，便于强刺激优先 aroused）；规则层 `expression` 指令仍保持 sidecar 的候选顺序与 4s 冷却。
5. 未启动游戏、未修改 `ai_emotion/`、`game/`、`recon\export` 或其他 agent 目录。

## 复现命令

```powershell
$dn = 'H:\tools\dotnet6\dotnet.exe'
$proj = 'H:\F261216R3-rework\recon\host\DesktopHeartRebuild.Host'
& $dn build $proj -c Release
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --selftest
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --assets 'H:\F261216R3-rework\recon\export\raw' --list
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --assets '<AssetRipper>\Assets' --list --json
& $dn "$proj\bin\Release\net6.0\DesktopHeartRebuild.Host.dll" --demo
```
