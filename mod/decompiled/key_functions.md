# DesktopHeart 关键函数反汇编分析

## 0. 证据与边界

- 静态样本：`H:\F261216R3-verify\GameAssembly.dll`（53,523,968 字节）
- SHA-256：`dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3`
- PE ImageBase：`0x180000000`，`SizeOfImage=0x35CC000`
- 方法 RVA/签名来源：`H:\F261216R3-rework\metadata\dump_skeleton.cs`；RVA 到文件偏移由 pefile 解析节表完成。
- 反汇编器：`H:\F261216R3-rework\ai_emotion\tools\decompile\disasm_key_functions.py`（pefile + capstone 5.0.7，x86-64 Intel 语法）。
- 原始输出：`decompiled\asm\*.asm`，索引 `decompiled\asm\_index.tsv`。
- 反汇编方式：从入口 RVA 线性反汇编，主路径遇到第一个 `ret` 或 `int3` 截止；编译器放在 `ret` 之后的提前返回块/异常块，作为“out-of-line block”从跳转目标单独线性反汇编，每个块同样在 `ret`/`int3` 截止。`_index.tsv` 的 `instructions` 只统计主路径，`extra_blocks` 记录附加块数量。
- **本文所有结论均为静态分析。没有启动游戏进程做运行验证；寄存器/字段偏移/枚举数值/调用语义均标注为推断。** 需要运行验证的项目统一列在第 10 节。
- IL2CPP 生成的是 C++ 原生代码而非托管 IL；下面给出的“伪代码”是依据 x64 指令和调用点还原的等价描述，不是原始 C#。

标注约定：

- **[观察]**：指令/常量/调用目标可以直接从反汇编读出。
- **[推断]**：根据调用签名、字段顺序、相邻方法或插件源码推断，尚未运行验证。
- **[未验证]**：目前无法从该函数体静态确定。

---

## 1. 函数清单

| 文件 | 方法 | RVA | 文件偏移 | 主路径指令 | 附加块 |
|---|---|---|---:|---:|---:|
| [CharacterTouchController_Emit.asm](asm/CharacterTouchController_Emit.asm) | `CharacterTouchController::Emit` | `0x607460` | `0x605e60` | 118 | 0 |
| [CharacterTouchController_RegisterClick.asm](asm/CharacterTouchController_RegisterClick.asm) | `CharacterTouchController::RegisterClick` | `0x607ce0` | `0x6066e0` | 144 | 4 |
| [CharacterTouchController_FlushPendingSingleClick.asm](asm/CharacterTouchController_FlushPendingSingleClick.asm) | `CharacterTouchController::FlushPendingSingleClick(bool)` | `0x607670` | `0x606070` | 55 | 0 |
| [CompanionVoiceLine_Say.asm](asm/CompanionVoiceLine_Say.asm) | `CompanionVoiceLine::Say` | `0x40f470` | `0x40de70` | 48 | 0 |
| [CompanionVoiceLine_SayShown.asm](asm/CompanionVoiceLine_SayShown.asm) | `CompanionVoiceLine::SayShown` | `0x40f130` | `0x40db30` | 188 | 2 |
| [CompanionVoiceLine_SayOneOf.asm](asm/CompanionVoiceLine_SayOneOf.asm) | `CompanionVoiceLine::SayOneOf` | `0x40ef10` | `0x40d910` | 130 | 0 |
| [Presentation_ShowDialogue_string.asm](asm/Presentation_ShowDialogue_string.asm) | `DesktopCompanionPresentationController::ShowDialogue(string)` | `0xb53db0` | `0xb527b0` | 60 | 1 |
| [Presentation_ShowDialogue_string_audio_voice_float.asm](asm/Presentation_ShowDialogue_string_audio_voice_float.asm) | `DesktopCompanionPresentationController::ShowDialogue(string, AudioClip, VoiceCategory, float)` | `0xb53bc0` | `0xb525c0` | 122 | 1 |
| [Presentation_ShowDialogueFor.asm](asm/Presentation_ShowDialogueFor.asm) | `DesktopCompanionPresentationController::ShowDialogueFor(string, float)` | `0xb53ac0` | `0xb524c0` | 64 | 1 |
| [ConversationReactionSpeaker_Say_filter.asm](asm/ConversationReactionSpeaker_Say_filter.asm) | `ConversationReactionSpeaker::Say`（`ConversationReactionFilter&`） | `0x6de740` | `0x6dd140` | 349 | 1 |
| [ConversationReactionSpeaker_Say_emotion.asm](asm/ConversationReactionSpeaker_Say_emotion.asm) | `ConversationReactionSpeaker::Say`（`ReactionEmotion`） | `0x6de5b0` | `0x6dcfb0` | 94 | 0 |
| [CharacterReactionAudioController_RequestVoice.asm](asm/CharacterReactionAudioController_RequestVoice.asm) | `CharacterReactionAudioController::RequestVoice(AudioClip, VoiceCategory, float)` | `0x5bdd60` | `0x5bc760` | 44 | 0 |
| [CharacterReactionAudioController_RequestVoice_struct.asm](asm/CharacterReactionAudioController_RequestVoice_struct.asm) | `CharacterReactionAudioController::RequestVoice(VoiceRequest&)` | `0x5bdbe0` | `0x5bc5e0` | 73 | 3 |
| [CharacterExpressionController_ApplyTemporaryExpressionById.asm](asm/CharacterExpressionController_ApplyTemporaryExpressionById.asm) | `CharacterExpressionController::ApplyTemporaryExpressionById(string, float)` | `0x5735a0` | `0x571fa0` | 29 | 1 |
| [CharacterExpressionController_ApplyTemporaryExpressionById4.asm](asm/CharacterExpressionController_ApplyTemporaryExpressionById4.asm) | `CharacterExpressionController::ApplyTemporaryExpressionById(string, float, float, float)` | `0x573630` | `0x572030` | 37 | 1 |
| [CharacterExpressionController_SetPriorityExpression.asm](asm/CharacterExpressionController_SetPriorityExpression.asm) | `CharacterExpressionController::SetPriorityExpression(string, string)` | `0x575f50` | `0x574950` | 9 | 0 |
| [CharacterExpressionController_ClearPriorityExpression.asm](asm/CharacterExpressionController_ClearPriorityExpression.asm) | `CharacterExpressionController::ClearPriorityExpression(string)` | `0x573ae0` | `0x5724e0` | 28 | 1 |
| [CharacterExpressionController_TriggerBlink.asm](asm/CharacterExpressionController_TriggerBlink.asm) | `CharacterExpressionController::TriggerBlink()` | `0x576210` | `0x574c10` | 9 | 0 |
| [CharacterExpressionController_ResetExpression.asm](asm/CharacterExpressionController_ResetExpression.asm) | `CharacterExpressionController::ResetExpression()` | `0x5754f0` | `0x573ef0` | 36 | 0 |
| [ReactionMonologueController_TrySpeak.asm](asm/ReactionMonologueController_TrySpeak.asm) | `ReactionMonologueController::TrySpeak()` | `0x704db0` | `0x7037b0` | 44 | 1 |

调用图概览：

```text
触摸：
  Unity 输入/指针处理 -> CharacterTouchController.Emit
      -> TouchRecognized(Action<CharacterTouchEvent>)  // 插件无法直接订阅，改 patch Emit
      -> 插件 Harmony Prefix: AIEmotionBehaviour.OnGameTouch -> /tick

预设语音：
  CompanionVoiceLine.Say
      -> LocBakedLine.T(japanese)
      -> CompanionVoiceLine.SayShown
          -> RecordedVoiceLibrary.Resolve / CharacterReactionAudioController.RequestVoice
          -> VoiceArbiter.Decide -> BeginVoice / EnqueueVoice / Dropped / Blocked
          -> VoiceArbiter.ShowsBubble -> PresentationController.ShowDialogue(string)

预设对话/反应：
  ConversationReactionSpeaker.Say(emotion)
      -> ConversationReactionSpeaker.Say(filter)
          -> CanSpeak(priority) / TryPlayRandom(...) / PresentationController.ShowDialogue(string)
          -> RecordedVoiceLibrary.TryPlayLine(...)

表情：
  ApplyTemporaryExpressionById(string,float) / (string,float,float,float)
      -> ResolveEnabled(this,id,false) -> CharacterExpressionDefinition.get_ExpressionId()
      -> temporaryExpressionId / temporaryExpressionExpiresAt / targetsDirty

AI 动作（插件 -> 原生）：
  say              -> DesktopCompanionPresentationController.ShowDialogue(text)
  expression       -> CharacterExpressionController.ApplyTemporaryExpressionById(id,seconds)
  priority         -> CharacterExpressionController.SetPriorityExpression("ai",id)
  clear_priority   -> CharacterExpressionController.ClearPriorityExpression("ai")
  blink            -> CharacterExpressionController.TriggerBlink()
  reset_expression -> CharacterExpressionController.ResetExpression()
```

---

## 2. CharacterTouchController::Emit（RVA 0x607460）

**签名（骨架）**

```csharp
void Emit(CharacterBodyPart bodyPart, CharacterTouchGesture gesture,
          Vector2 screenPosition, float heldSeconds, float travelPixels, int clickCount)
```

**寄存器读取 [观察]**

- `rcx` = `this`，保存在 `rbx`。
- `rdx` = `CharacterBodyPart` 对象，保存在 `rsi`；在 `0x6074cb..0x6074ce` 以 `UnityEngine.Object::op_Equality(bodyPart, null)` 判空。
- `r8d` = `gesture`，保存在 `r15d`。
- `r9` 保存为 8 字节并拆成两个 `float` 存入事件（`0x607488`、`0x6077595..0x60775b2`），对应 `Vector2 screenPosition`。
- 入栈参数 `[rbp+0x67]`、`[rbp+0x6f]`、`[rbp+0x77]` 分别被 `maxss`/`cmp+cmov` 处理为 `max(0, heldSeconds)`、`max(0, travelPixels)`、`max(1, clickCount)` [推断：对应三个尾参数，顺序来自签名]。

**还原伪代码 [推断]**

```csharp
void Emit(CharacterBodyPart bodyPart, CharacterTouchGesture gesture, Vector2 screenPos,
          float held, float travel, int clicks)
{
    // 0x607473..0x6074a4: 一次性 IL2CPP 元数据/类初始化
    if (bodyPart == null) return;                         // 0x6074ce op_Equality

    if (!IsTouchAllowed())                                 // 0x6074e0
    {
        var probe = this.clickOnlyAllowance;               // this+0xC0 [推断字段名]
        if (probe == null) return;                         // 0x6074e9..0x6074f0
        if (!probe.Invoke()) return;                       // 委托调用 -> [rbp+0x4f]
        if ((gesture & ~4) != 0) return;                   // 0x607519，只接受数值 4 的手势 [语义未验证]
    }

    Vector3 worldPos = ResolveWorldPosition(bodyPart, screenPos, out Collider hitCollider); // 0x60754c

    var callback = this.TouchRecognized;                   // this+0xC8 [推断]
    if (callback == null) return;                          // 0x607558..0x60755b

    var ev = new CharacterTouchEvent(
        bodyPart, gesture, screenPos, worldPos, hitCollider,
        held:   Math.Max(0f, held),                        // maxss xmm2, [rbp+0x67]
        travel: Math.Max(0f, travel),                      // maxss xmm3, [rbp+0x6f]
        clicks: Math.Max(1, clicks));                      // cmp/cmovge, [rbp+0x77]

    callback(ev);                                          // 0x607628: rax=[r14+0x18], rcx=[r14+0x40], rdx=&ev
}
```

**关键条件分支**

1. `bodyPart == null` -> 直接返回。
2. `IsTouchAllowed()==false` 时走“click-only”分支：
   - `clickOnlyAllowance` 为空或回调返回 `false` -> 返回；
   - `(gesture & 0xFFFFFFFB) != 0` -> 返回（即只放行数值为 4 的手势；该值对应 `Click` 还是 `RapidClick` 未从元数据常量确认）。
3. `TouchRecognized` 委托为空 -> 不触发回调。
4. 无异常抛出路径；所有路径最后在 `0x607651 ret` 汇合。

**调用链**

- `0x6074e0 -> IsTouchAllowed`（RVA `0x607b40`）
- `0x60754c -> ResolveWorldPosition`（RVA `0x6081e0`，sret 返回 `Vector3`，带 `Collider&`）
- `0x6075e1..0x60763c` 构造事件并调用 `TouchRecognized` 委托；没有调用 `RegisterClick` / `FlushPendingSingleClick`（这些是 `Emit` 的上游）。

**与插件/侧车对应关系**

- 插件 `TouchEmitPatch` 用 Harmony **Prefix** 在原生 `Emit` 执行前读取 `bodyPart.BodyPart.ToString()`、`gesture.ToString()`、`heldSeconds`、`travelPixels`、`clickCount`，然后 `AIEmotionBehaviour.OnGameTouch` 入队；每 100ms 的 `/tick` 发送的 `events[]` 就是这些字段。
- 侧车 `EmotionEngine.apply_events` 只消费 `part/gesture/held/travel/clicks`，不消费 `screenPosition`、世界坐标或 `TouchRecognized` 事件对象。
- **重要边界 [观察+推断]**：插件 Prefix 在原生方法体之前运行，因此即使原生 `Emit` 随后因 `bodyPart==null`、`IsTouchAllowed()==false`、click-only 限制或 `TouchRecognized==null` 提前返回，插件仍可能把这次调用上报给侧车。侧车看到的“触摸”集合与原生实际触发 `TouchRecognized` 的集合不保证一致；若需要严格一致，应在 Prefix 复刻这些 gating 或改为 Postfix 只在成功调用后上报。
- 插件自测 `SelfTestTouch` 直接调用 `touch.Emit(target, Click, Vector2.zero, 0.6f, 12f, 1)`：`held=0.6`、`travel=12`、`clicks=1` 会通过上述 `max` 处理进入事件。

---

## 3. CompanionVoiceLine::Say（RVA 0x40f470）

**签名（骨架）**

```csharp
VoiceResult Say(string japanese, VoiceCategory category, float volumeMultiplier,
                CharacterReactionAudioController audio,
                DesktopCompanionPresentationController presentation,
                AudioClip fallbackVoice)
```

**观察**

- 参数寄存器：`rcx=japanese`（保存到 `rbx`），`edx=category`（保存到 `ebp`），`xmm2=volumeMultiplier`（保存到 `xmm6`），`r9=audio`（保存到 `rsi`）；`presentation` 与 `fallbackVoice` 从调用者栈参数读取（`[rsp+0x80]`、`[rsp+0x88]`）[推断：与 `SayShown` 的调用约定一致]。
- `0x40f4ad..0x40f4b7`：`String.IsNullOrWhiteSpace(japanese)`；为真时 `eax=2` 并返回。
- `0x40f4c3`：`LocBakedLine::T(japanese, null)`（RVA `0xb59d30`）返回本地化后的显示文本 `rdi`。
- `0x40f4e0..0x40f514`：调用 `CompanionVoiceLine::SayShown(japanese, shown, category, volumeMultiplier, audio, presentation, fallbackVoice)`，直接返回其 `VoiceResult`。
- 静态初始化检查（`0x40f47f..0x40f4a4`）只是 IL2CPP metadata 初始化，不是业务条件。

**伪代码**

```csharp
static VoiceResult Say(string japanese, VoiceCategory category, float volume,
                       CharacterReactionAudioController audio,
                       DesktopCompanionPresentationController presentation,
                       AudioClip fallbackVoice)
{
    if (string.IsNullOrWhiteSpace(japanese))
        return VoiceResult.Dropped;          // eax = 2 [枚举值由顺序推断]
    string shown = LocBakedLine.T(japanese, null);
    return SayShown(japanese, shown, category, volume, audio, presentation, fallbackVoice);
}
```

**与插件/侧车对应关系**

- 插件 `CompanionVoiceLineSayPatch` 是 Prefix：`SuppressionGate.BlockNative` 为真时写 `__result = VoiceResult.Blocked`（数值 3）并跳过整个函数；因此 `LocBakedLine.T` 与 `SayShown` 都不会执行。
- 插件同时 patch 了 `SayShown`，所以即使某个原生调用绕过 `Say` 直接调用 `SayShown`，也会被同一个门控挡下。
- 侧车的 `say` 动作不是通过 `CompanionVoiceLine.Say` 播放，而是直接调用 `DesktopCompanionPresentationController.ShowDialogue(text)`（无语音）。因此插件的 `AllowAiDialogue` 只需要放行 `ShowDialogue`，`CompanionVoiceLine.Say` 在 AI say 期间仍应被抑制。
- `VoiceResult` 枚举顺序（`Played=0, Queued=1, Dropped=2, Blocked=3`）来自元数据字段顺序与函数中 `mov eax,2/3` 的对照，**[推断，未运行验证]**。

---

## 4. DesktopCompanionPresentationController::ShowDialogue(string)（RVA 0xb53db0）

**签名**

```csharp
void ShowDialogue(string dialogue)
```

**观察到的字段访问 [字段名由骨架顺序与调用模式推断]**

| this 偏移 | 推断字段 | 证据 |
|---|---|---|
| `+0x30` | `notificationStrength` | 与常量选择逻辑一起读取/比较 |
| `+0x48` | `currentDialogue` | 写入 `dialogue.Trim()`，随后写屏障 |
| `+0x50` | `dialogueHeldForVoice` | 写入字节 0 |
| `+0x54` | `dialogueExpiresAt` | 写入 `now + duration` |
| `+0x58` | `dialogueDurationOverride` | `>0` 时覆盖强度时长 |
| `+0x68` | `DialogueChanged` | 非空时调用无参委托 |

**还原伪代码 [推断]**

```csharp
void ShowDialogue(string dialogue)
{
    if (string.IsNullOrWhiteSpace(dialogue)) return;       // 0xb53dc5
    if (GlobalGate_A != 0) return;                          // 0xb53ddd..0xb53dfe，语义未验证
    if (dialogue == null) throw NullReference();            // 0xb53e07 -> 0x18024c080/int3
    currentDialogue = dialogue.Trim();                      // 0xb53e12
    float now = Time.unscaledTime;                          // 0xb53e29
    float duration;
    if (this.dialogueDurationOverride > 0f)                 // 0xb53e2e..0xb53e39
        duration = this.dialogueDurationOverride;
    else
        duration = this.notificationStrength switch          // 0xb53e3b..0xb53e63
        {
            0 => 2.5f,                                      // 0x40200000
            2 => 7.0f,                                      // 0x40e00000
            _ => 4.5f,                                      // 0x40900000
        };
    this.dialogueHeldForVoice = false;
    this.dialogueExpiresAt = now + duration;
    this.DialogueChanged?.Invoke();                         // 0xb53e68..0xb53e8a
}
```

**分支与常量**

- `IsNullOrWhiteSpace` 为真 -> 跳到 `0xb53e8c` 正常返回。
- `[0x182de6418]+0xB8` 指向字节，非 0 -> 正常返回；这个全局门的具体含义（暂停/界面屏蔽/导览等）**未验证**。
- 传入 null 的防御路径跳到 out-of-line `0xb53e97`：调用 `0x18024c080` 后 `int3`，形态上是 IL2CPP 空引用/运行时异常辅助函数 [推断]。
- 三个时长常量直接由 `.rdata` 浮点数解码：`2.5`、`4.5`、`7.0` 秒。
- 无返回值；最终 `0xb53e96 ret`。

**与插件/侧车对应关系**

- 插件 `PresentationShowDialogueTextPatch` Prefix 直接返回 `!SuppressionGate.BlockNative`：
  - `BlockNative==true` -> 原生整个函数跳过，文本气泡不更新；
  - `BlockNative==false`（AiMode 关、SuppressNative 关，或插件的 `AllowAiDialogue==true`）-> 正常执行。
- 侧车 `say` 动作在插件 `AIEmotionBehaviour.ExecuteAction` 中先 `AllowAiDialogue=true`，再调用 `presentation.ShowDialogue(text)`，最后恢复。因此文本会进入原生 `currentDialogue`，触发 `DialogueChanged`，由游戏自己的气泡 UI 显示。
- 侧车不能控制气泡显示时长；时长由游戏 `notificationStrength`/`dialogueDurationOverride` 决定（默认分支 2.5/4.5/7.0 秒）。插件没有调用 `ShowDialogueFor` 来指定秒数。
- `ShowDialogueFor(string,float)`（RVA `0xb53ac0`）同构，使用 `max(seconds, 默认/覆盖时长)` 计算过期时间；插件同样用 `ShowDialogueForPatch` 抑制。

---

## 5. DesktopCompanionPresentationController::ShowDialogue(string, AudioClip, VoiceCategory, float)（RVA 0xb53bc0）

**签名**

```csharp
VoiceResult ShowDialogue(string dialogue, AudioClip voice, VoiceCategory category, float volumeMultiplier)
```

**观察到的调用与分支**

1. `0xb53c07 -> ResolveCharacterAudio()`（RVA `0xb539d0`）得到 `CharacterReactionAudioController`，保存到 `rdi`。
2. `UnityEngine.Object::op_Equality(characterAudio, null)`（`0xb53c2c`）：
   - 若相等 -> `edi=3`（`Blocked`），跳到 `0xb53ca2`。
3. 否则再判 `op_Equality(voice, null)`（`0xb53c52`）：
   - `voice != null`：`RequestVoice(characterAudio, voice, category, volumeMultiplier, 0)`（`0xb53c7c`，RVA `0x5bdd60`）-> `edi=result`；
   - `voice == null`：`PeekVoice(characterAudio, category, false)`（`0xb53c8b`）-> `VoiceArbiter::ToResult(decision, false)`（`0xb53c94`）-> `edi=result`。
4. `VoiceArbiter::ShowsBubble(result)`（`0xb53ca6`）：
   - 返回 `false` -> 跳过气泡更新，直接返回 `result`。
   - 返回 `true` 且 `dialogue` 非空白且全局门 `[0x182de6418]+0xB8` 首字节为 0 -> 与 `ShowDialogue(string)` 相同的 `currentDialogue=Trim`、过期时间、`dialogueHeldForVoice=false`、`DialogueChanged` 调用。
5. 返回 `edi`（`VoiceResult`）。

**伪代码**

```csharp
VoiceResult ShowDialogue(string dialogue, AudioClip voice, VoiceCategory category, float volume)
{
    var audio = ResolveCharacterAudio();
    int result;
    if (audio == null)
        result = (int)VoiceResult.Blocked;                    // 3
    else if (voice == null)
        result = VoiceArbiter.ToResult(audio.PeekVoice(category, false));
    else
        result = (int)audio.RequestVoice(voice, category, volume, null);

    if (VoiceArbiter.ShowsBubble(result) &&
        !string.IsNullOrWhiteSpace(dialogue) &&
        GlobalGate_A == 0)
    {
        currentDialogue = dialogue.Trim();
        dialogueExpiresAt = Time.unscaledTime + ResolveDuration();
        dialogueHeldForVoice = false;
        DialogueChanged?.Invoke();
    }
    return (VoiceResult)result;
}
```

**插件对应关系**

- 插件 `PresentationShowDialogueVoicePatch` 在 `BlockNative` 时写 `__result = VoiceResult.Blocked`（3）并短路整个方法；既不 `ResolveCharacterAudio`，也不 `RequestVoice`/`PeekVoice`，更不会更新气泡。
- 该重载不是侧车 `say` 使用的 API；侧车 `say` 用纯文本 `ShowDialogue(string)`。此重载主要用于游戏原生带语音的对白（由其它原生逻辑调用）。
- 因插件对 `CharacterReactionAudioController.RequestVoice` 也有 Prefix，即便其它路径进入 `RequestVoice` 也会被单独拦截；`ShowDialogue(voice)` 这一层的 hook 是双重保险。
- 字段偏移与 `VoiceResult` 数值仍是静态推断，见第 10 节。

---

## 6. CompanionVoiceLine::SayShown（RVA 0x40f130，补充）

**为什么分析**：插件同时 patch `Say` 与 `SayShown`；`Say` 观察到的唯一调用目标就是 `SayShown`。

**观察到的流程**

- `0x40f185..0x40f18f`：`string.IsNullOrWhiteSpace(japanese)` -> out-of-line `0x40f45b` 设置 `eax=2`（`Dropped`）返回。
- `0x40f1c3`：`op_Inequality(presentationArg, null)`；若传入的 presentation 为空则尝试从全局/静态找 presentation（`0x40f1d0..0x40f2ee`，含 `0xd66c70` 调用）。
- `0x40f330 -> RecordedVoiceLibrary.ResolveAudio()`（RVA `0x43c340`）得到 `audio`。
- `0x40f35b -> RecordedVoiceLibrary.Resolve(japanese, fallbackVoice, false)`（RVA `0x43c460`）得到实际 `AudioClip`。
- 后续与 `ShowDialogue(voice)` 相同的三态：
  - `audio == null` -> `ebx=3`（Blocked）；
  - `clip == null` -> `audio.PeekVoice(category,false)` + `VoiceArbiter.ToResult(...)`；
  - 否则 `audio.RequestVoice(clip, category, volume, null)`（`0x40f3cd`，RVA `0x5bdd60`）。
- `0x40f3f7 -> ShowsBubble(result)`；为真且 presentation 非空 -> `presentation.ShowDialogue(shown)`（`0x40f434`，RVA `0xb53db0`）；最终返回 `result`（`eax=ebx`）。
- out-of-line `0x40f462` 是空引用异常辅助路径（`0x18024c080` + `int3`）。

**插件对应关系**

- 插件 `CompanionVoiceLineSayShownPatch` 在门控命中时写 `__result = VoiceResult.Blocked` 并跳过整个函数，所以 `ResolveAudio/Resolve/RequestVoice/ShowDialogue` 都不会发生。
- 即使不移除 `Say` 的 patch，单独 patch `SayShown` 也能拦截 `Say` 的正常路径；两个 patch 同时存在属于冗余保险。
- 侧车不调用 `SayShown`。

---

## 7. ConversationReactionSpeaker::Say 两个重载

### 7.1 `Say(text, priority, ConversationReactionFilter& filter, fallback, parts, category)`（RVA 0x6de740，349 条指令）

**调用约定观察**：函数入口没有把 `rcx` 当作实例保存，而是直接把 `rcx` 当字符串传给 `String::IsNullOrWhiteSpace`（`0x6dea59`）；`edx` 作为 priority 传给 `CanSpeak`（`0x6de7d2`）。因此该方法是**静态方法** [观察；骨架未显示 static 关键字]。

**还原分支结构 [推断]**

```csharp
static bool Say(string text, ConversationReactionPriority priority,
                ref ConversationReactionFilter filter,
                DesktopCompanionPresentationController fallback,
                ConversationReactionParts parts, VoiceCategory? category)
{
    if (!CanSpeak(priority))                         // 0x6de7d5
    {
        SuppressedCount++;                           // 0x6dec7f..0x6ded17
        return false;
    }

    // 解析/更新 filter 与 category 等状态：0x6de7e2..0x6de8f6
    // 其中包含 static 初始化、0x24b9f0 调用和 100/400 常量选择
    var audio = RecordedVoiceLibrary.ResolveAudio(); // 0x6de90d
    if (audio != null &&
        audio.PeekVoice(chosenCategory, false) == 1) // 0x6de94c..0x6de954
    {
        // 0x6de96b..0x6de97c: 记录/调整内部状态后返回
        return false;
    }

    bool hasRecording = false;
    if ((parts & ConversationReactionParts.Voice) != 0 &&
        !string.IsNullOrWhiteSpace(text))            // 0x6dea4e..0x6dea5e
        hasRecording = RecordedVoiceLibrary.HasRecording(text);

    // 若已有录音，把 Voice 位从 parts 去掉，避免 TryPlayRandom 与 TryPlayLine 重复播音；
    // 没有录音则保留原 parts，由 TryPlayRandom 自己处理。
    var partsForRandom = hasRecording ? (parts & ~Voice) : parts;

    if (controller != null &&
        controller.TryPlayRandom(ref filter, text, partsForRandom, out playedId, chosenCategory))
    {
        if (hasRecording)
            RecordedVoiceLibrary.TryPlayLine(text, chosenCategory, 1f, null); // 0x6deb53
        // 0x6deb6d..0x6deb86: 记录 playedId / Mark(priority)
        Mark(priority);
        return true;
    }

    if (fallback != null && !string.IsNullOrWhiteSpace(text))
    {
        fallback.ShowDialogue(text);                 // 0x6debd8 -> RVA 0xb53db0
        if (hasRecording)
            RecordedVoiceLibrary.TryPlayLine(...);   // 0x6dec0f
        Mark(priority);
        return true;
    }

    if (hasRecording && RecordedVoiceLibrary.TryPlayLine(...))
    {
        Mark(priority);
        return true;
    }

    return false;                                    // 0x6ded1a
}
```

**关键分支/常量 [观察]**

- `CanSpeak(priority)==false` -> 读取静态 `SuppressedCount`，`inc` 后写回，返回 `false`。
- `PeekVoice(chosenCategory, false) == 1` -> 走“已有待播语音”分支并返回 `false`；`1` 在 `VoiceDecision` 枚举中对应 `Drop`。
- `parts` 的第 3 位（值 `4`，`ConversationReactionParts.Voice`）与 `HasRecording(text)` 联合决定是否清理 `Voice` 位。
- 优先级参数 `r12d` 在与 `3` 比较时选择 `100` 或 `400` 常量（`0x6de8e5..0x6de8f3`，`cmovl`）：`priority >= 3` 用 `400`，否则用 `100`。这两个数值的物理单位/字段用途**未验证**（可能与 hold 秒数或语音时长有关）。
- `fallback.ShowDialogue(text)` 是直接调用第 4 节的纯文本重载，因此会被插件的 `PresentationShowDialogueTextPatch` 拦截。
- `RecordedVoiceLibrary.TryPlayLine` 内部会走 `RequestVoice`，因此会被插件的 `VoiceRequestPatch` 拦截。
- 多个空引用分支跳到 `0x6ded30`；out-of-line 块为 `call 0x18024c080; int3`，是空引用/运行时异常辅助路径 [观察]。主路径 `ret` 在 `0x6ded2f`。

**与插件/侧车对应关系**

- 插件**没有**直接 patch `ConversationReactionSpeaker.Say`。门控依赖下游 `ShowDialogue`、`RequestVoice` 与 `ReactionMonologueController.TrySpeak` 的 Prefix。
- 因此该函数的非语言副作用（`Mark(priority)`、`TryPlayRandom` 内可能的表情/姿态/动画部分、`SuppressedCount` 计数、`TryPlayRandom` 的状态更新）仍可能在 AI 模式下发生；只有文本气泡/语音请求会在下游被拦截。
- 侧车收不到原生对话/反应事件，也没有对应端点；AI 模式与原生反应系统是“旁路并行 + 语言层压制”，不是完全接管。
- 若运行中发现 AI 模式仍出现原生表情/姿态切换，可考虑增加对 `ConversationReactionSpeaker.Say` 或 `TryPlayRandom` 的直接门控；当前插件未做。

### 7.2 `Say(text, priority, ReactionEmotion emotion, fallback, parts, category)`（RVA 0x6de5b0）

- 静态方法形态：`rcx=text`、`edx=priority`、`r8d=emotion`、`r9=fallback`，`parts/category` 在栈上。
- 在栈上清零/构造一个 `ConversationReactionFilter` 局部对象（`0x6de5fd..0x6de6a2`），把 `emotion` 转成 filter（调用 `0xf31620`），然后调用 7.1 的 filter 重载（`0x6de711`，RVA `0x6de740`），原样返回其 bool。
- 从 `0x6de6f3` 的传参可见：`r8=&filter`、`r9=fallback`、栈上 `parts`（`[rsp+0x20]` 来自 `[rbp+0x70]`）、`category`（`[rsp+0x28]` 来自栈参数）等。
- 插件未 patch 此重载；最终仍走 7.1，再下游被拦截。

---

## 8. CharacterReactionAudioController::RequestVoice 两个重载

### 8.1 `RequestVoice(AudioClip clip, VoiceCategory category, float volumeMultiplier)`（RVA 0x5bdd60）

- 在栈上清零一块 `VoiceRequest` 结构（`0x5bdd63..0x5bdde2`），填入：
  - 传入的 `clip`、`category`、`volumeMultiplier`；
  - 若干默认布尔/浮点字段：两处字节 `1`（`[rsp+0x28]`、`[rsp+0x30]`），一处 `1.0f`（`[rsp+0x38]`，`0x2702c18` 低 dword `0x3f800000`），其余为 0。
- 调用 `VoiceRequest::.ctor`（`0x43fbe0`）构造结构，再调用 `RequestVoice(VoiceRequest&)`（`0x5bdbe0`），返回其结果。
- 字段到构造函数参数的对应关系没有逐个解析；可确定的是该包装器只做“默认请求对象 + 委托”。插件 `PresetVoiceRequestPatch` 在 Prefix 直接写 `__result = VoiceResult.Dropped`（2）并跳过包装器。

### 8.2 `RequestVoice(VoiceRequest& request)`（RVA 0x5bdbe0）

**观察到的控制流**

```text
if (this == null) return 2;                                // 0x5bdc36 -> 0x5bdd3e(Dropped)
if (request.clip == null) return 2;                        // 0x5bdc63 -> 0x5bdd3e(Dropped)
if (this.voiceSource == null) {                            // this+0x28 [字段名推断]
    InvokeOnStartSafely(request.onStart, this);
    return 3;                                              // Blocked
}
state = CaptureVoiceState(this);                           // 0x5bc0b0
decision = VoiceArbiter::Decide(state, request, false);    // 0x43f950
switch (decision) {
    case 0: BeginVoice(this, request, false); return 0;    // Played
    case 1: return 2;                                      // Dropped
    case 2: return EnqueueVoice(this, request, false) ? 1 : 2; // Queued / Dropped
    case 3: InvokeOnStartSafely(request.onStart, this); return 3; // Blocked
    default: return 2;                                     // Dropped
}
```

**数值依据 [观察+推断]**

- `VoiceResult` 枚举顺序：`Played=0, Queued=1, Dropped=2, Blocked=3`。
- 主路径末尾 `mov eax,3`（`0x5bdce4`）与 out-of-line `0x5bdd3e` 的 `mov eax,2` 明确给出 3/2。
- `BeginVoice` 路径 `xor eax,eax` -> 0；`EnqueueVoice` 路径 `neg al; sbb eax,eax; add eax,2` -> `EnqueueVoice` 返回 true 得 1，否则 2。
- `VoiceDecision` 顺序（`Play=0, Drop=1, Queue=2, Blocked=3`）与 `decide` 返回值的四路分支一一对应 [推断]。

**与插件/侧车对应关系**

- 插件 `PresetVoiceRequestPatch` Prefix：门控命中时 `__result = VoiceResult.Dropped`（2）并短路；因此不会调用 `Decide`、`BeginVoice`、`EnqueueVoice` 或 `onStart` 回调。
- `ShowDialogue(voice)` 和 `SayShown` 在调用 `RequestVoice` 前会先 `ResolveCharacterAudio`；插件对 `RequestVoice` 的拦截覆盖了它们后面的路径。
- 侧车没有“播放原生语音片段”的动作；`say` 只显示文本，不会触发这里的任何逻辑。

---

## 9. CharacterExpressionController 系列

### 9.1 `ApplyTemporaryExpressionById(string id, float durationSeconds)`（RVA 0x5735a0）

**伪代码 [推断]**

```csharp
bool ApplyTemporaryExpressionById(string id, float durationSeconds)
{
    var def = ResolveEnabled(this, id, false);              // RVA 0x5756e0
    if (def == null) return false;                          // 0x5735bc -> out-of-line 0x57361b，al 保持 0
    string resolvedId = def.get_ExpressionId();             // RVA 0x578560
    this.temporaryExpressionId = resolvedId;                // this+0xD8
    float now = Time.unscaledTime;                          // 0x23133e0
    float duration = Math.Max(0.05f, durationSeconds);      // 常量 0.05f @ 0x2702d34
    this.temporaryExpressionExpiresAt = now + duration;     // this+0xE0
    this.temporaryTransitionOverride = -1.0f;               // this+0x114，0xBF800000
    this.targetsDirty = true;                               // this+0x10D
    return true;
}
```

**观察**

- `durationSeconds` 从 `xmm2` 保存到 `xmm6`（`0x5735ae`）。
- 下限常量 `0.05f`：`0x182702d34` 处低 dword `0x3d4ccccd`。
- `Time::get_unscaledTime` 返回值在 `xmm0`，与 `max(0.05, duration)` 相加后写入 `this+0xE0`。
- `this+0xD8` 写入前有写屏障调用（`0x18024b0d0`，编译器辅助函数，未在托管元数据里命名；不是业务调用）。
- 字段名 `temporaryExpressionId` / `temporaryExpressionExpiresAt` / `temporaryTransitionOverride` / `targetsDirty` 是按骨架字段顺序和赋值语义推断；偏移本身是观察值。
- 返回 `false` 的 out-of-line 块不重新清 `eax`：因 `def==null` 时 `rax=0`，`al=0`，所以返回 false。
- 最短持续时间 0.05 秒，意味着传入 0 或负数不会立即过期，而是至少 0.05 秒。

### 9.2 `ApplyTemporaryExpressionById(string id, float durationSeconds, float blushOverride, float transitionOverride)`（RVA 0x573630）

- 前半段与 9.1 相同：`ResolveEnabled` 为空 -> false；写 `this+0xD8`、`Time.unscaledTime`、`max(0.05f, duration)` -> `this+0xE0`。
- 随后读取一个浮点栈参数（`[rsp+0x60]`），将它 clamp 到 `[-1, 1]`：
  - 先与 `-1.0f`（`0xBF800000`）比较，小于则取 -1；
  - 再与 `1.0f`（`0x3F800000`）比较，大于则取 1；
  - 结果写入 `this+0x114`。
- 置 `al=1`、`isDirty` 字节（`this+0x10D`）=1，返回 true。
- **未解决点**：该函数体只消费了一个可选浮点参数；另一个可选参数（`blushOverride` 或 `transitionOverride`）在本函数体内没有可见的读取/写入。`this+0x114` 对应 `temporaryTransitionOverride` 的可能性较大，但**不能用当前静态证据确定哪个参数被用、哪个被忽略**。需要运行或更完整的类型 offset 信息验证。

### 9.3 侧车动作与插件调用对应

插件 `AIEmotionBehaviour.ExecuteAction`：

| 侧车动作 | 插件调用 | 原生函数 | 说明 |
|---|---|---|---|
| `expression` | `expr.ApplyTemporaryExpressionById(id, seconds)` | 9.1 | 默认 3f 秒；侧车规则 3.5s、LLM 输出经 clamp 到 0.5..30s；原生再强制最小 0.05s |
| `priority` | `expr.SetPriorityExpression("ai", id)` | 0x575f50（包装） | 见 9.4 |
| `clear_priority` | `expr.ClearPriorityExpression("ai")` | 0x573ae0 | 见 9.5 |
| `blink` | `expr.TriggerBlink()` | 0x576210 | 见 9.6 |
| `reset_expression` | `expr.ResetExpression()` | 0x5754f0 | 见 9.7 |

侧车返回的 `seconds` 会原样传给插件；只有 LLM 动作在侧车端经过 `clamp(..., 0.5, 30.0)`，规则动作固定 3.5s。原生 `ApplyTemporaryExpressionById` 的 0.05 下限和游戏内部其他状态（`ResolveEnabled`、优先级队列、表情权重）可能覆盖侧车预期。

### 9.4 `SetPriorityExpression(string owner, string expressionId)`（RVA 0x575f50，包装）

- 不直接实现优先级逻辑，而是准备默认浮点参数后调用 5 参数重载 `SetPriorityExpression(owner, id, blushOverride, transitionOverride, weightScale)`（RVA `0x575f90`，未包含在本轮反汇编目标中）。
- 观察到：
  - `xmm0 = 1.0f`，`xmm3 = -1.0f`（`.rdata` 常量）；
  - `[rsp+0x28] = 1.0f`、`[rsp+0x20] = -1.0f`、`[rsp+0x30] = 0`；
  - 保留 `rcx=this`、`rdx=owner`、`r8=expressionId`，调用 `0x575f90`，返回其 bool。
- 即：插件用的 2 参数重载使用默认覆盖值（-1.0、1.0）与零值权重/占位；具体槽位对应需反汇编 5 参数重载确认 [未验证]。
- 侧车 `priority` 动作调用此包装，`seconds` 在插件侧维护 `priorityUntil`，到期后自动 `ClearPriorityExpression("ai")`；侧车 `clear_priority` 则显式清除。

### 9.5 `ClearPriorityExpression(string owner)`（RVA 0x573ae0）

- `owner` 为空白 -> 直接返回（`0x573b18`）。
- 从 `this+0xB8` 取优先级字典/集合，若为 null -> out-of-line 空引用异常路径。
- 调用 `0x180e800a0`（泛型 `Dictionary<string,...>.Remove` 或类似方法，未被当前骨架映射标注）移除 `owner`。
- 若 Remove 返回 true -> `this+0x10D = 1`（标记 targets 需要重建）；返回 void。
- 插件用固定 owner `"ai"`；移除成功才会置脏标记，未命中则无操作。

### 9.6 `TriggerBlink()`（RVA 0x576210）

- 调用 `Time.unscaledTime`，把结果写入 `this+0x100`（推断为 `blinkStartedTime` 或下一次闪烁时间字段），直接返回。
- 不触及 `targetsDirty`；实际眨眼混合由 `LateUpdate` 处理（未反汇编）。
- 侧车 `blink` 动作直接映射到这里。

### 9.7 `ResetExpression()`（RVA 0x5754f0）

- 若 `this+0xD8`（temporaryExpressionId）非空白：
  - 清空为 null（写屏障），`this+0xE0 = -inf`（`0xFF800000`），`this+0x114 = -1.0f`，`this+0x10D = 1`。
- 然后 `this+0xF8 = 0`（推断为 `prioritySequence` 或当前优先级状态重置）。
- 从静态 `0x182e2d9d0` 取默认枚举值，调用 `Enum.ToString()`，再调用 `ApplyBaseExpressionId(this, defaultName, true, 0)`（RVA `0x5731a0`），恢复基础表情。
- 侧车 `reset_expression` 动作调用这里；会同时清临时表情、重置优先级序号并回退基础表情，副作用范围大于“只清侧车动作”。

---

## 10. ReactionMonologueController::TrySpeak（RVA 0x704db0，补充）

- 先调用 `ResolveReferences(this, false)`（RVA `0x703aa0`）。
- 观察到三个随机门控，依次读取 `this+0xbc`、`this+0xb0`、`this+0xa0`，与 `UnityEngine.Random.value` 比较（`comiss field, random; jbe skip`）：只有概率字段大于随机数时才尝试对应分支。
  1. `field+0xbc > rand` -> `TrySpeakVoiceOnly()`（`0x7048d0`），返回 true 则结束；
  2. `field+0xb0 > rand` -> `TrySpeakStageLine()`（`0x7046b0`）；
  3. `field+0xa0 > rand` -> `TrySpeakRecordedLine()`（`0x7041e0`）；
  4. 最后一定尝试 `TrySpeakReactionMonologue()`（`0x703df0`）。
- 任一返回 true -> 函数返回 true（`0x704e34..0x704e3b`）；否则 out-of-line `0x704e3c` 是一段尾部跳转块（跳到 `0x7046b0` 的 `TrySpeakStageLine` 尾调用路径）[静态观察；为何在 monologue 失败后再次尾调用 stage line 的实际语义未验证]。
- 插件 `MonologueTrySpeakPatch` Prefix 在门控命中时写 `__result = false` 并返回 false，因此以上四种分支全部跳过。
- 侧车没有“待机独白”动作类型；该 patch 只是让 AI 模式期间原生独白静默，避免与侧车 LLM 回应叠加。
- 插件的 `TrySpeak` patch 签名无参数，与静态方法/实例方法形式一致；若 Harmony 绑定失败，日志中会显示 patch 异常（需运行日志验证）。

---

## 11. 与插件/侧车的整合结论

### 11.1 抑制门控真值表（与 `TakeoverPolicy` 一致）

`BlockNative = AiMode && SuppressNative && !AllowAiDialogue`；命中时各 Prefix 行为：

| 原生方法 | Prefix 结果 | 说明 |
|---|---|---|
| `Presentation.ShowDialogue(string)` | `false` 跳过 | 气泡文本不更新 |
| `Presentation.ShowDialogueFor(string,float)` | `false` 跳过 | 定时气泡不更新 |
| `Presentation.ShowDialogue(string,AudioClip,VoiceCategory,float)` | `__result=Blocked(3)` | 不请求语音、不更新气泡 |
| `CompanionVoiceLine.Say` | `__result=Blocked(3)` | 跳过本地化与 SayShown |
| `CompanionVoiceLine.SayShown` | `__result=Blocked(3)` | 跳过语音仲裁与气泡 |
| `CompanionVoiceLine.SayOneOf` | `__result=""` | 不返回台词 |
| `CharacterReactionAudioController.RequestVoice(AudioClip,...)` | `__result=Dropped(2)` | 跳过仲裁/队列/回调 |
| `ReactionMonologueController.TrySpeak` | `__result=false` | 跳过独白抽选 |

### 11.2 侧车动作 -> 插件 -> 原生 API

| 侧车返回动作 | 插件实现 | 原生入口 | 静态验证到的效果 |
|---|---|---|---|
| `say` | 临时 `AllowAiDialogue=true` -> `presentation.ShowDialogue(text)` | `0xb53db0` | 写 `currentDialogue`、设置过期时间、触发 `DialogueChanged`；无语音 |
| `expression` | `expr.ApplyTemporaryExpressionById(id, seconds)` | `0x5735a0` | 解析定义、写临时 id/到期时间、标记 dirty；至少 0.05s |
| `priority` | `expr.SetPriorityExpression("ai", id)` | `0x575f50` -> `0x575f90` | 写入优先级 owner 的表达式；插件定时清除 |
| `clear_priority` | `expr.ClearPriorityExpression("ai")` | `0x573ae0` | 移除 owner，成功则标记 dirty |
| `blink` | `expr.TriggerBlink()` | `0x576210` | 写闪烁起始时间戳 |
| `reset_expression` | `expr.ResetExpression()` | `0x5754f0` | 清临时表情/优先级序列，回退基础表情 |

### 11.3 已发现的集成边界

1. **触摸采集早于原生 gating**：`Emit` Prefix 捕获所有调用，而原生 `Emit` 可能因 `bodyPart` 为空、`IsTouchAllowed`、click-only 限制、`TouchRecognized` 为空而提前返回；侧车事件流可能包含“原生未识别”的触摸。需要决定是否在插件 Prefix 中复刻 gating，或改 Postfix/在回调点采集。
2. **只压制语言层，不完全接管原生反应**：`ConversationReactionSpeaker.Say`、`TryPlayRandom` 和表情/姿态相关逻辑没有被直接 patch；AI 模式下原生反应仍可能改变表情、姿态或内部反应状态，只是语音/气泡被下游拦截。
3. **原生表情与侧车表达式竞争**：插件 `expression`/`priority` 写入同一 `CharacterExpressionController`；原生反应、剧情脚本、自动表情、优先级过期（侧车不感知）都可能覆盖侧车选择。`priority` 的清除由插件本地 timer 维护，侧车不参与；`ApplyTemporaryExpressionById` 的 0.05s 下限和 `ResolveEnabled` 失败会使动作无效果。
4. **`say` 时长不可控**：`ShowDialogue(string)` 的过期时间由游戏 `notificationStrength`/`dialogueDurationOverride` 决定（2.5/4.5/7.0s 默认档）；侧车 `seconds` 只对 `expression`/`priority` 生效（LLM `say` 没有时长字段）。如果希望 AI 气泡时长与 LLM 输出对应，需要改调 `ShowDialogueFor`（但当前插件未调用并且该函数也被 Prefix 按同一门控拦截，需要临时放行 `AllowAiDialogue`）。
5. **侧车不感知的原生状态**：`ConversationReactionSpeaker` 的 `SuppressedCount`、`Mark(priority)`、`TryPlayRandom` 的结果、`CharacterExpressionController` 的当前有效表情、`AffectionLevelController` 的等级/点数仅单向由插件 `/tick` 上报 `state`，侧车不会回写游戏好感；AI 情绪向量与游戏内部好感/状态是两套独立数据。
6. **静态未解析项**：全局门 `[0x182de6418]+0xB8` 的含义、`clickOnlyAllowance` 与手势值 4 的语义、`ConversationReactionSpeaker` 中 100/400 的含义、4 参数 `ApplyTemporaryExpressionById` 哪个可选参数被写入 `+0x114`、`VoiceDecision` 数值映射、多个 `0x1802xxxxx` 编译器辅助函数（元数据初始化、写屏障、空引用抛异常等）均未在本轮运行验证。

---

## 12. 需要运行验证的清单

- [ ] 在游戏内触发一次原生触摸（非 SelfTest），确认 `CharacterTouchController.Emit` Prefix 捕获次数与原生 `TouchRecognized` 回调次数是否一致，尤其在不允许触摸/click-only 区域。
- [ ] 用 `F9` 切换 AiMode，验证 `BlockNative` 真值表 8 种组合下原生气泡/语音/独白是否完全静默（当前仅静态核对）。
- [ ] 触发原生 `ConversationReactionSpeaker` 反应，观察 AI 模式下表情/姿态是否仍变化（验证第 11.3 节第 2 点）。
- [ ] 调用 AI `say` 时记录 `currentDialogue`、`dialogueExpiresAt`、`notificationStrength`，确认 2.5/4.5/7.0 秒档位实际值及 UI 显示。
- [ ] 用 IL2CPP 运行时或调试器确认 `ApplyTemporaryExpressionById` 的写字段偏移与 `blushOverride/transitionOverride` 参数映射，以及 0.05s 下限。
- [ ] 通过实际 `VoiceResult` 数值验证 `Played/Queued/Dropped/Blocked = 0/1/2/3`，以及 `VoiceArbiter::Decide` 返回值到播放/入队/丢弃/阻塞的映射。
- [ ] 通过 `BepInEx\LogOutput.log` 检查 `TouchEmitPatch` 的 Harmony 绑定是否真的成功（Prefix 参数列表不含 `Vector2`，需要确认 Harmony 实际采用的参数绑定策略；此次静态分析不能证明 Harmony patch 已正确安装）。
