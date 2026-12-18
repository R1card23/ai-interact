# DesktopHeart 游戏逻辑规格（GAME_LOGIC_SPEC）

版本：2026-12-18（game-spec-writer，基于本机静态证据）
适用目标：`DesktopHeart_(DLsite)`，Unity 6000.0.67f1，IL2CPP metadata 31.1，`GameAssembly.dll` + `global-metadata.dat`。
用途：作为重写/MVP 拆解、接口对齐、回归验证的唯一主规格；第 11 节给出优先级。

## 0. 证据、置信度与阅读方法

### 0.1 证据来源

| 来源 | 路径 | 用途 |
|---|---|---|
| IL2CPP 元数据证据 | `H:\F261216R3-rework\evidence\F261216R3-il2cpp-evidence.json`（UTF-16，96 MB） | 类型/方法/字段/字符串、方法 RVA 表 |
| 全量声明 | `H:\F261216R3-rework\recon\decompiled\il2cppdumper\dump.cs` | 类字段偏移、方法签名、RVA |
| 逐方法 ISIL | `H:\F261216R3-rework\recon\decompiled\cpp2il_isil\IsilDump\Assembly-CSharp\DesktopCompanionMvp\*.txt` | 方法级 x86 与降级 IL；本规格对关键函数的重建依据 |
| 关键函数反汇编分析 | `H:\F261216R3-rework\ai_emotion\decompiled\key_functions.md` | Emit、表情、对白、声线仲裁等已分析结论 |
| 元数据调查 | `H:\F261216R3-rework\ai_emotion\metadata\*.txt` | 工具分发器、RewardSceneController、TryEnter 等 |
| AI 接管侧实现 | `H:\F261216R3-rework\ai_emotion\plugin\AIEmotionBehaviour.cs`、`sidecar\emotion_server.py` | 原生 API 的调用顺序、可用 ID 来源、动作契约 |
| 本次补充反汇编 | `recon\spec\_disasm.py` 输出；原始提取见第 0.4 节 | ModeController.Priority、InviteSex.BlocksSceneSwitch、RewardScene.IsUnlocked/MeetsRequirements 等 |

### 0.2 置信度标签

- **[E] 证据直接可见**：来自反汇编/IL 常量、字段偏移、枚举值或方法签名。
- **[P] 伪代码重建**：控制流来自真实反汇编，但局部变量名、语义为推断。
- **[I] 推断**：由字段、调用图、命名与插件行为反推，尚无逐指令验证。
- **[U] 未知**：当前证据不足，重写时优先保证接口形状和可观测行为一致。

### 0.3 RVA 约定

本规格 RVA 均相对 `GameAssembly.dll` 映像基址（`0x180000000`）。例：`0x607460` 即 VA `0x180607460`。共享泛型/仅包装方法会指向相同 RVA。

### 0.4 本次生成的辅助证据

- `recon\spec\class_extract2.txt`：44 个目标类的 dump 原文（字段/签名/RVA）。
- `recon\spec\enum_extract.txt`：关键枚举值。
- `recon\spec\ai_takeover_contract.md`：AI 侧车→插件→原生的完整动作契约。
- `recon\spec\rebuild_mvp_checklist.md`：MVP 任务拆分与验收点。

## 1. 触摸输入管线：Emit / TouchRecognized → Reaction

### 1.1 职责

把桌面窗口的指针输入转换为“哪个身体部位、哪种手势、位置、时长、位移、连击数”的结构化事件，再路由到两类反应：

1. **普通触摸反应**：动作、表情、语音、对白、镜头/视线、抖动（`CharacterReactionController`）。
2. **点击专属反应/点击训练**：按部位从 `CharacterClickReactionDatabase` 取条目，可能改变服装/敏感度/阶段（`TryClickReaction`）。

### 1.2 关键类与 RVA

| 类型 | 角色 | 关键方法（RVA） |
|---|---|---|
| `CharacterTouchController` | Unity 指针输入 → 手势识别 → 事件发射 | `Update 0x608D90`、`RegisterClick 0x607CE0`、`FlushPendingSingleClick(bool) 0x607670`、`TryGetBodyPart 0x6087B0`、`Emit 0x607460`、`IsTouchAllowed 0x607B40` |
| `CharacterTouchEvent` | readonly struct 事件 | 字段 `bodyPart, gesture, screenPosition, worldPosition, hitCollider, heldSeconds, travelPixels, clickCount`；`get_BodyPartType 0x609520` |
| `CharacterTouchGesture` | 枚举 | `Click=0, DoubleClick=1, LongPress=2, Stroke=3, RapidClick=4` [E] |
| `CharacterBodyPartType` | 枚举 | `Head=0,Face=1,Chest=2,Waist=3,Buttocks=4,Thigh=5,Leg=6,Hair=7,Breast=8,Belly=9,Crotch=10,Hand=11,Butt=12,Back=13,Arm=14` [E] |
| `CharacterReactionController` | 触摸反应总控、点击反应、语音/表情/对白副作用 | `HandleTouchRecognized 0x598010`、`TryReact 0x5AE300`、`TryReactCore 0x5ADBF0`、`TryClickReaction 0x5AAC80` |
| `CharacterTouchReactionMix` | 按部位/手势/内容等级加权选反应 | `Rebuild 0x60A3E0`、`Pick 0x60A050` |
| `CharacterClickReactionDatabase` | 点击反应条目（Inspector/TSV/资源） | `GetCandidates 0x54AD50`、`EnsureRuntimeData 0x54AB60`、`MergeWithTsvOverrides 0x54AE90` |

### 1.3 调用流程伪代码

```csharp
// CharacterTouchController：交互控制器上报指针候选
void HandlePointerCandidateStarted(Vector2 screenPos) {
    if (!IsTouchAllowed()) return;                 // [I] 还有 click-only 模式
    pressedPart = RaycastBodyPart(screenPos);      // TryGetBodyPart；失败则不做手势
    if (pressedPart == null) return;
    pressTime = Now; previousScreenPosition = screenPos;
    accumulatedTravel = 0; longPressEmitted = strokeEmitted = false;
    pointerCandidateActive = true;
}

void HandlePointerCandidateReleased(Vector2 screenPos, float held, float travelPixels) {
    // 手势优先级由字段与 Emit 调用点重建：
    if (travelPixels >= strokeMinimumTravelPixels && held >= strokeRepeatSeconds)
        Emit(part, Stroke, screenPos, held, travelPixels, 1);
    else if (held >= longPressSeconds && travelPixels <= longPressMaximumTravelPixels)
        Emit(part, LongPress, screenPos, held, travelPixels, 1);
    else if (travelPixels <= clickMaximumTravelPixels)
        RegisterClick(part, screenPos, held, travelPixels);   // 单/双/连击判定
    ResetGestureState();
}

void RegisterClick(part, screenPos, held, travel) {
    recentClickTimes.RemoveAll(t => now - t > rapidClickWindow);
    recentClickTimes.Add(now);
    int count = recentClickTimes.Count;
    if (count >= rapidClickMinimumCount) {
        Emit(part, RapidClick, screenPos, held, travel, count);
        recentClickTimes.Clear();
        return;
    }
    if (deferClickForDoubleClick) {
        pendingClickPart = part; pendingClickTime = now;
        pendingClickHeldSeconds = held; pendingClickTravelPixels = travel;
        pendingClickScreenPosition = screenPos;
    } else {
        Emit(part, Click, screenPos, held, travel, 1);
    }
}

void FlushPendingSingleClick(bool force) {
    // 延迟窗口结束后若没有第二击，才以 Click(1) 发出；双击事件当前没有订阅者。
    if (!force && now - pendingClickTime < doubleClickWindow) return;
    if (pendingClickPart != null)
        Emit(pendingClickPart, Click, pendingClickScreenPosition,
             pendingClickHeldSeconds, pendingClickTravelPixels, 1);
    pendingClickPart = null;
}

void Emit(part, gesture, screenPos, held, travel, clicks) {      // RVA 0x607460，逐指令验证
    if (part == null) return;
    if (!IsTouchAllowed()) {
        if (clickOnlyAllowance == null || !clickOnlyAllowance())
            return;
        if ((gesture & ~RapidClick) != 0) return;                // 只放行数值 4 的 RapidClick
    }
    Vector3 world = ResolveWorldPosition(part, screenPos, out Collider hit);
    var cb = TouchRecognized; if (cb == null) return;
    cb(new CharacterTouchEvent(part, gesture, screenPos, world, hit,
        Math.Max(0f, held), Math.Max(0f, travel), Math.Max(1, clicks)));
}
```

`IsTouchAllowed()` 的位置：在 `Emit` 之前只做“是否追踪指针”的快速检查，在 `Emit` 内再检查一次；`clickOnlyAllowance` 是 `Func<bool>`，供“只允许点击”的场景（例如某些 UI/模式下）使用。[E/P]

```csharp
// CharacterReactionController.HandleTouchRecognized -> TryReact
void HandleTouchRecognized(CharacterTouchEvent e) {
    TryReact(e);   // 0x5AE300，唯一调用点 0x598010
}

bool TryReact(CharacterTouchEvent e) {                            // 0x5AE300：反汇编主路径已核对
    if (e.Gesture == Click && GamePhotoInvite.TryAccept(Time.unscaledTime))
        return true;                                              // 拍照邀请消费本次点击，不进入普通反应
    if (e.BodyPart == null) return false;
    if (!modeController.CanRun(DesktopCompanionFeatureMode.ClickReaction)) // CanRun(2)
        return false;
    bool sexyAllowed = DesktopCompanionContentMode.Allows((ContentRating)1); // Allows(Sexy)
    bool gameTalk = GameTalkAmount.TryHandleTouch(                     // 0x433590
        e.BodyPartType, sexyAllowed, Time.unscaledTime, out string line);
    bool handled = TryReactCore(e);                                // 0x5ADBF0：普通反应/点击反应、表情/语音
    if (gameTalk && !string.IsNullOrEmpty(line) && DialogueRequested != null)
        DialogueRequested.Invoke(line);                            // this+0x520
    return handled;
}
```

`TryReactCore` 内部才做普通反应候选与点击反应的细分；对外返回值来自它。`GameTalkAmount` 是“游戏/待机搭话”子系统（Normal/Quiet/Clingy 三档，HoldSeconds=600、QuietLineChance=1/3、ClingyPaceMultiplier=0.5、ClingyMiniActionChance=0.3、SwitchGuardSeconds=5），可在触摸时截获一条台词；这条台词经 `DialogueRequested` 走气泡，不阻止 `TryReactCore` 继续执行。[E/P]

`CharacterTouchReactionMix` 的数据形状：`scratch` 权重缓冲、`byPart[CharacterBodyPartType]`、`byGesture[CharacterTouchGesture]`、`fallbackWeights`，`Rebuild(parts, gestures, fallback)` 把资产中的混合权重装配成查找表。`Pick` **按候选逐项乘部位权重 × 手势权重 × fallback × stageMultipliers**，过滤 `allowSexy` 与 `partCommon`，再做加权抽取。负向语气有 `NegativeSoftenChance = 0.6`，用于降低拒绝/斥责类结果权重。[E/P；精确累乘公式未逐指令验证]

`CharacterClickReactionDatabase`：`sourceMode` 决定 Inspector/TSV/资产数据库来源；`EnsureRuntimeData()` 先复制 Inspector，再用 TSV 覆盖（按 `id`），`GetCandidates(part)` 返回该部位候选列表。[E/P]

### 1.4 条件与门槛

- 身体部位为空、触摸不被允许、无 `TouchRecognized` 订阅者：不广播。
- 触摸不允许但处于 click-only：只放行 `RapidClick(4)`。
- 数值归一化：`held = max(0, held)`、`travel = max(0, travel)`、`clicks = max(1, clicks)`。
- 分类优先级：[P] 手势位移/时长判定 → `RegisterClick` 连击计数 → 可选双击延迟 → `Emit`。
- 反应用模式门：`CanRun(ClickReaction)` 必须为真（见第 5 节）；Click 先由 `GamePhotoInvite.TryAccept(now)` 尝试消费；`GameTalkAmount.TryHandleTouch` 可额外产出一句待显示台词。
- 内容门：`DesktopCompanionContentMode.Allows(ContentRating.Sexy)` 作为 `sexyAllowed` 传入 `GameTalkAmount` 与反应选择（见第 6.1 节）。
- **重要集成差异**：BepInEx 插件在 `Emit` 前 Prefix 上报事件；即使原生 `Emit` 因门控返回，侧车仍会收到触摸。重写时应把“输入意图”和“原生接受”分开，或用 Postfix 上报。[E]

### 1.5 已知未知

- 已知：手势枚举、部位枚举、Emit 全部门控、`TouchRecognized` 的调用链、反应模式门 `CanRun(2)`、click-only 只放行 RapidClick。
- 未知：`deferClickForDoubleClick/doubleClickWindow/longPressSeconds/rapidClickWindow/clickMaximumTravelPixels/...` 的序列化默认值（在场景/Prefab 资产里，未在本轮读取）；`ResolveTorsoSide` 的正面/背面判定细节；`TryGetBodyPart` 的层遮罩和碰撞体选择；`TryClickReaction` 与普通 `Pick` 的精确先后（反汇编显示二者都会走，返回值只看前者）；`Pick` 随机数源与权重归一化。

## 2. 表情系统：CharacterExpressionController / Database

### 2.1 职责

- 将 Face 动画曲线/Baked BlendShape 表示为可重用的 `expressionId`；按基础、临时、优先级的组合求“有效表情”，写入面部 `SkinnedMeshRenderer` 的 BlendShape，并叠加自动眨眼、口型与腮红。
- 数据库确保内置类型有默认条目；外部内容包/TSV/生成资产提供 164 个 expressionId（任务背景与插件会话统计；本轮未重新清点数量）。

### 2.2 关键类与 RVA

| 类型 | 说明 | 关键成员（RVA） |
|---|---|---|
| `CharacterExpressionType` | 15 个基础类型 | `Normal0, Smile1, Blush2, Surprise3, Displeased4, Seductive5, Aroused6, Shy7, Surprised8, LewdWeak9, Lewd10, LewdStrong11, NearClimax12, Climax13, Exhausted14` [E] |
| `CharacterExpressionCategory` | 10 类分组 | `Normal0, Happy1, Shy2, Surprise3, Lewd4, Climax5, Recovery6, Sad7, Angry8, Other9` [E] |
| `CharacterExpressionDefinition` | 单条定义 | `type, expressionId, displayName, category, enabled, sourceClip, sourceGuid, sourcePath, samplingTime, generatedFromFaceClip, missingSource, timeVarying, allowBlink, allowLipSync, blushBlendShapeName, blushAmount, transitionSeconds(0.2..0.4), blendShapes, excludedBlinkShapes, excludedLipSyncShapes, excludedOtherCurves, ignoredNonFaceCurveCount` [E] |
| `CharacterExpressionDatabase` | 列表 + 索引 | `get_All`、`Get(CharacterExpressionType) 0x5778B0`、`Get(string) 0x577800`、`GetBySourceGuid 0x577720`、`Add`、`EnsureDefaults`、`DisableFaceRedness 0x576E40` [E] |
| `CharacterExpressionController` | 表情合成器 | `ApplyExpression`, `ApplyExpressionById`, `ApplyTemporaryExpressionById 0x5735A0/0x573630`, `ClearTemporaryExpression`, `SetPriorityExpression 0x575F50/0x575F10/0x575F90`, `ClearPriorityExpression 0x573AE0`, `PromotePriorityExpression 0x5749E0`, `ResetExpression 0x5754F0`, `TriggerBlink 0x576210`, `SetAutomaticBlink`, `LateUpdate 0x574420` |

### 2.3 状态与字段（来自 dump 偏移）

- 基础：`baseExpressionId(0xD0)`、`effectiveDefinition(0xF0)`、`currentExpression(0xF8)`。
- 临时：`temporaryExpressionId(0xD8)`、`temporaryExpressionExpiresAt(0xE0)`、`temporaryTransitionOverride(0x114)`。
- 优先级：`priorityExpressions(0xB8)`：`owner -> PriorityExpression{ id, sequence, blushOverride, transitionOverride, weightScale }`；`prioritySequence(0xE8)` 单调递增；`PriorityExpressionOwner` 为当前胜者。
- 混合：`managedBlendShapes`、`blendShapeLookup`、`lipSyncTargets(0x90)`、`lipSyncBoundShapes`、`lipSyncSuppressedShapes`、`lipSyncSuppressOwners`。
- 眨眼：`automaticBlink`、`nextBlinkTime(0xFC)`、`blinkStartedTime(0x100)`、`currentBlinkWeight(0x104)`、`blinkDurationSeconds`、`blinkIntervalSeconds`、`blinkBlendShapeName`。
- 脏标记：`bindingsBuilt(0x10C)`、`targetsDirty(0x10D)` → `RebuildTargets()`/`LateUpdate`。

### 2.4 调用流程伪代码

```csharp
bool ApplyTemporaryExpressionById(string id, float durationSeconds) {
    var def = ResolveEnabled(id, false);              // 0x5756E0：数据库 Get(id) 且 enabled
    if (def == null) return false;
    temporaryExpressionId = def.ExpressionId;
    temporaryExpressionExpiresAt = Time.unscaledTime + Math.Max(0.05f, durationSeconds);
    temporaryTransitionOverride = -1f;                // 用表情自身 transitionSeconds
    targetsDirty = true; return true;
}

bool SetPriorityExpression(string owner, string id, float blushOverride,
                           float transitionOverride, float weightScale) {   // 0x575F90(5 参)
    if (string.IsNullOrWhiteSpace(owner) || string.IsNullOrWhiteSpace(id)) return false;
    var def = ResolveEnabled(id, false); if (def == null) return false;
    prioritySequence++;
    priorityExpressions[owner] = new PriorityExpression(
        id, prioritySequence, blushOverride, transitionOverride, weightScale);
    targetsDirty = true; return true;
}
// 2 参包装：SetPriorityExpression(owner,id,-1f,1f,1f) 的字段对应仍以 5 参重载为准

void ClearPriorityExpression(string owner) {
    if (string.IsNullOrWhiteSpace(owner)) return;
    if (priorityExpressions.Remove(owner)) targetsDirty = true;
}

// 有效表情：由 ResolveEffectiveDefinition 0x5755B0 / ResolvePriority 0x575A10 完成
CharacterExpressionDefinition ResolveEffectiveDefinition() {
    // [P] 优先级最高 sequence 的条目激活时压过一切；临时表情未过期时其次；否则 base。
    // [U] priority 与 temporary 的确切优先级以及“升级/暂存”规则未逐指令验证。
    var p = ResolvePriority();
    if (p != null) return db.Get(p.Id);
    if (!string.IsNullOrEmpty(temporaryExpressionId) &&
        Time.unscaledTime < temporaryExpressionExpiresAt)
        return db.Get(temporaryExpressionId);
    return db.Get(baseExpressionId);
}

void LateUpdate() {
    if (bindingsBuilt == false) RebuildBindings();
    if (targetsDirty) RebuildTargets();      // 计算有效表情、目标 BlendShape、权重
    float now = Time.unscaledTime;
    float blink = automaticBlink ? UpdateBlink(now) : 0f;
    // 逐 target 写入：expressionWeight * (temporary override / weightScale) + lipSync overlay
    // 眼睛上翻 shape 被 clamp 到 maximumEyeLookUpWeight (0..100)
}
```

优先级语义（插件可见行为，强约束）：
- `SetPriorityExpression("ai", id)` 成功后控制器保持该表情，插件在 `seconds` 到期后调用 `ClearPriorityExpression("ai")`；`PromotePriorityExpression(owner)` 可把某 owner 提升为最近序列。
- `ClearTemporaryExpression` 只清临时；`ResetExpression` 还会清临时 + 清当前优先级序列 + 以默认 `CharacterExpressionType` 回退基础表情（见下）。
- `ApplyTemporaryExpressionById(id,seconds,blushOverride,transitionOverride)` 把可选 override clamp 到 [-1,1]；反汇编只看到一个浮点参数实际写入 `temporaryTransitionOverride`，另一参数的落点未确认。

```csharp
void ResetExpression() {                 // 0x5754F0：反汇编已验证
    if (!string.IsNullOrWhiteSpace(temporaryExpressionId)) {
        temporaryExpressionId = null;
        temporaryExpressionExpiresAt = -Infinity;
        temporaryTransitionOverride = -1f;
        targetsDirty = true;
    }
    prioritySequence = 0;                // 推断为优先级状态整体清空
    ApplyBaseExpressionId(Enum.GetName(defaultExpressionType), notify:true);
}
```

眨眼：
- `TriggerBlink()` 只把 `Time.unscaledTime` 写入 `blinkStartedTime`；混合由 `UpdateBlink(now)` 在 `LateUpdate` 完成。
- 自动眨眼调度 `ScheduleNextBlink(now)` 在 `blinkIntervalSeconds` 的 x/y 间随机；`blinkDurationSeconds >= 0.05`。
- 仅当当前有效定义 `allowBlink` 才叠加；`allowLipSync` 决定口型是否参与；面部提取时被排除的 blink/lipsync shape 存在 `excluded*` 列表。
- 自动眨眼权重按时间曲线：`t = (now - blinkStartedTime)/blinkDuration`，典型为开启-关闭包络；精确曲线 [U]。

### 2.5 ID 与数据

- 基础类型 15；实际 `expressionId` 共 164（任务给定，来自数据库资产/插件会话）；ID 是字符串，不保证等于枚举名。`ResolveEnabled(id)` 是允许外部/侧车引用 ID 的入口，**会拒绝 disabled 或缺失项**。
- `EnsureDefaults()` 用 `Ensure(type, id, displayName, category)` 补齐 15 个基本类型；`DisableFaceRedness()` 遍历定义并关闭腮红。
- `definition.transitionSeconds` 有 [0.2,0.4] Range；`samplingTime` 用于单帧 Face clip 烘焙；`timeVarying=true` 时可能不是静态快照（重写 MVP 可先当静态姿势）。

### 2.6 已知未知

- 已知：枚举、字段、Apply/Clear/Reset/Blink 的汇编行为、有效定义入口、口型/眨眼叠加的存在。
- 未知：完整 `RebuildTargets` 数学式；overlap 时腮红/过渡 override 的优先级；`ManagedBlendShape` 内部权重缓存；`CharacterExpressionType.Surprise` 与 `Surprised` 的业务差别；164 个 ID 的完整枚举未在本文展开（应由数据库资产导入）。

## 3. 口型与语音：AudioLipSync / CharacterLipSync / VoiceArbiter

### 3.1 职责

- **语音仲裁**：在同一个角色音频出口上，按 `VoiceCategory` 和请求优先级决定播放/入队/丢弃/阻挡，避免多系统同时说话。
- **口型**：对有 AudioSource 的语音（角色、外部播放器、麦克风/音乐）采样，驱动 viseme BlendShape；与表情控制器协调，避免覆盖表情自身嘴型。
- **K 歌/音乐/电话/游戏/麦克风模式**是 `AudioLipSyncController` 的输入模式，仍复用同一套输出通道。

### 3.2 关键类与 RVA

| 类型 | 角色 | 关键成员（RVA） |
|---|---|---|
| `VoiceCategory` | 语音优先级分类 | `Self=100, IntimateAmbient=150, Notice=200, IntimateClimax=300, UserAction=400` [E] |
| `VoiceArbiter` | 纯函数式仲裁器 | `Decide(in VoiceChannelState, in VoiceRequest) 0x43F950`、`QueueSecondsFor 0x43FA60`、`ToResult 0x43FAB0`、`ShowsBubble(VoiceResult) 0x43FAA0`、`IntimateCategoryFor 0x43FA20`、`IsAdultScene 0x43FA40` |
| `CharacterReactionAudioController` | 音频出口实现 | `RequestVoice(AudioClip,category,volume) 0x5BDD60`、`RequestVoice(VoiceRequest&) 0x5BDBE0`、`Play(entry,assets,overrideVoice) 0x...`、`StopAll`, `StopVoiceIfCurrent` |
| `CharacterLipSyncController` | 对话/外部音源口型 | `Configure 0x40CDC0`、`RegisterExternalVoiceSource 0x40D640`、`SetExternalMouthLevel 0x40DA50`、`ShouldTalk 0x40DAA0`、`LateUpdate 0x40CE20` |
| `AudioLipSyncController` | 音频分析、音频模式、麦克风监听、音乐口型 | 字段：`featureEnabled, defaultMode(AudioLipSyncMode), defaultEmotion, ...`；模式枚举 `Chat=0,YouTube=1,Music=2,Game=3,HVoice=4,Microphone=5` [E] |
| `CompanionVoiceLine` | 台词→本地化→语音→气泡 | `Say 0x40F470`、`SayShown 0x40F130`、`SayOneOf 0x...` |
| `DesktopCompanionPresentationController` | 气泡/语音出口 | `ShowDialogue(string) 0xB53DB0`、`ShowDialogue(string,clip,category,volume) 0xB53BC0`、`ShowDialogueFor 0xB53AC0` |

`AudioLipSyncController` 关键常量 [E]：`TrainedOpenThreshold=0.44`、`VocalThresholdGap=0.08`、`EaseHardOpenThreshold=0.56`、`EaseEasyOpenThreshold=0.36`；默认参数：`DefaultSilenceThreshold=0.025`、`DefaultMaximumMouthOpen=90`、`DefaultMouthSmoothness=0.25`、`DefaultMouthCycleFrequency=7`、`DefaultMouthCloseSeconds=0.1`、`DefaultMouthRandomAmount=0.28`、`DefaultPhonemeInfluence=0.4`、`DefaultMusicMouthVocalFollow=0.55`、`AccentBoostStrength=0.42`；`MusicTuningVersion=4`。

### 3.3 播放/仲裁流程（已反汇编）

```csharp
VoiceResult RequestVoice(VoiceRequest request) {       // CharacterReactionAudioController 0x5BDBE0
    if (this == null || request.clip == null) return VoiceResult.Dropped;   // 2
    if (voiceSource == null) { request.onStart?.Invoke(); return VoiceResult.Blocked; } // 3
    var state = CaptureVoiceState(this);               // 当前播放、剩余时间、类别等
    var d = VoiceArbiter.Decide(state, request);
    switch (d) {
      case Play:    BeginVoice(request); return VoiceResult.Played;    // 0
      case Drop:    return VoiceResult.Dropped;                         // 2
      case Queue:   return EnqueueVoice(request) ? VoiceResult.Queued  // 1
                                                 : VoiceResult.Dropped;
      case Blocked: request.onStart?.Invoke(); return VoiceResult.Blocked; // 3
    }
}
```

`VoiceResult` 枚举数值（推断自 `key_functions.md` 与汇编）：`Played=0, Queued=1, Dropped=2, Blocked=3`。`VoiceDecision`：`Play=0, Drop=1, Queue=2, Blocked=3`。[P]

`VoiceArbiter.Decide` 的精确比较式 [U，函数已定位但未逐指令转写]；可确定的规则：
- 请求按 `VoiceCategory` 分层，数值越大优先级越高；成人场景类别由 `IsAdultScene` / `IntimateCategoryFor` 识别。
- `NoticeQueueSeconds = 10`：Notice 类别最多排队 10 秒；`IntimateClimaxSubPriority = 80`，`IntimateLineSubPriority = 79`，`IntimateCategoryFor(subPriority)` 用于把细粒度子优先级映射到语音类别。
- 只有 `ShowsBubble(result)` 为真时，`ShowDialogue(voice)` 才更新气泡。
- `SayShown` 先 `RecordedVoiceLibrary.Resolve` 找 clip；若无 clip 则 `PeekVoice` 并仅按仲裁结果显示气泡；播放成功/入队才显示（见 9 节）。

### 3.4 口型流程

```csharp
// CharacterLipSyncController（对话成句口型，音量/时长驱动）
void LateUpdate() {
    if (!ShouldTalk()) { currentWeight = MoveTowards(currentWeight, 0, releaseSpeed*dt); Apply(); return; }
    bool fromConversation = conversationController.IsActive && !conversationController.IsPhaseVoicePlaying;
    // 复合多个 viseme shape：主 shape = maximumWeight * 包络 * 噪声；secondary shapes 按 phoneme 比例混入
    // 外部源：externalMouthLevel（由 SetExternalMouthLevel 注入）优先于或叠加于对话音量
    currentWeight = Mathf.Lerp(currentWeight, target, talkSpeed*dt);
    expressionController.SetLipSyncOverlay(visemeNames[i], currentWeight);
}

// AudioLipSyncController（音频特征口型）
void Update() {
    switch (mode) {
      case Chat:       // 抓 AudioListener/对话声源，进入语音活动检测
      case YouTube:    // 系统/外部输出监听
      case Music:      // 节拍/歌唱姿态 + 口型；张口阈值随 Easy/Hard 适配
      case Game:       // 游戏音频事件驱动
      case HVoice:     // 专用语音轨
      case Microphone: // 麦克风输入 + 外部 owner 引用计数；静音/检测阈值
    }
    // envelope = Smooth(samples) -> open01 -> 取视觉权重：
    // if (open > 0.44) mouthOpen ~= map(open, 0.44, 1) else 0；
    // 与 expressionController 的 lipSyncTargets/suppression 协同；
    // 无语音时保持/回到表情自带嘴型（closing 由 DefaultMouthCloseSeconds 控制）。
}
```

- `CharacterExpressionController.SetLipSyncOverlay(name, weight)` 写入口型目标；`SetLipSyncMouthSuppression(names)` 暂时从表情驱动中排除嘴型；`SetLipSyncSuppressed(owner, bool)` 由各子系统（对话/音频/奖励场景）以 owner 引用计数抑制口型。
- `AudioLipSyncController` 实现 `IModeReclaimer`，可在 `AudioLipSync(9)` 模式被更高优先级模式抢占并等待回收。
- 麦克风监听字段：`chatMicrophoneListeningEnabled`、`speechThreshold`、`speechStartSeconds/EndSeconds`、`MinimumSpeechSeconds`、`echoSuppressionSeconds`；`ExternalMicrophoneOwners` 为引用计数列表，`ChatMicrophoneRetrySeconds=3`。语音段结束后会生成外部口型级别并播放 acknowledgement clip（配置驱动）。

### 3.5 已知未知

- 已知：VoiceCategory 数值、两种 RequestVoice 的完整门控与结果、VoiceArbiter 常量、口型模式和阈值、叠加/抑制入口、麦克风状态字段。
- 未知：`Decide` 的完整比较表（特别是同类别替换/入队）；音频分析的 FFT/包络窗口实现；`Chat/YouTube` 各自的音频抓取来源；`CharacterLipSyncController.ShouldTalk` 的具体条件组合（对话状态 vs 外部源）；口型精确数学曲线与 viseme 混合权重。

## 4. 视线、Idle 与物理层

### 4.1 职责

- **视线**：让眼睛/头部看向相机或鼠标光标，带角度限制与平滑。
- **Idle**：在基础站姿/坐姿上叠加 8 种程序化微动作（点头、歪头、坐姿摇晃、托腮、打哈欠、看书、看手机、喝水）。
- **Avatar 身体重定向**：将摄像头姿态估计（33 身体关键点 + 双手各 21 点）映射到 Humanoid 骨骼，叠加在 Animator 之后。
- **物理**：MagicaCloth2 提供布料/头发/饰品模拟；游戏层另有 procedural jiggle/flinch 直接旋转骨骼（不夺 Animator）。

### 4.2 关键类与 RVA

| 类型 | 说明 | 关键成员（RVA） |
|---|---|---|
| `CharacterGazeController` | 眼/头注视 | 字段 `gazeMode(GazeMode), gazeEnabled, maximumEyeYaw(0..45), maximumEyePitch(0..30), maximumHeadYaw(0..30), maximumHeadPitch(0..20), headInfluence(0..1), trackingSpeed, leftEye/rightEye/head BonePose, smoothedAngles`；`LateUpdate 0x57CEC0`、`SetMode 0x57DCD0`、`SetGazeEnabled 0x57DCC0`、`SetCameraLook 0x57DCA0`、`TryGetLookTarget 0x57DCE0` |
| `GazeMode` | 枚举 | `None=0, Camera=1, Cursor=2` [E] |
| `CharacterIdlePoses` | 静态程序化姿势库 | `Count=8`，`Nod=0,HeadTilt=1,SitSway=2,CheekRest=3,Yawn=4,ReadBook=5,Phone=6,Drink=7`；`ClipName 0x5803D0`、`IsSeated 0x580990`、`Fill 0x580610`、`DrivesArms 0x580460`、`SetArm 0x5809E0`；基础 clip `KA_Idle01_breathing_Loop` / `KA_Sit_CrossLegged_Loop` |
| `AvatarBodyRetargeter` | 关键点→骨骼 | `Feed 0x424A90`、`FeedRaw 0x4236A0`、`Apply(weight,deltaTime)`、`Advance`；常量：可见 0.6 / 丢失 0.3、淡出 0.4s、最大胸 30°、最大头 55°、最大躯干 35°、最大前倾 20°、手臂/手指/腿参数；One-Euro 参数 `FilterMinCutoff=1.5, FilterBeta=2, FilterDerivativeCutoff=1` |
| `MagicaCloth2` | 第三方模拟库 | 类位于独立程序集；本游戏通过网格/骨骼驱动。未发现专门的门控逻辑类，参数在资产中。[U] |
| `MouseLookAtController`、`CharacterRotationController` | 桌面模式鼠标视角/旋转 | 与 Gaze 并行；`CharacterGazeController` 只管骨骼叠加，不切相机。 |

### 4.3 伪代码

```csharp
// 视线：LateUpdate 中，在 Animator 之后、渲染之前叠加骨骼旋转
void CharacterGazeController.LateUpdate() {
    if (!gazeEnabled || gazeMode == None) { SetRestIfNeeded(); return; }
    Vector3 target = gazeMode == Camera ? targetCamera.transform.position
    : gazeMode == Cursor ? CursorWorldPointOnPlane() : default;
    Vector3 localDir = root.InverseTransformDirection(target - head.position);
    // 期望 pitch/yaw；与平滑值 smoothedAngles 做指数/速度跟踪（trackingSpeed）
    // 眼睛：Pitch clamp ±maximumEyePitch，Yaw clamp ±maximumEyeYaw
    // 头：额外的 headInfluence 倍率，Pitch clamp ±maximumHeadPitch，Yaw clamp ±maximumHeadYaw
    head.localRotation = rest * Quaternion.Euler(pitch*headInfluence, yaw*headInfluence, 0);
    leftEye/rightEye.localRotation = eyeRest * Quaternion.Euler(eyePitch, eyeYaw, 0);
}

// Idle：静态姿势表驱动 95 条 Humanoid muscle
void ApplyIdle(int pose, float t, float length, float[] muscles) {
    // 每个 pose 用 Envelope(t,length,fadeIn,fadeOut) 包络 + Bump/Edge 曲线
    // 通过 SetArm 写入肩/臂/手指，再写入脊柱/颈/头对应 muscle index
    // 结果为叠加在基础站/坐 clip 上的 delta；不改变 Animator 状态
}

// Avatar 重定向：FeedRaw 只更新快照与滤波历史，Apply 在渲染前写骨骼
void FeedRaw(Vector3[] posePoints, float[] poseVisibility,
             Vector3[][] handPoints, bool[] handValid, double time) {
    // posePoints[33] 与 hands[2][21] 为归一化/相机空间点；按 visibility 做过滤
    // 计算一欧滤波速度/截止；记录姿态时间，超时进入 missing；双臂/手指比例校准
}
void Apply(float weight, float deltaTime) {
    // 读取 poseFiltered 与 restBody；躯干/头/手臂/手指逐段旋转，clamp 到各 Max* 常量
    // weight 由 Avatar Mode 的追踪置信度/淡入淡出控制；下肢仅在 FullBody 时参与
    // 只覆盖骨骼局部姿态，不动 root 位置；MagicaCloth2 随后按最终骨骼更新模拟
}
```

约束/常量（AvatarBodyRetargeter）[E]：

- 身体可见性：`VisibleThreshold=0.6`，`LostThreshold=0.3`，追踪淡出 `TrackFadeSeconds=0.4`。
- 头/躯干：`MaxHeadDegrees=55`、`HeadPitchOffsetDegrees=15`、`MaxChestDegrees=30`、`MaxTorsoDegrees=35`、`MaxTorsoLeanDegrees=20`、`NeckShare=0.4`。
- 手臂：`ClavicleStartDegrees=70`、`MaxClavicleRaiseDegrees=18`、`ClavicleGain=0.3`、`MaxElbowDegrees=150`、`MaxForearmTwistDegrees=170`、`MaxWristSwingDegrees=80`、`TwistPullSeconds=0.4`。
- 手指：`FingerFlexMax/FingerHyperMax/FingerSideMax/ThumbConeMax` 表、`PinchFlexDegrees`、`KneadOpen/ClosedDegrees`；手→身体比例 `HandToBodyShare=0.25`。
- 腿部：`MaxHipYawDegrees=35`、`MinCrouchRatio=0.35`、站姿遗忘 `StandingForgetPerSecond=0.03`。

### 4.4 已知未知

- 已知：Gaze 的角度限制/模式/骨骼数量、Idle 8 姿势与 muscle 索引、AvatarBodyRetargeter 的全部约束常量与输入签名、One-Euro 滤波参数。
- 未知：`TryGetLookTarget` 的相机/光标世界点算法；`CharacterGazeController` 与 `MouseLookAtController` 的权重分配；Idle 每姿势的具体曲线参数（在 `Fill` 各 `Write*` 内，未逐函数展开）；MagicaCloth2 网格/碰撞体与角色层绑定；Avatar 下肢/脚部 IK 的细节。

## 5. 模式与功能面板：FeatureMode / ModeController / FeaturePanel / FeatureUI

### 5.1 职责

- **模式（Mode）**：系统级互斥状态机。任何需要独占动画/相机/输入的功能（舞蹈、姿势、奖励场景、对话、口型、Avatar、小动作等）先 `TryEnter(mode)`，高优先级抢占低优先级；被抢占的模块进入等待队列，由 `IModeReclaimer` 回收。
- **功能面板（FeaturePanel）**：UI 分类/入口（69 个值，0..68），不代表当前模式；面板可只显示信息，也可在操作时申请对应模式。

### 5.2 枚举（[E]）

`DesktopCompanionFeatureMode`：
`Normal=0, MouseHandIK=1, ClickReaction=2, Dressing=3, BodyCustomize=4, Pose=5, Dance=6, Conversation=7, Reward=8, AudioLipSync=9, Thrown=10, AvatarMode=11, Bongo=12`。

`FeaturePanel`（节选，全量见 `enum_extract.txt`）：
`None=0, MouseReaction=1, Conversation=2, Dance=3, Reward=4, Pose=5, Costume=6, Undress=7, Panty=8, Light=9, BodyShape=10, Settings=11, BraSet=12, HairColor=13, HairStyle=14, Treasure=15, FixedVibe=16, RearToy=17, AudioLipSync=18, MasturbationMachine=19, Penis=20, Whip=21, Timer=22, HyperBreast=23, MicrophonePlay=24, Favorite=25, ChestToy=26, Enema=27, Lotion=28, Bukkake=29, Fellatio=30, SkinColor=31, EyeColor=32, CollectionStatus=33, ShortcutKey=34, Clip=35, UchinokoMovie=36, Show=37, ContentRating=38, CpuMonitor=39, Photo=40, BreakCoach=41, Schedule=42, CharacterTodo=43, DailyRoutine=44, ThrowGame=45, GameMode=46, Wardrobe=47, MiniAction=48, LipSyncCueEdit=49, NippleShape=50, SkinType=51, UchinokoEcchiMovie=52, RearPlay=53, BodyHair=54, Bandage=55, HolyWater=56, FluidControl=57, LipSyncVideo=58, LipSyncChat=59, LipSyncHVoice=60, LipSyncMicrophone=61, AutoEcchi=62, VibratorDetail=63, MemoryExchange=64, Watch=65, TreasurePick=66, TodayMood=67, Bongo=68`。

### 5.3 ModeController 关键成员与 RVA

`DesktopCompanionModeController`（TypeDefIndex 2250）：

- 字段：`initialMode, reclaimers(Dictionary<mode,IModeReclaimer>), waiting(List<mode>), currentMode(0x38), reclaiming, ModeChanged, holdProbes(Dictionary<mode,List<Func<bool>>>), orphanSinceUnscaledTime, orphanTracking, nextOrphanCheckUnscaledTime, modeEnteredAt`；常量 `OrphanCheckIntervalSeconds=1`、`OrphanGraceSeconds=8`、`ModeHoldLogSeconds=20`。
- 方法：`TryEnter 0xB51540`、`CanRun 0xB50760`、`Exit 0xB507C0`、`ForceNormal 0xB507D0`、`Priority 0xB50D20`（static，已解跳表）、`IsAnimationMode 0xB507E0`、`SetMode 0xB51070`、`TryReclaim 0xB515C0`、`RegisterReclaimer`、`RequeueReclaim`、`RegisterHoldProbe`、`TryReleaseOrphanedMode 0xB519E0`。

### 5.4 TryEnter / CanRun 精确规则（反汇编 + 跳表解码）

```csharp
// 0xB50D20：mode -> 优先级（跳表 12 项反解）
static int Priority(DesktopCompanionFeatureMode m) => m switch {
    Normal => 100,          // 默认
    MouseHandIK => 200,
    AudioLipSync => 250,
    ClickReaction => 300,
    Dressing => 400,
    BodyCustomize => 400,
    Pose => 500,
    AvatarMode => 500,
    Bongo => 500,
    Dance => 600,
    Thrown => 650,
    Conversation => 700,
    Reward => 800,
    _ => 100
};

static bool IsAnimationMode(mode) => mode == Pose || mode == Dance; // 0xB507E0

public bool CanRun(DesktopCompanionFeatureMode requested) {
    if (currentMode == requested) return true;
    // 关键特例：Pose(5) 与 Dance(6) 互相可进入，不受优先级表阻挡
    if ((currentMode == Pose || currentMode == Dance) &&
        (requested == Pose || requested == Dance)) return true;
    return Priority(requested) >= Priority(currentMode);     // 0xB50760 的 setge
}

public bool TryEnter(DesktopCompanionFeatureMode requested) {
    if (currentMode == requested) return true;
    if ((currentMode == Pose || currentMode == Dance) &&
        (requested == Pose || requested == Dance)) {
        // [P] 动画模式互切：正在播放的模块 yield（保存可恢复 ID），不进入普通抢占
        SetMode(requested); return true;
    }
    if (Priority(requested) < Priority(currentMode)) return false;
    // 高/同优先级进入：记录旧模式、交给 reclaimers 回收；新 owner 后续 SetMode。
    // 若同优先级且有 holdProbes，旧的仍被 hold 可用率决定是否保留/延后（见 TryReleaseOrphanedMode）。
    return true;
}
```

以上 `TryEnter` 的“返回 true 后真正 SetMode 的调用时机”由调用方/注册的 reclaimer 驱动：`RewardSceneController.PlayInternal` 在 `TryEnter(Reward)` 成功后立即 `AcceptRewardRequest`，再进入场景播放；`TryEnter` 本身不推进具体模式的动画。[E/P]

- **退出**：`Exit(owner)` 只有 owner 与当前模式匹配才归还；`ForceNormal()` 无条件切回 Normal 并通知 reclaimer。
- **重入队列**：`waiting` 保存被抢占但仍希望恢复的模式；`TryReclaim` 在 Update 里尝试重新 `TryEnter`。舞/姿有 yielded id，恢复时继续原片段。
- **孤立模式保护**：`TryReleaseOrphanedMode` 每 1 秒检查，若某模式无人 hold 超过 8 秒则释放；`holdProbes` 由各 owner 注册，`IsAnyoneHolding` 只要有一个返回 true 就保持。
- **优先级含义**：Reward(800) 最高，其次 Conversation(700)、Thrown(650)、Dance(600)、Pose/Avatar/Bongo(500)、Dressing/BodyCustomize(400)、ClickReaction(300)、AudioLipSync(250)、MouseHandIK(200)、Normal(100)。

### 5.5 功能面板流程

```csharp
// MouseGestureActionDispatcher（RVA 0x93EFB0 Dispatch -> 0x93F140 HandleGesture）
void Dispatch(MouseGestureAction action, FeaturePanel panel, int option) {
    if (!IsFeatureUnlocked(featureFor(action,panel))) { SpeakUnavailable(); return; }
    if (!IsPanelUsable(panel)) { SpeakUnavailable(); return; }
    switch (action.Kind) {
      case RunOperation:     RunOperation(option); break;
      case OpenPanel:        OpenFeaturePanel(panel, option); break;
      case ToggleAdultTool:  ToggleAdultTool(option); break;
      case ToggleMute / TakePhoto / ...: /* 各自分支 */ break;
    }
}
// OpenFeaturePanel：解析 GUI 位置 -> DesktopCompanionFeatureUIController.OpenPanel/Beside()
// Panel 的操作（切换服装/道具/开始舞蹈等）由 UI 控制器回调 Dispatcher 的 Run* 方法。
```

- `DesktopCompanionFeatureUIController` 负责：面板栈/当前打开面板、布局与锚点（角色旁/光标旁/记忆位置）、每帧绘制、内容包过滤、试用锁定项占位（`TrialLockedItemDefinition`）、快捷关闭等。
- `IsFeatureUnlocked(DesktopCompanionFeatureId)` 是入口门；`IsPanelUsable(FeaturePanel)` 处理内容等级、试用、独占/忙碌。两者都在 `MouseGestureActionDispatcher` 中；具体 feature 判定表来自 `DesktopCompanionFeatureId` 与解锁控制器，本轮未逐表展开。[U]
- 面板与模式解耦：如 `Dance` 面板打开不等于 `Dance` 模式；按“开始跳舞”才由 `DanceController` 调 `TryEnter(Dance)`。Conversation、Reward、Photo 同理。Photo 是面板入口，拍摄本身可在 Normal/其他模式短暂借用相机（具体实现见 6 节）。

### 5.6 已知未知

- 已知：两个枚举、ModeController 全字段、TryEnter/CanRun/Priority 的精确 RVA 与优先级跳表、动画模式互切特例、reclaimer/holdProbe/orphan 机制、Dispatcher 方法表。
- 未知：同优先级模式在 holdProbe 同时存在时的精确排序（`waiting` 列表的实际插入/选择由 `TryReclaim` 内循环决定）；`IsPanelUsable` 的具体条件表；`FeaturePanel` 到 `FeatureId` 的映射（在资产/枚举对照表）；面板绘制细节与展开状态。

## 6. 成人玩法与场景系统

> 技术说明：本节描述状态机、解锁与入口条件，不描述露骨内容。

### 6.1 内容等级 ContentMode

存在两个数值相同但用途不同的枚举 [E]：`ContentMode { Safe=0, Sexy=1, Adult=2 }`（设置/面板/AI 动作使用）与 `ContentRating { Safe=0, Sexy=1, Adult=2 }`（各系统读取的门槛参数）。真正的全局门是静态类 `DesktopCompanionContentMode`：`Current`、`ModeChanged`、`MinMode/MaxMode`、`IsFixedEdition/IsAllAgesEdition`、`ClampToEdition`、`Allows(ContentRating)`、`AllowsAdult`、`AllowsUndress`、`Set(ContentMode)`。例如 `CharacterReactionController.TryReact` 直接调用 `Allows((ContentRating)1)` 决定 `sexyAllowed`（见第 1 节）。`MouseGestureActionDispatcher.SetContentMode(mode, label)` 是 UI/AI 的设置入口；它会先看 `IsFixedEdition` 等版本限制，再更新内容评级/界面，最终应落到 `DesktopCompanionContentMode` 的状态（具体调用链未逐指令确认）。内容门影响：反应选择的 `allowSexy`、面板可用性、装扮/束缚/场景可见性、试用内容过滤、成人道具入口。

### 6.2 RewardSceneController 状态机

职责：播放成人奖励场景的动画阶段（intro/loop/finish/after），管理镜头/角色位置、表情/台词/语音、敏感度累积与高潮结算、结束后的恢复与好感奖励；支持重播与场景切换时保持敏感度。

关键字段（节选）[E]：
`database, stateController, modeController, costumeController, animator, animationCoordinator, sensitivityConfig, affectionLevels, characterAnchor, targetCamera, reactionController, reactionAudioController, intimateSession`；
运行态：`unlockedIds(HashSet<string>,0x90), knownViewedEventIds, currentScene, currentPhase, phaseElapsed, playbackSpeed, paused, replay, uiHidden, restoreSnapshotAvailable, savedCharacterPosition, savedCostumeId, savedCameraPosition, playbackGeneration, activeAnimationRequestId`；
敏感度：`sensitivityPhase, sensitivityPoints(0x11C), sensitivityPointsPerSecond, speedBeforeSensitivityFinish, recoveryStartedAt, completedFinishLoops, sensitivityPlaybackArmed, climaxAffectionGranted, lastFinishExpressionIndex, currentSensitivityExpressionId` 等。

关键方法 RVA：`IsUnlocked 0x81BBB0`、`Play 0x81CD30`（public 包装）→ `PlayInternal 0x81C030`、`RejectPlay 0x81D660`、`RefreshUnlocks 0x81D190`、`RequestFinish`、`EndImmediately`、`BeginSensitivityFinish`、`EnterSensitivityFinishPhase`、`UpdateSensitivityFinish`。

#### Play 入口门（PlayInternal 前段反汇编）

```csharp
bool Play(string sceneId, bool playAsReplay=false, long animationRequestId=0,
          bool preserveSensitivityOnSwitch=false, string startedBy=null,
          bool resumeHeldSensitivity=false) {
    long reqId = animationRequestId > 0 ? animationRequestId
                 : animationCoordinator?.BeginRewardRequest(sceneId) ?? 0;
    var def = database != null ? database.Get(sceneId) : null;
    if (def == null) return RejectPlay(reqId, "not_found");
    if (InviteSexController.BlocksSceneSwitch(sceneId)) return false;       // 见 6.3
    RefreshUnlocks(null);
    if (!IsUnlocked(sceneId)) return false;                                  // 见 7.4
    if (!string.IsNullOrWhiteSpace(def.requiredCostumeId) &&
        costumeController != null &&
        !costumeController.IsUnlocked(def.requiredCostumeId))
        return false;
    bool enteredMode = false;
    if (modeController != null) {
        if (!modeController.TryEnter(DesktopCompanionFeatureMode.Reward))     // mode 8
            return RejectPlay(reqId, "mode");
        enteredMode = (previousMode != Reward);
    }
    if (animationCoordinator != null &&
        !animationCoordinator.AcceptRewardRequest(reqId))                    // 0x8AD1F0
        return RejectPlay(reqId, "animation_request");
    // 进入播放初始化：保存快照（角色/相机/服装）、设置 sensitivity、启动 intro phase
    return PlayInternal_Setup(sceneId, playAsReplay, reqId,
                              preserveSensitivityOnSwitch, startedBy,
                              resumeHeldSensitivity, ref enteredMode);
}
```

已确认的硬门槛顺序 [E]：
1. `database.Get(sceneId)` 存在（空数据库/空 ID 拒绝）。
2. `InviteSexController.BlocksSceneSwitch(sceneId)` 为 false。
3. `RefreshUnlocks(null)` 后 `IsUnlocked(sceneId)` 为 true（目录/手动解锁，见 7.4）。
4. `requiredCostumeId` 非空时，`CostumeController.IsUnlocked(requiredCostumeId)` 必须为 true；`costumeController==null` 时此检查不生效（字段注释“未设置时跳过”/反汇编分支）。
5. `modeController != null` 时 `TryEnter(Reward=8)` 必须成功；失败调用 `RejectPlay` 并返回 false。成功时 `enteredMode = (oldMode != Reward)`。
6. `animationCoordinator != null` 时 `AcceptRewardRequest(animationRequestId)` 必须成功，否则拒绝。该请求 ID 用于取消旧播放、防止切换竞态、让旧回调失效。
7. 后面才会保存快照并启动场景；`playAsReplay` 会改变是否计入一次性解锁/参数（`replayChangesParameters` 字段）。

**重要事实**：`Play` 本身没有直接读取 `requiredAffectionLevel` 来拒绝！该字段属于定义与解锁/展示层；实际门槛通过 `IsUnlocked`（目录解锁、手动解锁、初始解锁）和 `requiredCostumeId` 生效。因此“高好感但未解锁”的目录条目仍可能被 Play 接受；需在 `RefreshUnlocks`/解锁控制器层实现好感条件，重写时不要把好感检查只放 Play。[E/P]

`IsUnlocked` 伪代码见 7.4；`RefreshUnlocks` 细节 [U]，但其职责是从目录/保存/事件/内容包重算运行时解锁集。

#### 阶段与敏感度（字段+常量）

`RewardPlaybackPhase` 枚举的数值未在本轮提取；依据定义字段可确定阶段：
- **Intro**：`introAnimatorState`、`introDuration`；记录起始时间、静音/表情/对白。
- **Loop**：`loopAnimatorState` 或 `loopClip`；`defaultPlaybackSpeed(0.1..3)`。
- **Finish**：`finishAnimatorState` / `finishDuration`；敏感度到达 100 时进入；可用专用 `sensitivityFinishClip`，`sensitivityFinishLoopCount>=1`，`sensitivityRecoveryMaximumSeconds>=0.1`。
- **Recovery/After**：`afterAnimatorState` / `afterDuration`；`sensitivityRecoveryMaximumSeconds` 或者 `afterDuration` 结束。
- **Sensitivity finish 参数**：`SensitivityStuckAtMaxTimeoutSeconds=3`、`SensitivityFinishTimeoutMarginSeconds=3`、`SensitivityForcedFinishSeconds=2.5`、`SensitivityRetryRatioAfterFailure=0.85`；`Start` 失败 3 秒兜底、失败后重试阈值降到 85%、2.5 秒强制结束、结束后进入 recovery；`climaxAffectionGranted` 防重复发奖；`completedFinishLoops / SensitivityFinishLoopTarget` 统计。
- **相机/位置**：播放前保存角色/相机/服装/姿态（`savedCharacterPosition, savedCostumeId, savedCameraPosition, ...`），结束后恢复；`viewYaw/viewPitch`、`positionCategory`、`PenisPositionCategory` 用于场景特定机位/体位分类。
- **中断**：`RequestFinish()` 让当前场景进入 finish/退出；`EndImmediately()` 直接收尾；`RejectPlay` 用于没有真正开始的拒绝；`playbackGeneration` / `activeAnimationRequestId` 防止过期协程修改新场景。
- **好感结算**：`RewardSensitivityConfig` 定义 `DefaultStandaloneClimaxAffectionPoints=2000`、`DefaultPlacedPointsPerSecond=2`、`DefaultHandheldPointsPerSecond=2`，`ClimaxAffectionReward` 和 `climaxAffectionGranted` 控制奖励；InviteSex 另有 `ActionAffectionPoints=100`。

```csharp
void UpdatePlayback() {
    if (!IsPlaying || paused) return;
    switch (phase) {
      case Intro:  advance animator; if (elapsed >= introDuration) EnterLoop(); break;
      case Loop:   advance; sensitivityPoints += rate * dt;
                   if (sensitivityPoints >= MaximumPoints) EnterSensitivityFinishPhase(true,false,deadline); break;
      case Finish: advance finish clip/loops; when completed -> BeginRecovery(); break;
      case Recovery: advance; if (elapsed >= recoveryMax || afterFinished) FinishAndRestore(); break;
      case After:  advance; when elapsed >= afterDuration -> FinishAndRestore(); break;
    }
    UpdateSensitivityFinish();   // 超时、强制结束、重试、锁定速度
}
```

### 6.3 InviteSexController（主动邀请场景）

职责：在桌面待机时由玩家触摸/好感/时段触发“邀请”变体；变体有自己的奖励场景/对白/敏感度覆盖（实现 `IRewardSensitivityOverride`）并在激活时锁住场景切换。

关键成员/方法：
- `ActionAffectionPoints=100`，`static Active`，`TryStart 0x786160`、`CanStart(variant) 0x75C740`、`TryStart(variant) 0x784850`、`EndNow`、`RequestEnd`、`TryStart` 系列从 `InviteSexVariant` 与 `InviteSexProfile` 取配置。
- `BlocksTool(IntimateFeatureKind)`、`BlocksSceneSwitch(string nextSceneId) 0x75BA50`、`ToolBlockedReason`、`RefusesGrayTool`。
- 变体/试用保护：`IsVariantLockedInTrial`、`IsHolyWaterGuardedInTrial`、`IsMilkGuardedInTrial`；`IsGuardedInTrial(profile)`。
- 行/语音/阶段：`LineSaid/LinePlayed/LineWithWords/LineSkipSummary`、`SayWithVoice`、`LineContext`、`InviteLineTier` 由保存/时段选择。

`BlocksSceneSwitch` 精确逻辑（0x75BA50）：
```csharp
static bool BlocksSceneSwitch(string nextSceneId) {
    var a = InviteSexController.Active;
    if (a == null) return false;
    if (!a.<activateFlag_0x3C8>) return false;           // 邀请演出正在持有场景
    string fixedScene = a.<sceneId_0x420>;
    if (string.IsNullOrEmpty(fixedScene)) return false;
    // 若 nextSceneId 不是该固定场景则阻挡切换；相同场景允许（重入/重播）
    return !string.Equals(nextSceneId, fixedScene, StringComparison.OrdinalIgnoreCase);
}
```
- `TryStart` 内部还要看 `CanStart`（模式可用、当前非其他独占、未被工具阻挡、试用/内容等级、时段/好感等，具体分支 [U]）；成功后会设置 Active 并在结束时清空。
- 插件在 `reward_scene` 失败诊断中同时检查 `requiredAffectionLevel/currentLevel` 与 `InviteSexController.BlocksSceneSwitch(id)`，并先尝试 Normal 后重试，说明 InviteSex 的持有状态是 RewardScene 失败的常见原因之一。[E，来自插件]

### 6.4 道具与 MouseGestureActionDispatcher

`MouseGestureActionDispatcher` 是成人道具/内容操作的总入口（RVA 0x93EFB0 起），字段/方法表见 `metadata\gesture_ops_survey.txt`。插件/AI 只调用无参操作方法；原生 UI 可走 `Dispatch(action, panel, option)`。

| 动作 | 插件调用 | 原生方法 | 说明 |
|---|---|---|---|
| Whip | `ToggleWhip()` | `ToggleWhip 0x944FE0` | 鞭子开关；与 `InviteSexController.analWhip`、反应/语音链接 |
| Lotion | `ToggleLotion()` | `ToggleLotion 0x9449C0` | 涂抹/润滑切换 |
| Bukkake | `ToggleBukkake()` | `ToggleBukkake 0x9443E0` | 演出覆盖/开启 |
| Bandage | `ToggleBandage()` | `ToggleBandage 0x944260` | 绷带装扮开关（AI 工具表也列出） |
| FixedVibe | `PlaceFixedVibe()` | `PlaceFixedVibe 0x9407E0` | 放置固定振动器 |
| AnalVibe | `PlaceAnalVibe()` | `PlaceAnalVibe 0x940460` | 放置后道具 |
| NippleRotor | `PlaceNippleRotor()` | `PlaceNippleRotor 0x9409A0` | 放置乳夹/旋转器 |
| Enema | `PlaceEnema()` | `PlaceEnema 0x940620` | 灌肠道具放置 |
| MasturbationMachine | `StartMasturbationMachine()` | `StartMasturbationMachine 0x943BA0` | 机器启动/切换 |
| Penis | `StartPenis()` | `StartPenis 0x943C50` | 下体装备/动作启动 |
| Fellatio | `StartFellatio()` | `StartFellatio 0x943A20` | 行为启动 |
| AnalPenis | `StartAnalPenis()` | `StartAnalPenis 0x943780` | 行为启动/后穴装备 |

其它入口：`ToggleAdultTool(option) 0x943F20`、`TryPerformAdultTool(panel) 0x9450D0`、`TryTogglePlacedToolLikePalette 0x9457C0`、`IsPlacedToolOn 0x93F810`、`IsAdultToolPanel 0x93F620`、`ApplyPanelOption 0x93ECA0`、`RunMiniAction(option) 0x9413B0`。这些方法共同遵循：`IsFeatureUnlocked → IsPanelUsable → 目标道具/场景存在 → 当前模式/InviteSex 不阻挡 → 切换/放置`。[P]

AI 工具面 `ToolNames` 包含 `Whip, Lotion, Bukkake, Bandage, FixedVibe, AnalVibe, NippleRotor, Enema, MasturbationMachine, Penis, Fellatio, AnalPenis`；插件用 `switch` 映射到上表方法，枚举外工具跳过并告警。[E]

### 6.5 MiniActionController

用途：短时、可取消的桥段（贴屏/贴脸、展示、模拟动作），完成后可回到之前 yield 的奖励场景/舞蹈/姿势；可要求玩家点击或重复。

- `MiniActionKind` [E]：`BreastPressToScreen=0, ButtPressToScreen=1, CrotchPressToScreen=2, KissToScreen=3, CrotchMasturbationShow=4, FellatioMime=5, AnalMasturbationShow=6, EnemaSplash=7, HolyWaterSplash=8, BreastPressToFace=9, CrotchPressToFace=10, ButtPressToFace=11`。
- 方法：`CanRun(kind, out reason)`、`CanRunByPlayer(kind, out reason)`、`TryRunByPlayer(kind, askRepeatOnFinish=true)`、`TryRun(kind)`、`TryRun(kind, askRepeatOnFinish)`、`Cancel()`、`CancelWithoutResume()`、`CancelCore`、`TryRunFacePress`、`TryRunButtWait`、`TryRunAnalPress`、`TryRunFaceSitPress`；状态字段 `isRunning, switchAfterCancel, askRepeatOnFinish, yieldedSceneId` 等。
- 规则：进入前检查 `CanRunByPlayer`；如当前已有 yield 的场景/舞蹈则保存 ID；运行期间独占显示层/角色层，结束后可恢复；取消时根据 `switchAfterCancel` 决定立即切换；需要玩家确认的阶段会进入 prompt，玩家取消走 `CancelFacePressPrompt/CancelButtWaitPrompt/CancelRepeatPrompt`。
- AI 插件用 `TryRunByPlayer(miniKind, false)`（不询问重复）[E]。

### 6.6 PhotoModeController

- 7 种构图：`PhotoShotSize { FullBody=0, UpperBody=1, BustUp=2, Face=3, Crotch=4, Chest=5, Butt=6 }` [E]。
- 流程 [E/P]：`MouseGestureActionDispatcher.TakePhoto(size)` → `PhotoModeController.BeginShoot(size)/BeginSnapshot()` → 暂关面板与 UI，临时锁定表情（owner `"Photo"`）→ `PhotoShotCamera` 只渲染角色层并计算全身/半身包围框 → `PhotoComposite` 把背景/边框/白边/Instant 下边合成 → 保存到磁盘（`fileNamePrefix + 时间戳`，`PhotoMemoryStore`）；成功后显示 `savedLine` 变体（避免与上次重复）并在角色脚下短暂提示。快门/打开文件夹音效来自 `shutterSound/folderOpenSound`。
- 取景常量：`minimumCaptureSize=8`、`framePadding(0..0.6)`、`fullBodyHeadroom(0..0.4)`、`MinimumCaptureSize=8`、`HeadTopFromNeckFactor=2.8`、`HeadTopFromBodyFactor=0.12`、`BoundsShoulderFactor=0.4`；边框 `frameBorderRatio(0.01..0.12)`、`instantBottomMultiplier(1..6)`、`uiClearFrames=4`。
- 依赖：`CharacterExpressionController`（拍照前固定表情）、`DesktopCompanionFeatureUIController`（隐藏面板）、`SaveManager`（设置/提示）、`ClipCaptureManager`（保存/分享/投稿文本）。`PhotoFinder/PhotoFinderUnderlayGrabber` 负责抓桌面底层；`PhotoMemoryCapturer` 负责即时照片。照片数据不进奖励解锁。

### 6.7 Dance / Pose

- `DanceController`：`DanceDatabase` + `Animator` + `CharacterAnimationCoordinator` + `ModeController`；`unlockedIds`、`continuousQueue`、`current`、`playOnce`、`continuousEnabled`、`yieldedDanceId`。`StartDance`（参数含 id/连续模式）→ `TryEnter(Dance=6)` → 播动画 + 随机表情（`danceExpressionCandidates`）+ 开始/结束台词；`StopDance` 恢复 Animator 速度与 mode。支持“连续播放队列/单次播放/被更高优先级模式 yield 后恢复”。
- `PoseController`：`PoseDatabase` + `ApplyPose(id)`、`StopPose`；切到 Pose(5)，使用 Animator state/clip、表情、视线与旋转；记录 `LastPoseId` 到保存；支持 yield/reclaim。
- Pose 与 Dance 在 ModeController 中可互相切换（第 5.4 节特例），不必走一般优先级比较；二者都不能压过 Reward/Conversation；Conversation(700) 会抢占 Dance(600)，Reward(800) 会抢占 Conversation。
- AI 调用：`dance.StartDanceOnce(id,"ai")`、`stop_dance → StopDance()`；`pose.ApplyPose(id)`、`stop_pose → StopPose()`；ID 来自保存的 `unlockedDanceIds/unlockedPoseIds` 与 `unlockedItemIds` 的 `dance_*`/`pose_*` 前缀合并。[E]

### 6.8 已知未知

- 已知：ContentMode、Reward Play 所有直接门控和顺序、IsUnlocked 结构（7.4）、敏感度常量、InviteSex BlocksSceneSwitch、道具方法表、MiniAction 枚举、Photo 尺寸、Dance/Pose 模式和恢复。
- 未知：`RewardSceneDefinition.RequiredEventId` 的完整事件系统；`RewardPlaybackPhase` 实际枚举值；`SensitivityConfig` 的速率/上限公式；`InviteSexProfile/Variant` 的资产字段与 `CanStart` 全分支；成人工具的碰撞/放置合法点；Photo 保存目录/文件名格式与分享平台常量（在资产/用户设置）；`DanceController` 连续播放具体随机策略。

## 7. 好感、存档与解锁

### 7.1 好感等级 AffectionLevelController

关键常量 [E]：`PointsPerLevel=10000`、`MaxLevel=999999`、`MaxLevelPoints=9999`、`TrialCapPoints=9999`、`UnlockAllEffectiveLevel=2000`。

字段：`saveManager, stateController, uiController, reactionDatabase, treasureController, automaticGainEnabled, pointsPerSecond, gainDuringRewardPlayback, gainWhileMenuOpen, fallbackLevel, fallbackPoints, fractionalPoints, ...`；生活奖励：`lifeRewardPoints, breakCoachRewardPoints, characterTodoRewardPoints, cpuMonitorRewardPoints, cpuMonitorDailyCap, pomodoroPointsPerMinute, pomodoroMinimumMinutes, pomodoroDailyMinuteCap, lifeRewardCooldownSeconds, lifeRewardDailyCap`。

方法 RVA：`AddPoints 0x978180`、`AddPointsCore 0x977CE0`、`SetValues 0x978E90`、`TryGrantInteractionPoints 0x979300`、`NotifyInteraction 0x978B60`、`TryGrantLifeReward 0x979A10`、`TryGrantPomodoroReward 0x97A000`、`ApplyMaxLevelCap 0x9781A0`、`ApplyTrialAffectionCap 0x978390`、`ShouldAccumulateAutomatically 0x978EC0`。

```csharp
void AddPoints(int amount, string reason) {
    if (amount <= 0) return;                            // [I] 负值不通过 AddPoints 扣
    AddPointsCore(amount, reason, automatic:false);
}
void AddPointsCore(int amount, string reason, bool automatic) {
    // automatic 模式仅在启用且当前模式/菜单状态允许时进入（自动累积开关、Reward 期间开关、菜单期间开关）
    level = data.affectionLevel; points = data.affectionPoints;
    points += amount + fractionalPointsIfAny;           // 自动累积用 fractionalPoints 保留小数
    while (points >= PointsPerLevel && level < MaxLevel) { points -= PointsPerLevel; level++; }
    ApplyTrialAffectionCap();                            // 试用版把等级/点数限制在 9999（具体组合 [I]）
    if (level >= UnlockAllEffectiveLevel) EffectiveLevel = ...; // 2000 级后视为全解锁
    save.affectionLevel = level; save.affectionPoints = points;
    PointsChanged?.Invoke(level, points); if (levelChanged) LevelUp?.Invoke(level);
}
```

- 规则：等级从 1 起，点数为当前级内进度（0..9999）；`NormalizedProgress = points / 10000f`；`EffectiveLevel` 用于解锁计算（达到 2000 级视为全解锁）。`TrialAffectionCap` 达到后发一次性 `TrialAffectionCapReached` 并阻止继续增长。
- 自动累积由 Update 按 `pointsPerSecond` 累积；`gainDuringRewardPlayback`、`gainWhileMenuOpen` 决定是否暂停；`OnApplicationPause` 记录暂停。
- 交互奖励：`NotifyCharacterInteraction/NotifyAutomaticInteraction/NotifyInteraction(reason, origin)` 是静态入口；`TryGrantInteractionPoints(reason)` 是实例实现，使用 `nextInteractionRewardTime` 限频。Reward 高潮奖励走 `RewardSensitivityConfig.ClimaxAffectionPoints`，由 `RewardSceneController` 直接结算，不依赖这里的交互限频（`climaxAffectionGranted` 防重复）。
- 生活奖励使用每日/冷却限额（CPU 监控、番茄钟、休息教练、ToDo、日程/routine）；每项有独立日上限与日期重置逻辑；`TryGrantLifeRewardCore` 实现。

### 7.2 存档 DesktopCompanionSaveData

`CurrentSchemaVersion = 55`，为 `sealed class`，公开字段（`dump.cs` 0x10..）[E]。主要分组：

| 分组 | 字段 |
|---|---|
| 版本/外观 | `schemaVersion, unlockedCostumeIds, currentCostumeId, currentCostumeStage, activeCostumeModifierIds, selectedOutfitId, selectedPantyId, selectedOutfitSetId, outfitUndressStates, selectedBraSetId, pantyOwnerBraSetId, selectedHairStyleId, selectedHairColorId, hairColorEnabled/hairColor, skinColorEnabled/skinColor, selectedSkinColorId, skinType/skinFinish, selectedEyeColorId, bandageDesignId, pubicHairStyle/Color/Id, microbikiniWearState, angelWearState` |
| 奖励/解锁 | `unlockedRewardSceneIds(0x38), unlockedItemIds(0x1D8), unlockedFeatureIds, unlockedDanceIds, unlockedPoseIds, newItemIds, recentUnlocks, unopenedTreasureChests, fixedRewardSequenceIndex, lastTreasureAwardedLevel, collectionCompleted, celebratedAffectionMilestones, seenFeatureIds, seenFeatureIds...` |
| 好感 | `affectionLevel(0x78), affectionPoints(0x7C)` |
| 对话/事件 | `eventHistory, viewedConversationIds, conversationChoiceHistory(limit=100), conversationReplyCount, lastBodyPartReactions` |
| 服装/身体 | `breastSize, breastSpacing, buttSize, bellySize, waistWidth, wearBraBreastShape, hyperBreast*, nippleShapeEnabled/Type, nippleErectGimmick, nippleAreola/Size/Puffy/Length/Color, nipplePaintStyle, nippleTypeSettings, bodyHair...` |
| 位置/相机 | `characterYaw/characterPitch, hasSavedCharacterTransform, characterPosition, characterScale` |
| 互动进度 | `inviteSexClearCount, amaeModeSeenKindIds, clickTrainingUndressLoops, clickTrainingDressLoops, lastHeadPatUnixSeconds, clickTrainingFirst*, penisPositionAdjustments, analPenisAdjustment, lastPoseId, selectedDanceId` |
| 工具/道具 | `toolUndressDisabledTools, toolUndressRecords, audioLipSyncCueTracks, mouseGestureEnabled/Modifier/Bindings/Assignments, shortcutKeysEnabled/Assignments` |
| 内容包 | `localOwnedContentPackIds` |
| 媒体/直播 | `clipOrientation, clipDurationSeconds, clipFrameRate, clipResolution, clipSystemAudioEnabled, clipMicrophoneEnabled, clipEndCardEnabled, clipOpenPostPage, clipIncludePalette` |
| 生活/系统 | `settings(DesktopCompanionUserSettingsData), lastLaunchUtc, lastSavedUtc, cumulativeLaunchDays, sessionWasRunning, consecutiveCrashCount, memoryShards/EarnedTotal/memoryExchangeOwnedIds, treasurePickPoints/Tickets, unopened..., lastSessionEndUtc, lastHomecomingLine, intimacyNextDayGreetingDate` |

- 持久化由 `DesktopCompanionSaveManager` 负责；加载后触发各系统 `ApplySave/HandleSaveLoaded` 订阅。存档 JSON/加密格式、写入原子性、迁移函数链本轮 [U]；重写时保持字段名与 schemaVersion，先只读写自己需要的子集。`DesktopCompanionSaveData.CreateDefault(DesktopCompanionSettings)` 创建默认对象。
- 兼容性注意：`unlockedRewardSceneIds`、`unlockedItemIds`、`unlockedDanceIds/unlockedPoseIds` 并存 —— 见 7.4。

### 7.3 好感到解锁的桥

- `AffectionLevelController` 将 `EffectiveLevel` 暴露给 `RewardCatalog`/`DesktopCompanionItemUnlockController`、`RewardSceneController`、Dance/Pose 等，用来计算可解锁项；`RewardSceneDefinition.requiredAffectionLevel=0` 表示“不靠好感，只靠已有条件/手动解锁”。
- `DesktopCompanionItemUnlockController`：`IsUnlocked(item)`、`IsUnlocked(itemId, initiallyUnlocked)`、`IsItemUnlocked(item)`/`IsItemUnlocked(itemId, initiallyUnlocked)`（static）、`IsCatalogManaged(itemId)`、`IsManuallyUnlocked(itemId)`、`UnlockItem(itemId)`、`IsTrialInitialItem/IsListedAsTrialInitialItem`、`FeatureRescueItemsPerCategory=3`、`manuallyUnlockedIds`、`featureRescueIds`。当目录条目由 `DesktopCompanionRewardCatalog` 管理时，解锁以目录状态（好感等级/事件/宝箱/手动）为准；旧版布尔/列表只在非 catalog-managed 时作为兼容路径。[E/P]
- `RewardSceneDefinition.MeetsRequirements(currentCostumeId, viewedEventIds)`（0x822C60，反汇编）只检查：
  1. `requiredCostumeId` 为空，或 `currentCostumeId.Equals(requiredCostumeId, Ordinal)`；
  2. `requiredEventId` 为空，或 `viewedEventIds.Contains(requiredEventId)`。
  它**不检查** `requiredAffectionLevel`；好感条件在目录解锁/RefreshUnlocks 层。重写时保持此函数语义，同时在目录解锁层实现好感条件，避免“高好感但条目未解锁”被 Play 意外放行。

### 7.4 解锁判定真实关系（关键）

`RewardSceneController.IsUnlocked(string sceneId)` 反汇编（0x81BBB0）：

```csharp
bool IsUnlocked(string sceneId) {
    if (string.IsNullOrWhiteSpace(sceneId)) return false;
    RewardSceneDefinition def = database != null ? database.Get(sceneId) : null;

    if (DesktopCompanionItemUnlockController.IsCatalogManaged(sceneId)) {
        // 目录管理的条目：完全忽略旧字段 unlockedRewardSceneIds，只看目录/物品解锁状态
        if (def == null) return false;
        return DesktopCompanionItemUnlockController.IsItemUnlocked(def);
    }

    // 非目录管理：先看本控制器运行时的 unlockedIds 集合（由 RefreshUnlocks/加载填充）
    if (unlockedIds != null && unlockedIds.Contains(sceneId)) return true;
    if (def == null) return false;
    return DesktopCompanionItemUnlockController.IsItemUnlocked(def);
}
```

结论：
- **`unlockedItemIds` 是主数据**：目录管理条目的解锁状态由 `ItemUnlockController.IsCatalogManaged(id)` + `IsItemUnlocked(def)`（内部读取目录进度/手动解锁/初始解锁）决定。`DesktopCompanionRewardCatalogEntry` 等物品条目与 RewardSceneDefinition 共用该判定。
- **`unlockedRewardSceneIds` 不是 `IsUnlocked` 的直接输入**：它不会在 `IsUnlocked` 中被读取。它是旧版/兼容/展示用列表，可能在 `RefreshUnlocks` 或迁移时被填充；对于 catalog-managed 的 scene，它即使包含该 ID 也不足以放行，必须目录解锁。
- **`RewardSceneController.unlockedIds`（运行时 HashSet，字段 0x90）** 是 `RefreshUnlocks` 的结果缓存；非 catalog-managed 的条目可被它直接放行，然后回退到 `IsItemUnlocked(def)`。
- **插件会话构造印证**：`ReadUnlockedIds("unlockedItemIds")` 取 `reward_*` 前缀，与 `unlockedRewardSceneIds` 合并成候选，再用 `RewardSceneController.IsUnlocked` 过滤；仅当过滤结果为空但有 `reward_*` 时才退回原始前缀列表（兼容/诊断兜底）。因此 AI 看到 `availableRewardScenes` 是“候选 ∩ 当前真实解锁”，而不是简单等于任一存档列表。
- `IsItemUnlocked` 的完整内部（`initiallyUnlocked`、目录进度、好感阈值、事件、内容包、手动解锁）尚未逐指令转写；但 `IsCatalogManaged` 为真时优先级高于 legacy list 是已验证事实。
- 迁移建议：新存档只写 `unlockedItemIds`/目录进度；`unlockedRewardSceneIds` 作为只读镜像或兼容字段保留写入，不参与判定。

### 7.5 已知未知

- 已知：好感常量/主要方法、SaveData 全字段与版本、MeetsRequirements 精确条件、IsUnlocked 精确路径、插件候选构造、物品解锁控制器方法表。
- 未知：`IsItemUnlocked` 静态两重载的完整条件与 catalog 字段；`RefreshUnlocks` 的完整循环（事件、宝箱、内容包、手动、目录）；存档格式/迁移；`EffectiveLevel` 在 2000 级后的精确封顶值；生活奖励各类默认值与日期边界。

## 8. AvatarMode 摄像头 AI 姿态

### 8.1 职责与模型

`AvatarPoseEstimator`（internal sealed，IDisposable）把摄像头帧送进 Unity InferenceEngine 的异步 Worker，输出 33 个身体关键点 + 左右手各 21 个手部关键点；`AvatarBodyRetargeter` 将关键点驱动 Humanoid；`AvatarPoseGame` 用重定向后的骨骼打分做拉伸/舞蹈小游戏；`AvatarMode` 是 `DesktopCompanionFeatureMode=11`，有专属输入/渲染生命周期。

**模型配置**（字段/常量）[E]：
- 资源文件夹 `AvatarMode/`：`detectorAsset`、`poseAsset`、`handAsset` 三份 `ModelAsset`，外加 `anchorsAsset`（2254 个 anchor 的 CSV/TextAsset）。
- 常量：`PoseLandmarkCount=33`、`HandLandmarkCount=21`、`DetectorInputSize=224`、`PoseInputSize=256`、`HandInputSize=224`、`AnchorCount=2254`。
- 阈值：检测器 0.5、姿态存在 0.5、手存在 0.5；`MaxArmSpeed=16`、`MaxArmLengthRatio=1.5`、`RoiDeadband=0.04`、`MaxRejectStreak=2`、`StallSeconds=0.5`。
- Worker：`detectorWorker, poseWorker, handWorkers[]`（双手），对应 `detectorInput/poseInput/handInputs[]`；`AvatarGpuCropper`（GPU 裁剪）；三个模型资产被 detector/pose/双手推理共 4 个执行体使用，即任务描述的“4 模型/4 worker”。

### 8.2 关键方法 RVA

| 方法 | RVA | 职责 |
|---|---|---|
| `TryCreate(out error)` | 0x458C10 | 查找资源、构造 Worker/Tensor/锚点；失败给出 error |
| `Initialize` | 0x455D40 | 创建输入 Tensor、加载 anchors CSV、准备 cropper |
| `SubmitFrame(Texture,bool mirrored,double captureTime)` | 0x458A40 | 接收摄像头帧（可设捕获时间） |
| `SubmitFrameCore` | 0x458600 | 拷贝/转 GPU 裁剪、决定是否启动新推理 |
| `Poll` | 0x4569F0 | 每帧推进阶段状态机、读回结果、发布快照 |
| `StartDetector/FinishDetector` | 0x457DF0 / 0x4543E0 | 检测人体 ROI |
| `StartPose/FinishPose` | 0x458340 / 0x455100 | 基于 ROI 裁剪 256 推理姿态 |
| `StartHand/FinishHand/TryHandCropFromPose` | 0x458080 / 0x454A90 / 0x4590F0 | 左右手 crop 推理与有效性 |
| `Publish/MarkLost/ApplyWorldDepth/RejectArmOutliers/RejectSwappedHands/SmoothRoi` | — | 后处理：置信/深度/手臂离群/左右手交换/ROI 平滑 |
| `Feed(estimator)` / `FeedRaw(...)` | 0x424A90 / 0x4236A0 | Retargeter 输入桥 |
| `AvatarPoseGame.TryCreate/Step` | 0x45BC50 / 0x45B8D0 | 小游戏构造与每帧推进 |

### 8.3 流程伪代码

```csharp
void SubmitFrameCore(Texture src, bool mirrored, double captureTime) {
    if (working) { frameLost = true; return; }             // 单帧在途，丢弃/标记
    CopyToCpu(src, width, height);                         // 或 GPU crop 路径
    if (!tracking || detectorPending == false) StartDetector();
    submittedAt = Now; capturedAt = captureTime >= 0 ? captureTime : Now;
}

void Poll() {
    if (detectorPending && IsDone(detectorWorker.output)) {
        detectorPending = false;
        var box = DecodeDetector(detectorBuffer);          // score >= 0.5
        if (!tracking && box == null) { MarkLost(); return; }
        roi = SmoothRoi(box.center, box.scale); StartPose(roi);
    }
    if (posePending && IsDone(poseWorker.output)) {
        posePending = false;
        DecodePose(poseBuffer, poseWorld, poseVisibility); // 33 点，presence>=0.5
        if (valid) {
           ApplyWorldDepth(); RejectArmOutliers();          // 手臂比例/速度限制
           foreach (hand in 0..1) if (handCandidate) StartHand(hand);
           Publish();
        } else { if (++rejectStreak > MaxRejectStreak) MarkLost(); }
    }
    foreach (hand pending) if (IsDone(hand.Worker.output)) {
        DecodeHand(21 pts); UpdateHandTrackFromLandmarks(hand);
    }
    // 超过 StallSeconds 未完成，计入 StallCount 并 Abandon/ForgetHistory；
    // 结果带 ResultVersion/ResultTime，消费方据此去重。
}
```

- 手部裁剪优先用姿态关键点（腕/肘）估计，再以 `handTrackCenter/Scale` 跟踪；手 presence 低于阈值则 `HandValid=false`；`RejectSwappedHands` 交换左右手候选避免交叉。
- `TryCreate` 加载失败/资源缺失时禁用 AvatarMode，不抛异常；`error` 给 UI/日志。
- 推理后数据为 `Pose[33], PoseVisibility[33], Hands[2][21], HandValid[2]`；Retargeter `Feed(estimator)` 只是把快照拷贝给 `FeedRaw`。
- Retargeter 的归一化/滤波/约束见第 4.3 节。

### 8.4 AvatarPoseGame

- Kind：`None=0, Stretch=1, Dance=2`（嵌套枚举）。
- 常量 [E]：`FadeSeconds=0.4, FollowRate=6, FullScoreDegrees=20, ZeroScoreDegrees=65, PassScore=0.7, JudgeWindowSeconds=1, HintThreshold=0.35`；Stretch：`FirstJudge=3.5, RetryJudge=3, AfterPass=2, MaxTries=3`；Dance：`Hold=3, JudgeAt=2.4`；`IntroSeconds=2, OutroSeconds=2.5`。
- 流程：`TryCreate(kind, animator, retargeter, out message)` 解析可用 `AvatarRestPose` 列表并绑定骨骼（`HeldBone`）；`Begin()` 播 intro，`Step(bodyWeight,deltaTime)` 中 `Advance(now)` 推进阶段；`ApplyPose` 把目标姿态以 `weight` 叠加到角色（跟随真实身体姿态融合）；`Measure` 每帧算 `FrameMatch`（`SegmentScore` 比较用户与角色关节向量），得分带 judge window 平均；到判定点 `Judge`，score >= 0.7 算通过并进入下一姿势/重试；通过/失败时 `SayResult` 触发 `ReactionEmotion` 台词（`DesktopCompanionPresentationController`）；结束进入 outro，`Finished=true`。`Stop()` 可提前结束。
- 打分细节：`SegmentScore(Vector2 user, Character)` 用角度差映射 20°=满分、65°=0 分；`FrameMatch` 返回最差侧与 delta 用于提示（每 0.35 以下显示提示旋转）；缺失追踪超过阈值时 `Hint` 提示；Dance 在 2.4s 时判定，保持到 3s 完成。

### 8.5 已知未知

- 已知：模型/worker 数量、输入尺寸、关键点数量、阈值、生命周期方法、重定向常量、小游戏全部规则常量与步骤。
- 未知：detector 输出解码（anchor 匹配与 NMS）、姿态到世界深度的具体分段函数、手 crop 几何、Worker 使用的 Sentis/InferenceEngine 后端（CPU/GPU）与调度（`Send/Get` 或 `Schedule`）细节；`AvatarRestPose` 资产内容与每步判定权重；摄像头设备选择与镜像关系；AvatarMode 的面板/UI 入口完整流程。

## 9. UI 对话：Presentation / DialogueView / CompanionVoiceLine / Conversation

### 9.1 职责

- **ConversationController**：驱动脚本化对话（阶段台词/选项/回复/自动选择/关闭），并调用表情/语音/对白/好感。
- **DesktopCompanionPresentationController**：原生气泡的唯一出口；对话文本、语音配对、过期时间。
- **DialogueView**：气泡 UI 绘制/输入拖拽；订阅 Presentation 和 Conversation；不做决策。
- **CompanionVoiceLine**：预制语音行解析（RecordedVoiceLibrary/本地化）→ VoiceArbiter → 显示气泡。

### 9.2 关键类与 RVA

| 类型 | 角色 | 关键方法与常量 |
|---|---|---|
| `DesktopCompanionPresentationController` | 气泡/语音 | `ShowDialogue(string) 0xB53DB0`、`ShowDialogue(string,AudioClip,VoiceCategory,float) 0xB53BC0`、`ShowDialogueFor 0xB53AC0`、`HideDialogue/ClearDialogue`、`Update`；`notificationStrength` 时长 `0=>2.5f, 2=>7.0f, 其他=>4.5f`（覆盖 >0 优先）[E] |
| `CompanionVoiceLine` | 台词/语音 | `Say 0x40F470`、`SayShown 0x40F130`、`SayOneOf`；`LocBakedLine.T`；`VoiceResult` |
| `ConversationController` | 对话状态机 | `StartPrompt 0x6D32D0/0x6D3390/0x6D3210`、`Configure 0x6D10D0`；字段：`database, modeController, affectionLevels, expressionController, audioController, saveManager, current, replyText, state, inReplyPhase, choiceResolved, promptCallback, promptChoiceIndex, recentStartTimes[...60s], lastClosedConversationId, ChoiceNudgeSeconds=8, AutoChooseSeconds=20, AutoChosenReplyHoldSeconds=4, phaseVoice, pendingPhaseVoice` |
| `DialogueView` | 气泡视图 | 订阅 `Presentation.DialogueChanged`、气泡拖拽与淡出；`Configure`（conversation,reactions,anchor,camera,interaction,menu） |

### 9.3 流程伪代码

```csharp
// 纯文本 AI 台词：直接走原生气泡（不占 VoiceArbiter，不触发语音）
void ShowDialogue(string dialogue) {                         // 0xB53DB0
    if (string.IsNullOrWhiteSpace(dialogue)) return;
    if (GlobalGate_A != 0) return;                           // 未验证的全局门；正常游戏为 0
    currentDialogue = dialogue.Trim();
    float now = Time.unscaledTime;
    float duration = dialogueDurationOverride > 0
        ? dialogueDurationOverride
        : notificationStrength switch { 0 => 2.5f, 2 => 7.0f, _ => 4.5f };
    dialogueHeldForVoice = false;
    dialogueExpiresAt = now + duration;
    DialogueChanged?.Invoke();
}

// 带语音版本：先过 VoiceArbiter，只有 ShowsBubble 才更新文本
VoiceResult ShowDialogue(string text, AudioClip clip, VoiceCategory cat, float vol) {
    var audio = ResolveCharacterAudio();
    VoiceResult r = audio == null ? VoiceResult.Blocked
        : clip == null ? VoiceArbiter.ToResult(audio.PeekVoice(cat,false))
                       : audio.RequestVoice(clip,cat,vol);
    if (VoiceArbiter.ShowsBubble(r) && !string.IsNullOrWhiteSpace(text) && GlobalGate_A == 0) {
        currentDialogue = text.Trim(); /* 同上计算 expiresAt，但保留给声尾 */
        dialogueExpiresAt = Time.unscaledTime + ResolveDuration();
        DialogueChanged?.Invoke();
    }
    return r;
}

// 预制语音行
VoiceResult SayShown(string japanese, string shown, VoiceCategory cat, float vol,
                     audio, presentation, fallbackClip) {
    if (string.IsNullOrWhiteSpace(japanese)) return VoiceResult.Dropped;
    if (presentation == null) presentation = FindPresentation();
    audio ??= RecordedVoiceLibrary.ResolveAudio();
    var clip = RecordedVoiceLibrary.Resolve(japanese, fallbackClip, false);
    VoiceResult r = audio == null ? Blocked
        : clip == null ? VoiceArbiter.ToResult(audio.PeekVoice(cat,false))
                       : audio.RequestVoice(clip,cat,vol);
    if (VoiceArbiter.ShowsBubble(r) && presentation != null)
        presentation.ShowDialogue(shown);
    return r;
}
```

- `DialogueChanged` 无参事件；`DialogueView` 自己读 `CurrentDialogue/IsDialogueVisible` 并刷新文本、位置、气泡可见性。`dialogueHeldForVoice=true` 时 `Update` 根据 `CharacterReactionAudioController` 声音剩余时间延长显示，`voiceTailSeconds` 为余量；否则按 `dialogueExpiresAt` 隐藏。
- `notificationStrength` 枚举：0 最快（2.5s），2 最长（7s），默认 4.5s；这是**文本时长**，不是语音时长。
- AI 插件 `say` 动作：临时 `AllowAiDialogue=true`，调用 `ShowDialogue(text)`，恢复标志；原生配音/预制行在 AI 接管期间由各 Prefix 抑制为 `Blocked/Dropped`。`ShowDialogue` 不触发语音、不表达情绪、不改变表情/解锁。

ConversationController 状态机 [P]：
1. `StartPrompt(def)` 检查 `CanRun(Conversation=7)`、是否活跃、重复启动窗口/最近开始时间（60s 窗口限频）→ `TryEnter(Conversation)` → 设置 `current`、`state`、`currentStartedAt`、`inReplyPhase=false`，播放阶段语音并展示第一段文本。
2. 提示阶段显示选项；`choiceResolved=false`。选项由 `promptCallback` 返回索引；`promptUsesChoiceAffection` 决定是否按选项加减好感。
3. 等待 8s 触发 nudge 台词；20s 自动选择（`autoChoiceDisabled/autoChose` 控制）；`choicesWaitingForVoice` 控制等语音播完再显示；`autoChose` 后回复保留 4s 再关闭。
4. 选择后设置 `choiceResolved=true`、`replyText`、`inReplyPhase=true`，展示回复 + 表情/语音版本；关闭时 `lastClosedConversationId/lastClosedAt` 记录、写回存档 `viewedConversationIds`/`conversationChoiceHistory`、恢复 Normal 或等待 reclaimer。
5. `Changed/StateChanged` 事件通知 DialogueView/UI；`CloseByUser/Close` 可由输入关闭；`CloseReplyAfterHold` 延迟关闭。

### 9.4 已知未知

- 已知：ShowDialogue 两种重载、语音行解析与仲裁结果、气泡时长、Conversation 的关键字段/限频/自动选择常量、DialogueView 的订阅关系。
- 未知：`GlobalGate_A`（全局字节门）的业务语义；`DialogueState` 枚举实际值；Conversation 各阶段的精确动画/表情/语音映射（在 `ConversationDefinition` 资产）；`ChoiceNudgeLines/ClosedWithoutChoiceLines` 文案；气泡文本打字机/排版/拖动实现；`DialogueView` 与 `ConversationController` 的完整回调顺序。

## 10. 内容包与授权：ContentEntitlement / ContentPack

### 10.1 职责

- 内容包（`packId`，如 `base_game`, `costume_pack_01`）将物品/服装/奖励场景/舞蹈/姿势等标记为依赖包；未拥有包时这些条目从数据库过滤/显示为不可用。
- 授权服务有三种策略：`AllOwned=0`（开发/当前默认）、`BaseGameOnly=1`、`Local=2`（读取本地已拥有包列表）。未来可接 Steam/DLsite/FANZA 产品 ID。
- 过滤发生在数据访问层（`ContentPackFilter<T>`）与 UI 构建层；内容包变更通过 `ContentEntitlement.Changed` + `Generation` 通知全系统刷新。

### 10.2 关键类与成员（[E]）

| 类型 | 成员 |
|---|---|
| `ContentEntitlement`（static） | `service, catalog, Generation, Changed`；`Configure(catalog,service) 0x676A30`、`SetService`、`HasEntitlement(packId) 0x676B70`、`IsAvailable(IContentPackMember) 0x676CE0`、`NotifyChanged`、`ResetToDefault`、`AllOwned` |
| `ContentEntitlementSource` | `AllOwned=0, BaseGameOnly=1, Local=2` |
| `IContentEntitlementService` 实现 | `BaseGameEntitlementService`、`LocalContentEntitlementService`、`AllContentEntitlementService` |
| `ContentEntitlementController`（MonoBehaviour） | `catalog, saveManager, source(0x30), localService, ownedBuffer`；`Awake/OnEnable/OnDestroy/HandleSaveLoaded`、`SetPackOwned(packId,owned) 0x676650`、`IsPackOwned 0x6761D0`、`SetSource 0x676890`、`ApplyService`、`SaveOwned`、`CanTogglePacks` |
| `ContentPackDefinition` | `packId, displayName, description, baseGame, steamDlcAppId, dlsiteProductId, fanzaProductId`；`SetData(...)` |
| `ContentPackCatalog` | `BaseGamePackId="base_game"`、`packs`；`Packs/MutablePacks`、`IsBaseGamePackId`、`Find(packId)`、`CollectAdditionalPacks(buffer)` |
| `ContentPackFilter<T>` | 以包的可用性过滤类型列表（缓存/按 Generation 刷新） |
| `IContentPackMember` | 物品通过 `ContentPackId`/`ItemId`/`InitiallyUnlocked` 参与过滤 |

### 10.3 伪代码

```csharp
bool HasEntitlement(string packId) {
    if (string.IsNullOrWhiteSpace(packId)) return true;            // [I] 未标包视为本体
    if (ContentPackCatalog.IsBaseGamePackId(packId)) return true;  // base_game 恒真
    if (service == null) return false;                             // 未配置服务
    return service.HasEntitlement(packId);                         // AllOwned=>true / BaseGameOnly=>false / Local=>set.Contains
}

bool IsAvailable(IContentPackMember item) {
    if (item == null) return false;
    // 1) 读取 item 的包 ID（空/base_game 直接可用）
    // 2) HasEntitlement(packId) 为 false 则不可用
    // 3) 再叠加 item 自身的 InitiallyUnlocked/目录条件（由调用方/解锁控制器处理）
    return HasEntitlement(item.ContentPackId ?? "base_game");
}

// 本地包开关（仅 Local source + CanTogglePacks）
bool SetPackOwned(string packId, bool owned) {
    if (!CanTogglePacks) return false;
    if (owned) localService.owned.Add(packId); else localService.owned.Remove(packId);
    save.localOwnedContentPackIds = localService.owned.ToList();    // 触发保存
    NotifyChanged();                    // Generation++, Changed?.Invoke()
    return true;
}
```

- `HasEntitlement` 在 0x676B70 的可确定部分：空/`base_game` 返回 true；`service==null` 返回 false；其余委托给 service。[E/P；`Local` 集合的具体字段偏移未核对]
- `ContentEntitlementController` 加载存档时从 `localOwnedContentPackIds` 恢复本地已拥有包；`Source` 默认 `AllOwned`（当前未接商店时全部内容可见）。`SetPackOwned` 只在 `Local` 且 `CanTogglePacks` 时可写；写后立即通知所有 `ContentPackFilter` 重新过滤。
- 生成/试用逻辑：`TrialLockedItemDefinition` 用于试用版 UI 的锁定占位；`IsTrialInitialItem`、`IsCatalogManaged` 与内容包授权共同决定可显示性。内容包 ID 可与物品 ID 一同出现在 `unlockedItemIds`，但**拥有包不等于物品解锁**：包可见性过滤与物品进度/好感/事件解锁是两层。
- 数据访问层：各 `*Database`（Costume/RewardScene/Dance/Pose/RewardCatalog 等）内部持有 `ContentPackFilter<T>`，在 `Generation` 变化时重建索引；`Get(id)` 对未拥有包条目返回 null 或跳过（具体行为依数据库实现）。重写时应统一为“读取时过滤 + 变更事件失效缓存”。

### 10.4 已知未知

- 已知：枚举、包字段、Catalog API、Entitlement 静态入口/控制器的完整方法表、`base_game` 常量、三种 service 名、存档 `localOwnedContentPackIds`。
- 未知：service 接口方法名与 `HasEntitlement` 的精确空值处理（已部分反汇编）；`ContentPackFilter` 是按 Generation 惰性重建还是缓存；各数据库对“未拥有包条目”是隐藏还是显示锁定；Steam/DLsite/FANZA 实际接入（字段已预留，当前未实现）。

## 11. 重建 MVP 的模块优先级与可复用接口

### 11.1 现状（截至本次重建进度）

- Unity 工程：`H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild`（6000.0.67f1），Assets 21,705 文件/7.2 GB；1,587 个 AssetRipper 占位脚本（方法体为空）；`Assets/Scripts/Rebuild` 下 5 个纯 C# 等逻辑脚本 + asmdef（`DESKTOP_HEART_REBUILD` 默认不编译）；场景 2、Prefab 96、AnimationClip 678、Material 1689、PNG 3352、OGG 1915；Shader 为 Dummy；manifest 只有 31 个内置 modules。
- 已有等价实现：`ai_emotion\reconstructed`（EmotionEngine/TouchRouter/TakeoverPolicy/ChatCompletionsRequest/Program）与 `plugin`/`sidecar`；已验证（旧日志）侧车规则/LLM 动作能经插件落到原生 API。
- 结论：**已经可用的不是 Unity 运行时，而是“AI 情绪/侧车/原生 API 调用契约”与静态规格**。Unity 侧先做可编译/可运行的最小垂直切片，不要先等 7 GB 资产全部导入。

### 11.2 优先级（建议）

| 优先级 | 模块 | 目标/验收 | 依赖的规格节 |
|---|---|---|---|
| **P0** | 数据模型 + 存档骨架 | `DesktopCompanionSaveData`（字段名/版本 55）+ `AffectionLevelController` 纯逻辑（10000/level、Max/Trial/EffectiveLevel）；存档往返测试 | 7 |
| **P0** | 模式仲裁器 | `DesktopCompanionModeController` 原样移植（Priority 表、TryEnter/CanRun、Pose↔Dance 特例、reclaimer/orphan）；单元测试覆盖 13 模式组合 | 5 |
| **P0** | 触摸输入 + 反应路由 | 把 `TouchRouter` 接入桌面指针/矩形命中；实现 CharacterTouchController 手势细分与 Emit 门控；输出 TouchEvent 到 AI/反应；用 15 部位 × 5 手势矩阵测试 | 1 |
| **P0** | 解锁判定 | `ItemUnlockController.IsCatalogManaged/IsItemUnlocked` + `RewardSceneController.IsUnlocked`、`MeetsRequirements`；确保旧 `unlockedRewardSceneIds` 不越过目录解锁；用保存样本/单元测试验证 | 6.2, 7.3–7.4 |
| **P1** | 表情合成 | 先静态 BlendShape 定义 + 15 基础类型 + 临时/优先级/眨眼；AI 侧车 `expression/priority/blink` 全链路回归；再导入 164 条 Face 数据 | 2 |
| **P1** | 对话气泡 + 语音仲裁 | `ShowDialogue` 三时长与 VoiceResult/VoiceArbiter 决策；AI `say` 不占语音、原生 `CompanionVoiceLine` 被抑制；对话脚本最小状态机 | 3, 9 |
| **P1** | 奖励场景门控与最小播放器 | 只先做 `Play` 门控/模式/requestId/失败回退 + 空动画占位，不先接全部 96+ 场景；UI 占位驱动 | 6.2, 7.4 |
| **P1** | 功能面板/动作分发 | 建立 `FeaturePanel` 枚举与 `MouseGestureActionDispatcher` 的动作表；AI 工具/内容等级/拍照/小动作调用先走空实现 + 日志 | 5.5, 6.4–6.6 |
| **P2** | 口型/视线/Idle/重定向 | `CharacterLipSyncController` 真实 viseme；`CharacterGazeController`；`CharacterIdlePoses` 8 姿势；`AvatarBodyRetargeter` 纯关键点版本（先无摄像头，用测试数据） | 3, 4 |
| **P2** | AvatarMode 推理 | 引入 Unity InferenceEngine（需补 manifest 包声明与模型），按 `AvatarPoseEstimator` 阶段机接入；四 Worker/模型尺寸/阈值保持；摄像头权限与降级 | 8 |
| **P2** | Dance/Pose/Photo/Invite/MiniAction | 真实资产播放与 UI；先复用数据库接口与模式/reclaimer，后补资源 | 6.3, 6.5, 6.7 |
| **P3** | 内容包/授权 | 先实现 `AllOwned`/`base_game` 与过滤事件；商店 service 留接口 | 10 |
| **P3** | MagicaCloth2/物理与全部美术 | 依赖包与资产导入后再接；不影响逻辑验收 | 4 |

### 11.3 可复用接口清单

1. **`DesktopHeart.Reconstructed.TouchRouter`**（`ai_emotion\reconstructed\TouchRouter.cs`）
   - `record TouchEvent(Part, Gesture, HeldSeconds, TravelPixels, ClickCount, Timestamp?)`、`Record(TouchEvent, now) -> int`、`CountInWindow(part, now)`、`Snapshot()`、`GetStats(now)`、`Reset()`。
   - 用途：AI/规则层重复窗口统计；与第 1 节输入层解耦，不要把它当原生反应选择器。
2. **`EmotionEngine`**
   - `SetAvailableExpressions`、`Decay(now)`、`ApplyDelta(dict, gain)`、`ApplyEvents(events, now)`、`TakePendingLlmEvents()`、`RuleActions(now)`、`Snapshot()`、`Reset()`；阈值/权重 `RuleThresholds/RuleConfig` 在类中定义。
   - 用途：把原生 TouchEvent 转成情绪并产出 `expression/say/dance/pose/...` 规则动作；输入/输出字段与 `sidecar\emotion_server.py` 保持一致。
3. **`TakeoverPolicy`**
   - `WithAiDialogue(Action showDialogue)`、`Describe()`；决定 AI 接管时原生对话/语音哪些放行、哪些抑制。对应原生命令 `ShowDialogue(string)` 临时放行。
4. **`ChatCompletionsRequest`**
   - `NormalizeChatUrl`、`SerializeBody`、`BuildHeaders`、`CreateHttpRequest`；只负责 OpenAI 兼容请求，不依赖 Unity。
5. **侧车 `/session` 字典**：`availableExpressions, currentExpression, availableDances, availablePoses, availableRewardScenes, availableMiniActions, availableTools, availableContentModes, availablePhotoSizes`。
   - 来源：插件从原生控制器读取；重写时实现同样的“当前可用 ID 枚举”，即可让现有 sidecar/规则继续工作，不需要改 Prompt 协议。
6. **Action 协议（JSON）**：`kind = expression|priority|clear_priority|reset_expression|blink|say|dance|stop_dance|pose|stop_pose|reward_scene|tool|mini_action|content_mode|photo|stop_reward|stop_all`。
   - 原生落点表见 `spec\ai_takeover_contract.md`；其中 `reward_scene` 的失败重试/ForceNormal 逻辑应在新 MVP 中保留诊断点（`IsUnlocked/requiredCostume/BlocksSceneSwitch/mode` 四项日志）。
7. **重建工程脚本**：`EmotionEngine.cs/TouchRouter.cs/TakeoverPolicy.cs/ChatCompletionsRequest.cs/Program.cs` 可直接作为 `DesktopHeart.Reconstructed` 参考实现；建议复制为独立 asmdef 并去掉对 System.Text.Json 的依赖冲突（Unity 工程里放 `Assets/Plugins/Rebuild` 或统一用 Newtonsoft.Json）。
8. **数据资产导入**：优先导入/解析 `RewardSceneDatabase`、`CharacterExpressionDatabase`、`ItemUnlockController`/`RewardCatalog`、`DesktopCompanionSaveData` 的 ScriptableObject/CSV/TSV；其余 3,352 PNG/1,915 OGG/678 AnimationClip 是后置美术工作，不应阻塞 P0 逻辑验证。

### 11.4 验收矩阵（最小）

- 触摸：15 部位 × 5 手势 × 内容等级 3 档 → 反应类型/回调次数/clickCount。
- 模式：`Priority` 13×13 组合、Pose↔Dance 矩阵、orphan 8s 释放、holdProbe 保留。
- 表情：临时过期、priority 覆盖、clear、reset 回基础、disabled ID 拒绝、blink 仅 allowBlink。
- 语音：Play/Queue/Drop/Blocked 四态 × 两类 ShowDialogue。
- 解锁：catalog-managed 与非 managed、legacy `unlockedRewardSceneIds` 存在但未解锁、requiredCostume 缺失/未解锁、InviteSex 阻挡、模式抢占失败。
- Avatar：四 Worker 就绪/一帧丢帧/连续拒绝 streak/超时；小游戏 20°/65° 边界与 0.7 通过线。

## 12. 全局未决问题（重写前建议优先验证）

1. **`DesktopCompanionSaveManager` 序列化格式/迁移**：是否 ES3 加密、字段压缩、原子写入；决定 MVP 存档兼容策略。
2. **`IsItemUnlocked` / `RefreshUnlocks` 完整条件**：尤其是好感等级、事件、宝箱、内容包如何共同决定 catalog 解锁。
3. **`RewardSceneController.PlayInternal` 后半段**：阶段时长、动画事件与敏感度公式的逐分支映射（原始文件 `reward_playinternal_full.txt` 已有 749 条指令，可继续分段转写）。
4. **`VoiceArbiter.Decide` 比较表**：同类别/子优先级（79/80）的替换或排队规则。
5. **`CharacterExpressionController.RebuildTargets`**：priority/temporary/base 权重混合与过渡覆盖的真实数学。
6. **`AudioLipSyncController` 分析管线**：采样窗口、阈值曲线、Music/Game/Chat 各模式的音源与行为差异。
7. **`AvatarPoseEstimator` 解码细节**：anchor 匹配/NMS、手部 crop、Worker 后端。
8. **`InviteSexController.CanStart`**：所有阻挡/试用/时段条件；这是 RewardScene 失败的第二高概率来源。
9. **`DesktopCompanionFeatureUIController.IsPanelUsable`** 与 `FeaturePanel→FeatureId` 映射：AI 动作被拒时的主要门控。
10. **`ContentPackFilter<T>` 与各数据库的过滤语义**：未拥有包是返回 null 还是从 All 列表移除；决定 UI/计数/解锁逻辑。

---
生成：game-spec-writer；证据以 `recon\spec\class_extract2.txt`、`enum_extract.txt` 与 `ai_emotion\decompiled\key_functions.md` 为准。本文所有 RVA 均可由 `recon\decompiled\il2cppdumper\dump.cs` 复核。
