# AI 接管侧车 ↔ 插件 ↔ 原生命令契约

适用范围：`H:\F261216R3-rework\ai_emotion`（只读参考，未修改）。

## 1. 数据流

```text
DesktopHeart native
  ├─ CharacterTouchController.Emit (Prefix TouchEmitPatch)
  │    └─ AIEmotionBehaviour.OnGameTouch(part,gesture,held,travel,clicks)
  │         └─ 队列 -> POST /tick events[]
  ├─ /session：SendSessionOnce 读原生控制器
  │    └─ availableExpressions/currentExpression/availableDances/availablePoses/
  │       availableRewardScenes/availableMiniActions/availableTools/
  │       availableContentModes/availablePhotoSizes
  └─ 侧车 /reply {actions:[...]} -> ExecuteAction(a)
       ├─ expression/priority/clear_priority/reset_expression/blink
       ├─ say -> DesktopCompanionPresentationController.ShowDialogue(text)
       ├─ dance/stop_dance -> DanceController
       ├─ pose/stop_pose -> PoseController
       ├─ reward_scene/stop_reward -> RewardSceneController
       ├─ tool -> MouseGestureActionDispatcher
       ├─ mini_action -> MiniActionController.TryRunByPlayer(kind,false)
       ├─ content_mode -> MouseGestureActionDispatcher.SetContentMode
       ├─ photo -> MouseGestureActionDispatcher.TakePhoto(size)
       └─ stop_all -> RequestFinish + StopDance + StopPose
```

## 2. 会话字段来源（插件）

| 字段 | 来源 | 规则 |
|---|---|---|
| `availableExpressions` | 表达式数据库 `All` 的 `ExpressionId` | 非空去重；Session 派发时快照 |
| `currentExpression` | `CharacterExpressionController.CurrentExpressionId` | 空则 `""` |
| `availableDances` | `unlockedItemIds` 中 `dance_*` + 存档 `unlockedDanceIds` | MergeUnique |
| `availablePoses` | `unlockedItemIds` 中 `pose_*` + 存档 `unlockedPoseIds` | MergeUnique |
| `availableRewardScenes` | `unlockedItemIds` 中 `reward_*` + `unlockedRewardSceneIds` | 合并候选后逐个 `RewardSceneController.IsUnlocked` 过滤；测试专用兜底见 `AIEmotionBehaviour.cs` 456-483 |
| `availableMiniActions` | `Enum.GetNames(MiniActionKind)` | 12 项 |
| `availableTools` | 插件静态 `ToolNames` | 12 项（含 Bandage） |
| `availableContentModes` | `Enum.GetNames(ContentMode)` | Safe/Sexy/Adult |
| `availablePhotoSizes` | `Enum.GetNames(PhotoShotSize)` | FullBody..Butt |

## 3. 动作 → 原生 API

| kind | 载荷 | 原生调用 | 关键门/备注 |
|---|---|---|---|
| `expression` | id, seconds | `expr.ApplyTemporaryExpressionById(id, seconds)` | 默认 3s；侧车 clamp 0.5..30；原生最小 0.05s；disabled/缺失返回 false |
| `priority` | id, seconds | `expr.SetPriorityExpression("ai", id)` | 成功后插件记住 `priorityUntil`，到期自动 Clear |
| `clear_priority` | — | `expr.ClearPriorityExpression("ai")` | owner 固定 `"ai"` |
| `reset_expression` | — | `expr.ResetExpression()` | 清临时 + 优先级 + 回基础表情 |
| `blink` | — | `expr.TriggerBlink()` | 仅设开始时间 |
| `say` | text | `presentation.ShowDialogue(text)` | 临时 `AllowAiDialogue=true`；无语音、无表情同步 |
| `dance` | id | `dance.StartDanceOnce(id,"ai")` | 依赖已解锁/定义存在并抢到 Dance 模式 |
| `stop_dance` | — | `dance.StopDance()` | |
| `pose` | id | `pose.ApplyPose(id)` | |
| `stop_pose` | — | `pose.StopPose()` | |
| `reward_scene` | id | `rewardSceneController.Play(id,true,0,false,"ai",false)` | 失败先 `modeController.ForceNormal()` 重试一次；仍失败 0.7s 后自动重试最多 8s |
| `tool` | name | 见 `AIEmotionBehaviour.TryExecuteTool` | 枚举外跳过；要求 dispatcher 存在 |
| `mini_action` | action | `miniActionController.TryRunByPlayer(kind,false)` | `askRepeatOnFinish=false` |
| `content_mode` | mode | `gestureDispatcher.SetContentMode(mode,"ai")` | 枚举校验 |
| `photo` | size | `gestureDispatcher.TakePhoto(size)` | 枚举校验 |
| `stop_reward` | — | `rewardSceneController.RequestFinish()` | |
| `stop_all` | — | `RequestFinish` + `StopDance` + `StopPose` | |

## 4. 独占/互斥与接管门

- `IsExclusiveAction(kind)`：`reward_scene, dance, pose, tool, mini_action, content_mode, photo`。当 `RewardSceneBusy()`（`RewardSceneController.IsPlaying` 或 1.5s 保护窗）时跳过。
- 模型控制动作（`IsModelGatedAction`）在 `AiMode=false` 时跳过；`say` 的放行由 `AllowAiDialogue` 临时打开。
- 原生抑制补丁：`NativeSuppressionPatches`/`TouchEmitPatch` 覆盖 `TouchRecognized`、`RequestVoice`、`ShowDialogue`、`CompanionVoiceLine.Say/SayShown` 等；`TakeoverPolicy` 维护门控真值表。
- `reward_scene` 诊断行包含：`unlocked`、`requiredCostume/costumeOk`、`requiredAffection/currentLevel`、`inviteBlocks`、`mode`。重写 MVP 时保留同样日志，能复用已有排障经验。

## 5. 侧车与协议

- 侧车：`sidecar\emotion_server.py`，HTTP 端点为 `/session`、`/tick`、`/reply`（以及健康检查，具体见源码）；配置 `sidecar\config.json`。
- 情绪向量 10 维：`valence, arousal, affection, trust, shyness, anger, pain, pleasure, fatigue, energy`（`EMOTION_KEYS`）。
- 规则/LLM 输出映射：`kind` 同上；LLM JSON 字段 `say/expression/dance/pose/seconds/priority/blink/reward_scene/tool/mini_action/content_mode/photo` → 侧车再拆成 action 列表。
- `ChatCompletionsRequest`（重建侧）与侧车使用 OpenAI 兼容 `/chat/completions`；`NormalizeChatUrl` 处理 base URL 尾缀。
- 契约边界：侧车的 `say` 只显示文本；原生语音动作由游戏原生调用或插件补丁控制，AI 不直接提交 AudioClip。

## 6. 最小回归用例

1. `/session` 返回 9 个字段，且 `availableRewardScenes ⊆` 真实 IsUnlocked 集合。
2. `expression` → `priority` → 到点自动 clear；`reset_expression` 回基础。
3. `say` 显示气泡；AI 接管时原生 `CompanionVoiceLine` 被抑制。
4. `reward_scene` 在未解锁/缺服装/InviteSex 持锁/模式被占时全部返回 false，并在 diagnose 日志可区分。
5. `stop_all` 停止三类播放；`RewardSceneBusy` 期间独占动作被跳过。
6. `mini_action` 传未知枚举被跳过且不抛异常；`photo` 非法尺寸跳过。

证据文件：
- `H:\F261216R3-rework\ai_emotion\plugin\AIEmotionBehaviour.cs`（第 438–514、644–703、738–1016 行）
- `H:\F261216R3-rework\ai_emotion\sidecar\emotion_server.py`
- `H:\F261216R3-rework\ai_emotion\reconstructed\*.cs`
