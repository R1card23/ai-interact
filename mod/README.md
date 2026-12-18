# DesktopHeart AI Emotion / Takeover（F261216R3）

面向《デスクトップハート ～PCに住んでる、お着替えっちな彼女～》(DesktopHeart_(DLsite), Unity 6000.0.67f1 IL2CPP) 的 AI 接管 Mod：
玩家每次触摸 → 游戏触摸事件 → Sidecar 内感受状态 + OpenAI Chat Completions 兼容 LLM → 由 AI 选择动作/语言 →
回写游戏（对话框气泡显示 AI 台词、切换表情、跳舞/姿势、眨眼等）。带一个 AI 模式开关；关闭时游戏原生预设照常工作。

## 1. 目录

```
H:\F261216R3-rework\ai_emotion\
├─ plugin\                         BepInEx 6 IL2CPP 插件源码（C#，已构建）
│  ├─ Plugin.cs                    配置入口、启动侧车、Harmony PatchAll、注入 Behaviour
│  ├─ AIEmotionBehaviour.cs        触摸采集、100ms tick、/session、执行 AI 动作、F9 开关、自测
│  ├─ TouchEmitPatch.cs            Harmony patch CharacterTouchController.Emit 采集触摸
│  ├─ NativeSuppressionPatches.cs  AI 模式下抑制游戏预设台词/语音/气泡/独白
│  └─ bin\Release\DesktopHeart.AIEmotion.dll   构建产物
├─ sidecar\
│  ├─ emotion_server.py            HTTP 服务(127.0.0.1:8765)：情绪状态机 + 规则 + LLM 异步调用 + 动作队列
│  └─ config.json                  API 入口配置（api_base / api_key / model / persona / 情绪参数）
├─ tests\                          test_sidecar.py、mock_openai.py、e2e_verify.py、e2e_report.md 等
├─ reconstructed\                  可编译运行的纯 C# 等价逻辑重建工程（dotnet 6，自测 93/93 PASS）
├─ decompiled\                     关键函数反汇编(asm/) + key_functions.md + SOURCE_REBUILD_PLAN.md
├─ tools\decompile\                Ghidra 种子(109,313 行)、disasm_key_functions.py、Ghidra 使用说明
└─ metadata\                       反编译中间产物（对话/语音/抑制点 API 清单等）
```

游戏克隆（安装并跑通验证的环境）：`H:\F261216R3-verify`（含 BepInEx 6.0.0-be.793 + 生成的 interop）。
原始游戏目录未改动。

## 2. 安装

1. 游戏目录安装 BepInEx 6 IL2CPP（本项目使用 `BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.793`），首次启动生成 `BepInEx\interop`。
2. 复制 `plugin\bin\Release\DesktopHeart.AIEmotion.dll` 到 `BepInEx\plugins\`。
3. 复制 `sidecar\emotion_server.py` 和 `sidecar\config.json` 到 `BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\`。
   （插件 `AutoStartSidecar=true` 时会自动用 `python` 启动它；也可把 `PythonExe` 配成绝对路径，或手动运行 `python emotion_server.py`。）
4. 填 API：编辑 `BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\config.json`：
   - `openai.api_base`: `https://api.openai.com/v1` 或任意 OpenAI Chat Completions 兼容网关（带 `/v1`、`/chat/completions` 或根地址都能归一化）
   - `openai.api_key`: 你的 key（留空也可用环境变量 `OPENAI_API_KEY`；`OPENAI_BASE_URL` / `OPENAI_MODEL` 可覆盖地址/模型）
   - `openai.model`、`temperature`、`max_tokens`、`timeout_seconds`、`json_mode`、`extra_headers`、`extra_body`
5. 进游戏后自动生效（侧车健康检查可达则不会重复启动）。

## 3. 开关与配置（`BepInEx\config\com.pinkpenguin.desktopheart.aiemotion.cfg`）

| 节/键 | 默认 | 作用 |
|---|---|---|
| `[General] Enabled` | `true` | 插件总开关 |
| `[General] ServerUrl` | `http://127.0.0.1:8765` | Sidecar 地址 |
| `[General] AutoStartSidecar` / `PythonExe` / `SidecarScript` / `SidecarConfig` | `true` / `python` / 空 / 空 | 自动启动侧车 |
| `[General] TickIntervalMs` | `100` | 事件批量上报间隔 |
| `[AI] AiMode` | `true` | **AI 接管模式开关**。`false`：预设照常；`true`：AI 接管语言/表情/舞姿并抑制预设台词语音 |
| `[AI] SuppressNativeLanguage` | `true` | AI 模式下抑制原生台词气泡/语音/独白/预设对话反应 |
| `[AI] ToggleHotkeyEnabled` | `true` | 游戏内按 **F9** 切换 `AiMode`（InputSystem，写回 cfg；BepInEx 配置热重载，也可直接改文件） |
| `[Debug] SelfTestTouch` | `false` | 场景就绪后合成一次触摸，验证 触摸→侧车→LLM→动作 全链 |

当前存档有 164 个可用表情；`unlockedDanceIds` 当前为空(0)、`unlockedPoseIds` 为 1，插件会把它们随 `/session` 发给侧车。

## 4. 收发协议与动作

插件 → 侧车:
- `POST /session` `{availableExpressions, availableDances, availablePoses, currentExpression}`
- `POST /tick` `{time, events:[{part,gesture,held,travel,clicks,t}], state:{expression,affectionLevel,affectionPoints,aiMode}}`（每 100ms）
- `GET /health`、`GET /state`（含 `emotion`、`available*`、`llm_calls`、`last_llm_error`、`aiMode`）；`POST /reset`

侧车 → 插件（`/tick` 响应 `actions[]`）:
- `{"kind":"say","text":"..."}` → 插件用 `DesktopCompanionPresentationController.ShowDialogue(text)` 显示 AI 对话气泡（当前无 TTS 时的文字回复）
- `{"kind":"expression","id":"Shy","seconds":3.5}` → `CharacterExpressionController.ApplyTemporaryExpressionById`
- `{"kind":"priority","id":"...","seconds":6}` → `SetPriorityExpression("ai", id)` 定时清除
- `{"kind":"blink"}` / `clear_priority` / `reset_expression`
- `{"kind":"dance","id":"..."}` → `DanceController.StartDanceOnce(id, "ai")`；`stop_dance`
- `{"kind":"pose","id":"..."}` → `PoseController.ApplyPose(id)`；`stop_pose`

LLM 输出 JSON（OpenAI Chat Completions `choices[0].message.content`）：
```json
{"emotion_delta":{"shyness":0.15,"anger":0.0},
 "say":"一句简短回应","expression":"Shy","seconds":3.5,
 "priority":false,"blink":false,"dance":null,"pose":null}
```
- `expression` 必须在 `availableExpressions` 内；`dance`/`pose` 必须在各自可用列表内才被侧车接受。
- `state.aiMode=false` 时侧车只更新情绪，不产生/不排队任何动作（返回 `actions: []`）。
- 情绪向量：`valence, arousal, affection, trust, shyness, anger, pain, pleasure, fatigue, energy`（触摸部位/手势/强度冲击 + 指数衰减 + 同部位过频疲劳；详见 `sidecar/emotion_server.py` 的 `emotion` 配置）。

AI 模式下被抑制的原生入口（Harmony Prefix，见 `NativeSuppressionPatches.cs`）：
`DesktopCompanionPresentationController.ShowDialogue(string)`、`ShowDialogue(string,AudioClip,VoiceCategory,float)`、`ShowDialogueFor`、
`CompanionVoiceLine.Say / SayShown / SayOneOf`、`CharacterReactionAudioController.RequestVoice(AudioClip,VoiceCategory,float)`、
`ReactionMonologueController.TrySpeak`、`ConversationReactionSpeaker.Say` 两个重载。
AI 自己的气泡经由 `AllowAiDialogue` 标志放行。

说明：
- 本次“接管语言”= 文字气泡由 AI 生成；语音（TTS→AudioClip）作为后续扩展点，当前没有 TTS 时用对话框文字回复（按需求）。
- 原生触摸物理反馈/抖动与部分动画状态未被完全抑制（避伤游戏状态与好感结算）；AI 表情/舞姿/气泡在其上覆盖/接管。
- 存档可用舞蹈为 0、姿势为 1（来自当前存档），所以实际可选的 dance/pose 目前很少；到时换有更多解锁的存档即可自动带入。

## 5. 验证

`tests\e2e_report.md`：**PASS**（29s 就绪，日志零错误；见报告逐项证据）。
- `Harmony patches applied (CharacterTouchController.Emit).`
- `Session sent, available expressions: 164, dances: 0, poses: 1`
- `SelfTest: Emit(part=Breast, gesture=Click) called.`
- `AI emotion {...arousal:0.576, shyness:0.448...}`（触摸后情绪真的变化）
- 侧车 `LLM ok: actions=3`；mock 收到 `/v1/chat/completions`，`Authorization: Bearer test-key`，`model=mock-model`
- `AI expression 'Shy' 3.5s => True`、`AI expression 'Aroused' 3.5s => True`
- `[AI] もう、そこばっかり触らないで…` → `AI say shown in dialogue bubble: True`
- 测试后进程全部停止、存档已恢复原状。
- 侧车单测 `python tests\test_sidecar.py` 通过（含 dance/pose 接受、aiMode=false 不产生动作、aiMode=true 恢复）。

## 6. 反编译 / 等价源码 / 重编译

- `reconstructed\`：纯 C# (net6.0) clean-room 等价逻辑重建工程（`EmotionEngine`、`TouchRouter`、`TakeoverPolicy`、`ChatCompletionsRequest` + 自测 `Program`）。
  `dotnet build -c Release` 0 错误 0 警告，运行自测 93/93 PASS（`reconstructed\build_test.txt`）。
- `decompiled\key_functions.md` + `decompiled\asm\*.asm`：用 Capstone 对 20 个关键函数线性反汇编并做静态分析
  （Emit、CompanionVoiceLine.Say/SayShown/SayOneOf、Presentation.ShowDialogue×2/ShowDialogueFor、ConversationReactionSpeaker.Say×2、
  RequestVoice×2、CharacterExpressionController 各方法等）；结论均标注为静态推断。
- `decompiled\SOURCE_REBUILD_PLAN.md`：从 IL2CPP 到可重编译源码的路线与边界：原生 DLL 不能 1:1 重编译回 Unity 工程；
  可走“元数据骨架(dump_skeleton.cs) + interop 反射签名 + Ghidra 伪代码 + AssetRipper 资源 → 在 Unity 重写脚本层”，或等价逻辑重建（本工程即样例）。
- `tools\decompile\`：Ghidra 种子已生成（`ghidra_seeds.txt`，109,313 行，30.5s）；单函数 Ghidra 反编译尝试在约 10m52s 时未返回被限时中止（详见 `decompiled\ghidra_attempt.md` 与 `tools\decompile\README.md` 的后续命令）。
- 插件自身即“从源码重编译”的产物：`plugin\*.cs` → `H:\tools\dotnet6\dotnet.exe build ... -c Release`。

## 7. 后续扩展点

1. TTS 语音接管：侧车增加 `tts`（如 edge-tts/SAPI 生成 wav）→ 插件用 `UnityWebRequestMultimedia.GetAudioClip` 加载 wav，
   配合 `DesktopCompanionPresentationController.ShowDialogue(text, clip, VoiceCategory.UserAction, 1f)` 播出（接口已确认存在）。
2. 原生动画/反应的更细粒度抑制（如 `CharacterReactionController` 内部 click 反应动画入口）与按需放行。
3. 侧车多轮记忆/长期人格持久化与更丰富的动作集（会话列表已预留 dance/pose）。

---

## 8. 实测可用配置（网关 / hy4flash-free / 关思考）

`sidecar\config.json` 已填入实际网关（`sidecar\config.example.json` 是去敏模板）：
- `openai.api_base`: `https://sbjrc.duckdns.org/v1`（Chat Completions 可用；`/v1/models` 返回 `hy4flash-free`、`deepseek-v4.1-flash`）
- `openai.model`: `cn:hy4flash-free`（网关接受；实际响应 model 字段为 `hy4-flash-free`）
- `openai.api_key`: 在本地 config.json 填写（不入库；也可用环境变量 `OPENAI_API_KEY` 覆盖）
- **关思考**: `openai.extra_body = {"reasoning_effort": "none"}`。实测 baseline `reasoning_tokens=57` + `reasoning_content`；加该参数后 `reasoning_tokens=0`、无 `reasoning_content`，响应约 2 秒
- `openai.json_mode = true`（该网关支持 `response_format: {"type":"json_object"}`），`max_tokens=260`，`timeout_seconds=45`，`llm.min_interval_seconds=1.5`
- 说明: 用户给的 config 文本里 `wire_api = "responses"` 是某个客户端的用法；同一 base_url 下 `/v1/chat/completions` 实测可用，侧车走 Chat Completions。

实测记录：
- `tests\live_api_test.py` / `tests\live_api_result.txt`（真实 API 直连侧车）：两轮触摸
  - Breast/Stroke → 情绪 arousal 0.1→0.865，LLM 动作 `say “……突然摸那里，心跳都乱掉了。” + 表情 Blush/Shy + pose p1 + blink`
  - Head/Click → LLM 动作 `say “轻轻敲额头…是在提醒我发呆吗？” + 表情 Smile/Shy + pose p1 + blink`
  - 侧车日志 `LLM ok: actions=4`（`reasoning_effort=none` 生效，无思考输出）
- `tests\live_game_e2e_result.txt`（真实 API + 游戏内 SelfTestTouch，插件 DLL SHA256 `4559bb72a6336f9a520a3ffec31f52d1d2bb4bfac43a803ce3dbb9955d243144`）：
  `Session sent, available expressions: 164, dances: 0, poses: 1` → `SelfTest: Emit(part=Breast, gesture=Click) called.`
  → `AI expression 'Aroused' 3.5s => True`、`AI expression 'Shy' 3s => True`、`AI say shown in dialogue bubble: True`；无错误日志；测试后存档恢复。
