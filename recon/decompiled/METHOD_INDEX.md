# METHOD_INDEX — DesktopHeart 全量脚本层方法索引

生成时间：2026-12-18 10:32:01　｜　数据源：[evidence JSON](<H:\F261216R3-rework\evidence\F261216R3-il2cpp-evidence.json>)（UTF-16，REA `inspect_il2cpp_metadata`，metadata v31.1）

> 口径：`方法` = 元数据 method 行数（含 .ctor/.cctor、编译器生成、getter/setter 与嵌套类型）；`有代码` = 二进制 methodPointers 槽位非零（state=code）且给出 RVA；RVA 为相对 GameAssembly.dll 的虚拟地址。`DesktopCompanionMvp` 统计含该命名空间下嵌套类型。

## 1. 总量

| 项 | 数值 |
|---|---|
| 类型 (type defs) | 16,612 |
| 方法 (method defs) | 144,127 |
| 字段 | 93,267 |
| 属性 | 28,647 |
| 事件 | 399 |
| 参数 | 160,495 |
| 方法地址：code / no-body | 130,932 / 13,195 |
| 去重 code RVA | 103,515 |
| DesktopCompanionMvp 类型（顶层命名空间类 1132 + 嵌套类型 553） | 1,685 |
| DesktopCompanionMvp 方法（有代码） | 22,548（22,450） |
| DesktopCompanionMvp 字段 / 属性 | 24,161 / 5,081 |

### 程序集（按类型数前 15）

| 程序集 | 类型 | 方法 | 有代码方法 |
|---|---:|---:|---:|
| Assembly-CSharp.dll | 2,370 | 26,564 | 26,092 |
| mscorlib.dll | 1,774 | 12,858 | 10,905 |
| UnityEngine.UIElementsModule.dll | 1,571 | 10,909 | 9,089 |
| UnityEngine.CoreModule.dll | 1,014 | 6,104 | 5,617 |
| System.dll | 841 | 5,304 | 4,883 |
| Unity.InferenceEngine.dll | 829 | 8,431 | 7,874 |
| Unity.RenderPipelines.Core.Runtime.dll | 722 | 4,953 | 4,117 |
| System.Xml.dll | 669 | 6,662 | 6,393 |
| System.Core.dll | 658 | 3,368 | 2,721 |
| Unity.InputSystem.dll | 653 | 5,859 | 5,361 |
| Unity.RenderPipelines.Universal.Runtime.dll | 561 | 3,193 | 3,145 |
| Unity.VisualScripting.Core.dll | 558 | 4,940 | 3,746 |
| Newtonsoft.Json.dll | 496 | 4,181 | 3,755 |
| Unity.AppUI.dll | 447 | 3,745 | 3,335 |
| Evo.UI.dll | 393 | 2,791 | 2,777 |

`Assembly-CSharp.dll` 是游戏自有脚本程序集（2370 类型），其余为 Unity/第三方运行库（mscorlib、System.*、UnityEngine.*、Newtonsoft.Json、MagicaCloth2、Unity.InferenceEngine 等）。

## 2. 关键系统索引（DesktopCompanionMvp）

| 系统 | 命中类 | 方法合计 (有代码) | 字段 | 属性 |
|---|---:|---:|---:|---:|
| Bootstrap / 核心状态机 | 10 | 189 (186) | 126 | 27 |
| Touch / 触摸交互 | 13 | 389 (389) | 371 | 159 |
| Reaction / 反应 | 12 | 716 (716) | 502 | 191 |
| Expression / 表情 | 10 | 118 (118) | 104 | 42 |
| LipSync / 口型 | 14 | 817 (815) | 733 | 213 |
| Gaze / 视线 | 4 | 147 (147) | 153 | 91 |
| Mode / 模式切换 | 14 | 669 (669) | 659 | 94 |
| FeatureUI / 主界面 | 15 | 2,094 (2,094) | 1,536 | 331 |
| Reward / 奖励演出 | 15 | 596 (596) | 420 | 180 |
| Conversation / 对话与 AI | 15 | 604 (602) | 610 | 109 |
| Affection / 好感度 | 8 | 284 (284) | 362 | 50 |
| Avatar / 角色与换装 | 22 | 1,318 (1,318) | 1,418 | 288 |
| Webcam / 摄像头与视频 | 13 | 418 (418) | 328 | 80 |
| Admin / 调试与管理 | 12 | 208 (208) | 216 | 37 |
| ContentPack / 内容包与授权 | 15 | 112 (105) | 54 | 30 |
| Save / 存档与设置 | 11 | 297 (297) | 615 | 52 |
| Input / 输入与快捷键 | 11 | 285 (285) | 187 | 28 |
| Show / 演出与舞蹈 | 20 | 1,027 (1,026) | 851 | 302 |
| DesktopIntegration / 桌面集成 | 11 | 352 (352) | 276 | 31 |

## 3. 分系统类清单（方法数 / 有代码数 / 字段 / 代表 RVA）

### Bootstrap / 核心状态机

- `DesktopCharacterStateController` — 方法 31 (有代码 31)，字段 16，属性 4；代表：`get_CurrentMode()` @ 0x58b4c0; `get_CurrentAction()` @ 0x634910; `get_Settings()` @ 0x36d220; `get_IsAutomatic()` @ 0x634920
- `CharacterEventDirector` — 方法 26 (有代码 26)，字段 17，属性 7；代表：`get_LastManualOutfitChangeTime()` @ 0x3ee1c0; `set_LastManualOutfitChangeTime(value)` @ 0x3ee380; `get_LastSource()` @ 0x413b20; `set_LastSource(value)` @ 0x88b1e0
- `StartupCharacterReveal` — 方法 23 (有代码 23)，字段 19，属性 5；代表：`get_IsHiding()` @ 0xb72130; `set_IsHiding(value)` @ 0xb72290; `get_HiddenFrame()` @ 0xb71fb0; `set_HiddenFrame(value)` @ 0xb721d0
- `WindowsPresentationBootstrap` — 方法 22 (有代码 22)，字段 12，属性 1；代表：`get_EffectiveSingleInstanceMutexName()` @ 0x9769b0; `EnsureLegacyBitBltPresentation()` @ 0x974de0; `GetPreferenceForDiagnostics()` @ 0x975620; `IsRequiredPreference(value)` @ 0x9757c0
- `DesktopCompanionRuntimeUtility` — 方法 22 (有代码 20)，字段 6，属性 3；代表：`get_HierarchyRebuildCount()` @ 0xb565c0; `ResetHierarchyRebuildCount()` @ 0xb55e20; `ResetStatics()` @ 0xb55e80; `get_HierarchyCacheUsable()` @ 0x3e9af0
- `DesktopCompanionBootstrap` — 方法 20 (有代码 20)，字段 16，属性 0；代表：`Configure(cameraToConfigure, windowController)` @ 0x35be80; `SetDebugDialog(dialog)` @ 0x485180; `SetVibratorInteraction(controller)` @ 0x6d2930; `SetHandCaressInteraction(controller)` @ 0x3ee3a0
- `DesktopCompanionStartupWarmup` — 方法 17 (有代码 17)，字段 17，属性 4；代表：`get_WillDrive()` @ 0xb57e50; `set_WillDrive(value)` @ 0xb57f80; `get_IsComplete()` @ 0xb57d90; `set_IsComplete(value)` @ 0xb57e90
- `GameSceneDirector` — 方法 16 (有代码 16)，字段 19，属性 1；代表：`add_EventPushed(value)` @ 0x432490; `remove_EventPushed(value)` @ 0x432540; `get_AtmosphereSceneId()` @ 0x333940; `SecondsSinceAtmosphereChange(now)` @ 0x431ba0
- `DesktopCompanionInstanceSuffix` — 方法 7 (有代码 7)，字段 3，属性 2；代表：`get_Value()` @ 0x90b180; `get_HasValue()` @ 0x90b130; `Decorate(baseName, separator)` @ 0x90ae80; `DecorateFileName(fileName)` @ 0x90acf0
- `SafeTeardown` — 方法 5 (有代码 4)，字段 1，属性 0；代表：`Nest(inner, owner, label)` @ 0xb6a840; `Step(step, owner, label)` @ 0xb6aa20; `Raise(handlers, owner, label)` @ 0xb6a8f0; `LogFailure(owner, label, exception)` @ 0xb6a690

### Touch / 触摸交互

- `CharacterInteractionController` — 方法 115 (有代码 115)，字段 91，属性 16；代表：`SetBlockedClickAllowance(probe)` @ 0x5870c0; `TickBlockedClick()` @ 0x587b70; `CancelBlockedClick()` @ 0x5835c0; `get_CharacterRoot()` @ 0x371ca0
- `CharacterClickTouchProfile` — 方法 94 (有代码 94)，字段 93，属性 79；代表：`get_BranchWaitSeconds()` @ 0x571e20; `get_ChaseClicksToUndress()` @ 0x571e60; `get_InviteAnswerSeconds()` @ 0x572170; `get_ShyInviteChance()` @ 0x572350
- `CharacterClickReactionEntry` — 方法 50 (有代码 50)，字段 42，属性 40；代表：`get_ReactionId()` @ 0x36d0d0; `get_DisplayName()` @ 0x371c00; `get_BodyPart()` @ 0x39e890; `get_Weight()` @ 0x437340
- `CharacterTouchController` — 方法 26 (有代码 26)，字段 35，属性 1；代表：`add_TouchRecognized(value)` @ 0x609320; `remove_TouchRecognized(value)` @ 0x6093e0; `get_IsTrackingTouch()` @ 0x374830; `SetClickOnlyAllowance(probe)` @ 0x6084c0
- `CharacterClickEffectController` — 方法 19 (有代码 19)，字段 16，属性 0；代表：`Configure(cameraToUse)` @ 0x34f5b0; `Awake()` @ 0x547560; `Update()` @ 0x54a280; `TickPool(effectPool, now)` @ 0x54a060
- `CharacterClickReactionDatabase` — 方法 16 (有代码 16)，字段 6，属性 5；代表：`get_SourceMode()` @ 0x371cd0; `get_TsvFile()` @ 0x34f560; `get_AssetDatabase()` @ 0x34f550; `get_InspectorReactions()` @ 0x36d210
- `CharacterBodyPartHighlightController` — 方法 13 (有代码 13)，字段 24，属性 1；代表：`Awake()` @ 0x544900; `Update()` @ 0x5458a0; `OnDestroy()` @ 0x545440; `get_TintedPlayCount()` @ 0x545f30
- `TouchAfterglowController` — 方法 13 (有代码 13)，字段 14，属性 2；代表：`get_CurrentBreathingSpeed()` @ 0x439c70; `get_Afterglow()` @ 0x74d890; `OnEnable()` @ 0x74d330; `OnDisable()` @ 0x74d300
- `CharacterTickleController` — 方法 11 (有代码 11)，字段 31，属性 0；代表：`OnEnable()` @ 0x606360; `ResolveReferences()` @ 0x606360; `Update()` @ 0x606c90; `ProcessAxis(axis, value, delta, now)` @ 0x606580
- `CharacterTouchEvent` — 方法 10 (有代码 10)，字段 8，属性 9；代表：`get_BodyPart()` @ 0x36d690; `get_BodyPartType()` @ 0x609520; `get_Gesture()` @ 0x36d680; `get_ScreenPosition()` @ 0x6095a0
- `CharacterTouchReactionMix` — 方法 10 (有代码 10)，字段 7，属性 2；代表：`get_LastTone()` @ 0x371cc0; `set_LastTone(value)` @ 0x57dcd0; `get_LastCandidateCount()` @ 0x34f540; `set_LastCandidateCount(value)` @ 0x34f580
- `MassageInteractionBlocker` — 方法 8 (有代码 8)，字段 2，属性 2；代表：`get_HitCollider()` @ 0x34f550; `set_HitCollider(value)` @ 0x34f590; `get_DebugVisible()` @ 0x538b50; `Awake()` @ 0x7e04e0
- `TouchPartMix` — 方法 4 (有代码 4)，字段 2，属性 2；代表：`get_BodyPart()` @ 0x3159e0; `get_Weights()` @ 0x333940

### Reaction / 反应

- `CharacterReactionController` — 方法 480 (有代码 480)，字段 356，属性 121；代表：`get_IsAmaeModeEdition()` @ 0x342c10; `get_AmaePhase()` @ 0x371cc0; `get_IsAmaeModeActive()` @ 0x598540; `get_CurrentAmaeKind()` @ 0x36d220
- `CharacterReactionAudioController` — 方法 78 (有代码 78)，字段 35，属性 17；代表：`get_VoiceSource()` @ 0x34f550; `get_VoiceStartedThisFrame()` @ 0x5bf700; `get_IsVoiceBusy()` @ 0x5bf460; `get_IsVoiceSuppressed()` @ 0x5bf5d0
- `ReactionExpressionController` — 方法 43 (有代码 43)，字段 20，属性 5；代表：`get_Database()` @ 0x34f560; `get_CurrentExpressionId()` @ 0xb62a70; `get_CurrentPriorityOwner()` @ 0xb62b00; `get_LastReactionSource()` @ 0x3b85b0
- `ReactionMonologueController` — 方法 31 (有代码 31)，字段 39，属性 11；代表：`get_LastLine()` @ 0x3b7ff0; `set_LastLine(value)` @ 0x706260; `get_LastId()` @ 0x6023a0; `set_LastId(value)` @ 0x706240
- `ActivityReactionTable` — 方法 24 (有代码 24)，字段 14，属性 1；代表：`ResetStatics()` @ 0x6c5450; `get_EventCount()` @ 0x6c5f50; `IsPart(eventId)` @ 0x6c44a0; `TierFromRatio(ratio, appKnown)` @ 0x6c5770
- `ReactionExpressionAssignment` — 方法 18 (有代码 18)，字段 13，属性 14；代表：`get_Enabled()` @ 0x487fd0; `get_Reaction()` @ 0x326be0; `get_Stage()` @ 0x371cd0; `get_TargetId()` @ 0x677b40
- `CharacterReactionDefinition` — 方法 15 (有代码 15)，字段 12，属性 12；代表：`get_Id()` @ 0x36d0d0; `get_BodyPart()` @ 0x371cd0; `get_Gesture()` @ 0x42e810; `get_AnimatorState()` @ 0x34f560
- `CharacterReactionAssetDatabase` — 方法 7 (有代码 7)，字段 4，属性 0；代表：`ResolveSoundEffect(id)` @ 0x5bbae0; `ResolveVoice(id)` @ 0x5bbaf0; `ResolveAnimation(id)` @ 0x5bb710; `ResolveExpression(id, fallback)` @ 0x5bb9b0
- `ReactionExpressionDatabase` — 方法 6 (有代码 6)，字段 1，属性 2；代表：`get_All()` @ 0x333940; `get_MutableAssignments()` @ 0x333940; `Find(reaction, stage, targetId)` @ 0xb6a4a0; `AddOrReplace(assignment)` @ 0xb6a1f0
- `CharacterReactionDatabase` — 方法 5 (有代码 5)，字段 2，属性 2；代表：`get_All()` @ 0x333940; `get_BoundaryReaction()` @ 0x34f560; `FindMatches(bodyPart, gesture)` @ 0x5bfaf0; `EnsureDefaults()` @ 0x5bf720
- `ReactionAnimationIdEntry` — 方法 5 (有代码 5)，字段 4，属性 4；代表：`get_Id()` @ 0x36d0d0; `get_Clip()` @ 0x333940; `get_AnimatorState()` @ 0x34f560; `get_AnimatorTrigger()` @ 0x34f550
- `ReactionExpressionIdEntry` — 方法 4 (有代码 4)，字段 2，属性 2；代表：`get_Id()` @ 0x36d0d0; `get_Expression()` @ 0x371cd0; `Create(expressionId, value)` @ 0x5d0ed0

### Expression / 表情

- `CharacterExpressionController` — 方法 58 (有代码 58)，字段 41，属性 13；代表：`get_CurrentExpression()` @ 0x576b10; `get_CurrentExpressionId()` @ 0x576af0; `get_BaseExpressionId()` @ 0x3b0f70; `get_TemporaryExpressionId()` @ 0x3b0f50
- `CharacterExpressionDefinition` — 方法 30 (有代码 30)，字段 22，属性 22；代表：`get_Type()` @ 0x3159e0; `get_ExpressionId()` @ 0x578560; `get_DisplayName()` @ 0x578520; `get_Category()` @ 0x36d200
- `CharacterExpressionDatabase` — 方法 10 (有代码 10)，字段 1，属性 1；代表：`get_All()` @ 0x333940; `Get(type)` @ 0x5778b0; `Get(expressionId)` @ 0x577800; `FindById(expressionId)` @ 0x577650
- `IntimateExpressionPreset` — 方法 5 (有代码 5)，字段 3，属性 3；代表：`get_Level()` @ 0x3159e0; `get_SourceClip()` @ 0x333940; `get_BlendShapes()` @ 0x34f560; `Create(expressionLevel, clip, values)` @ 0x747790
- `CharacterExpressionLegacyIds` — 方法 4 (有代码 4)，字段 1，属性 1；代表：`get_All()` @ 0x57a7b0; `TryResolve(legacyId, currentId)` @ 0x578750; `Resolve(expressionId)` @ 0x578640
- `IntimateExpressionProfile` — 方法 4 (有代码 4)，字段 1，属性 1；代表：`get_Presets()` @ 0x333940; `Get(level)` @ 0x747920; `ReplacePresets(values)` @ 0x7479d0
- `ReactionToneTable` — 方法 4 (有代码 4)，字段 7，属性 0；代表：`BuildFilter(tone)` @ 0x706280; `GetLabel(tone)` @ 0x706650; `Roll(weights)` @ 0x7067d0
- `FaceRednessPolicy` — 方法 3 (有代码 3)，字段 1，属性 1；代表：`get_DisabledBlendShapes()` @ 0x58c030; `IsDisabledBlendShape(blendShapeName)` @ 0x58be30
- `CharacterExpressionCategory` — 方法 0 (有代码 0)，字段 11，属性 0；代表：(仅无体/构造/编译器生成)
- `CharacterExpressionType` — 方法 0 (有代码 0)，字段 16，属性 0；代表：(仅无体/构造/编译器生成)

### LipSync / 口型

- `AudioLipSyncController` — 方法 618 (有代码 618)，字段 548，属性 163；代表：`get_EffectiveOpenThreshold()` @ 0x3e87c0; `get_EffectiveCloseThreshold()` @ 0x3e8720; `get_MusicVocalOpenThresholdInUse()` @ 0x3e87c0; `get_MusicVocalCloseThresholdInUse()` @ 0x3e8720
- `AudioLipSyncWasapiCapture` — 方法 49 (有代码 47)，字段 43，属性 7；代表：`get_IsRunning()` @ 0x40c0a0; `get_ErrorMessage()` @ 0x40c040; `get_Status()` @ 0x40c0b0; `get_AnalysisMillisecondsAverage()` @ 0x40bff0
- `AudioLipSyncFileSource` — 方法 39 (有代码 39)，字段 22，属性 14；代表：`get_IsBusy()` @ 0x3edc70; `get_IsReady()` @ 0x3edd00; `get_IsPlaying()` @ 0x3edc80; `get_FilePath()` @ 0x371ca0
- `AudioLipSyncCueRecorder` — 方法 28 (有代码 28)，字段 15，属性 7；代表：`get_FiringElapsedSeconds()` @ 0x3ec470; `set_FiringElapsedSeconds(value)` @ 0x3ec480; `get_Version()` @ 0x3a3dd0; `set_Version(value)` @ 0x3ec490
- `AudioLipSyncPcmAnalyzer` — 方法 20 (有代码 20)，字段 23，属性 3；代表：`get_AnalysisMillisecondsAverage()` @ 0x404e70; `get_AnalysisMillisecondsPeak()` @ 0x404e80; `get_AnalyzedPacketCount()` @ 0x365100; `Configure(waveFormat)` @ 0x403230
- `CharacterLipSyncController` — 方法 16 (有代码 16)，字段 17，属性 4；代表：`get_ExternalVoiceSourceCount()` @ 0x40e1b0; `get_DebugTalking()` @ 0x40e1a0; `get_IsTalking()` @ 0x40e1f0; `get_CurrentMouthWeight()` @ 0x38c250
- `AvatarMicLipSync` — 方法 14 (有代码 14)，字段 25，属性 6；代表：`get_Level()` @ 0x439ca0; `set_Level(value)` @ 0x442b20; `get_Volume()` @ 0x439c70; `set_Volume(value)` @ 0x442b30
- `AudioLipSyncVocalModel` — 方法 11 (有代码 11)，字段 23，属性 1；代表：`get_Confidence()` @ 0x405a40; `GetRaw(index)` @ 0x405410; `GetNormalized(index)` @ 0x4053e0; `GetContribution(index)` @ 0x405350
- `AudioLipSyncEmotionProfile` — 方法 7 (有代码 7)，字段 4，属性 4；代表：`get_Emotion()` @ 0x3159e0; `get_ExpressionIds()` @ 0x333940; `get_SpeakClips()` @ 0x34f560; `get_IdlePoseClips()` @ 0x34f550
- `AudioLipSyncBlendShapeBinding` — 方法 6 (有代码 6)，字段 4，属性 4；代表：`get_Vowel()` @ 0x3159e0; `get_RendererPath()` @ 0x333940; `get_BlendShapeName()` @ 0x34f560; `get_BlendShapeIndex()` @ 0x36d200
- `AudioLipSyncPanels` — 方法 5 (有代码 5)，字段 0，属性 0；代表：`TryGetMode(panel, mode)` @ 0x401e60; `IsLipSyncPanel(panel)` @ 0x401cd0; `PanelOf(mode)` @ 0x401e00; `IsModeAvailable(mode)` @ 0x401cf0
- `AudioLipSyncMath` — 方法 3 (有代码 3)，字段 1，属性 0；代表：`Clamp01(value)` @ 0x401c50; `Clamp(value, minimum, maximum)` @ 0x401c70; `NextPowerOfTwo(value)` @ 0x401c90
- `AudioLipSyncCueSaveData` — 方法 1 (有代码 1)，字段 3，属性 0；代表：(仅无体/构造/编译器生成)
- `AudioLipSyncRuntimeState` — 方法 0 (有代码 0)，字段 5，属性 0；代表：(仅无体/构造/编译器生成)

### Gaze / 视线

- `CharacterClickTouchProfile` — 方法 94 (有代码 94)，字段 93，属性 79；代表：`get_BranchWaitSeconds()` @ 0x571e20; `get_ChaseClicksToUndress()` @ 0x571e60; `get_InviteAnswerSeconds()` @ 0x572170; `get_ShyInviteChance()` @ 0x572350
- `MouseLookAtController` — 方法 37 (有代码 37)，字段 40，属性 10；代表：`get_Target()` @ 0x36d220; `get_HasExternalLookTarget()` @ 0x638690; `get_IsSuspended()` @ 0x6386e0; `get_EyeWeight()` @ 0x40cd90
- `CharacterGazeController` — 方法 16 (有代码 16)，字段 16，属性 2；代表：`get_Mode()` @ 0x371cc0; `get_GazeEnabled()` @ 0x39e670; `Configure(characterAnimator, cameraToUse)` @ 0x57ce70; `Awake()` @ 0x57cd90
- `GazeMode` — 方法 0 (有代码 0)，字段 4，属性 0；代表：(仅无体/构造/编译器生成)

### Mode / 模式切换

- `ModeToolPalette` — 方法 179 (有代码 179)，字段 199，属性 22；代表：`IsAvatarModeActive(mode)` @ 0xafaad0; `IsAvatarModeUnlocked()` @ 0xafab70; `AddAvatarItems()` @ 0xaf0b20; `EnsureAvatarActions()` @ 0xaf80c0
- `WindowModeController` — 方法 154 (有代码 154)，字段 128，属性 7；代表：`ResetStatics()` @ 0x967be0; `get_FitWindowToVirtualDesktop()` @ 0x9708a0; `get_FitWindowIsOverridden()` @ 0x970800; `get_InitialWindowSettled()` @ 0x970990
- `AvatarModeController` — 方法 133 (有代码 133)，字段 154，属性 30；代表：`ResetStatics()` @ 0x44c3a0; `get_IsActive()` @ 0x452b80; `Toggle()` @ 0x450570; `HandleEscape()` @ 0x4480b0
- `BongoModeController` — 方法 56 (有代码 56)，字段 66，属性 6；代表：`get_MeterProgress()` @ 0x540ea0; `get_MeterLabel()` @ 0x540bf0; `SyncMeter()` @ 0x540110; `OnStrokeAffection(strokes)` @ 0x53e070
- `ViewingModeController` — 方法 40 (有代码 40)，字段 25，属性 7；代表：`get_Database()` @ 0x34f560; `get_IsActive()` @ 0x8fd6b0; `get_CurrentPoseId()` @ 0x374840; `get_CameraLookEnabled()` @ 0x4657b0
- `DesktopCompanionModeController` — 方法 27 (有代码 27)，字段 14，属性 4；代表：`get_CurrentMode()` @ 0x40cdb0; `get_IsNormal()` @ 0xb52120; `get_CurrentModeHeldSeconds()` @ 0xb520f0; `get_WaitingReclaimCount()` @ 0xb52130
- `DesktopCompanionMuteMode` — 方法 22 (有代码 22)，字段 6，属性 6；代表：`get_IsMuted()` @ 0xb52f00; `set_IsMuted(value)` @ 0xb533e0; `add_Changed(value)` @ 0xb52b20; `remove_Changed(value)` @ 0xb53110
- `CharacterPlacementModeController` — 方法 19 (有代码 19)，字段 22，属性 3；代表：`add_ModeChanged(value)` @ 0x5b4a00; `remove_ModeChanged(value)` @ 0x5b4ca0; `add_PreferenceChanged(value)` @ 0x5b4ab0; `remove_PreferenceChanged(value)` @ 0x5b4d50
- `DesktopCompanionContentMode` — 方法 16 (有代码 16)，字段 2，属性 7；代表：`get_MaxMode()` @ 0x5ffaa0; `get_MinMode()` @ 0xb50470; `get_IsFixedEdition()` @ 0xb50420; `IsSelectable(mode)` @ 0xb4fdd0
- `AmaeModeStage` — 方法 13 (有代码 13)，字段 19，属性 1；代表：`get_AppliedFactor()` @ 0x538380; `ResetStatics()` @ 0x537200; `Beat(lineKey, line, expressionId, onEnter)` @ 0x536c10; `PlayVoice(japanese)` @ 0x537190
- `AmaeModeCatalog` — 方法 6 (有代码 6)，字段 6，属性 1；代表：`get_Kinds()` @ 0x5356d0; `Register(kind)` @ 0x5351d0; `Find(id)` @ 0x534870; `IsSeen(seenIds, id)` @ 0x5349e0
- `FeatureStageTakeover` — 方法 2 (有代码 2)，字段 0，属性 0；代表：`YieldStage(modes)` @ 0xb581f0; `StopOwner(holder)` @ 0xb57fc0
- `ViewingPresetSaveData` — 方法 2 (有代码 2)，字段 13，属性 0；代表：`Normalize()` @ 0x9ae030
- `DesktopCharacterMode` — 方法 0 (有代码 0)，字段 5，属性 0；代表：(仅无体/构造/编译器生成)

### FeatureUI / 主界面

- `DesktopCompanionFeatureUIController` — 方法 961 (有代码 961)，字段 508，属性 107；代表：`CollectBongoRows(rows)` @ 0x49fdb0; `CollectBongoKindRows(rows, category, markedKind)` @ 0x49fa50; `BongoLockHint(index, definition)` @ 0x492e80; `BongoCategoryLabel(category)` @ 0x492d80
- `DesktopCompanionUIController` — 方法 215 (有代码 215)，字段 125，属性 56；代表：`get_ExpressionLabels()` @ 0xa4a130; `get_AdultScenePlaying()` @ 0xa49c50; `get_PresetNameOrDefault()` @ 0xa4a770; `get_DialogScale()` @ 0xa4a0e0
- `ModeToolPalette` — 方法 179 (有代码 179)，字段 199，属性 22；代表：`IsAvatarModeActive(mode)` @ 0xafaad0; `IsAvatarModeUnlocked()` @ 0xafab70; `AddAvatarItems()` @ 0xaf0b20; `EnsureAvatarActions()` @ 0xaf80c0
- `AffectionHoverUIController` — 方法 171 (有代码 171)，字段 279，属性 26；代表：`get_ResolvedFontSize()` @ 0xa17fd0; `get_GaugeTrackColor()` @ 0xa17d20; `get_GaugeFillColor()` @ 0xa17c70; `get_MaxLevelLabel()` @ 0xa17e80
- `EvoSettingsPanel` — 方法 118 (有代码 118)，字段 98，属性 18；代表：`get_RefreshesTextOnLanguageChange()` @ 0x3e9af0; `get_TabLabels()` @ 0xab4020; `get_SpinNote()` @ 0xab3f40; `get_SweepNote()` @ 0xab3fb0
- `DesktopCompanionUITheme` — 方法 95 (有代码 95)，字段 88，属性 26；代表：`get_SharedCloseContent()` @ 0xa57970; `get_ButtonStyle()` @ 0xa572d0; `get_SelectedButtonStyle()` @ 0xa57900; `get_CloseButtonStyle()` @ 0xa574a0
- `EvoMainMenuPanel` — 方法 79 (有代码 79)，字段 63，属性 12；代表：`get_LockedQuickLabel()` @ 0xa92ba0; `get_QuickLabelText()` @ 0xa92d90; `get_QuickLabelOpenText()` @ 0xa92cd0; `get_QuickLabelClosedText()` @ 0xa92c10
- `FeatureHelpPanel` — 方法 70 (有代码 70)，字段 57，属性 15；代表：`get_IsVisible()` @ 0x6c2550; `get_EscapeLocked()` @ 0x3f9ed0; `set_EscapeLocked(value)` @ 0x7b4c50; `get_EscapeCloses()` @ 0xae2150
- `EvoUiRoot` — 方法 69 (有代码 69)，字段 44，属性 12；代表：`get_IsStageActive()` @ 0xad3bf0; `get_Stage()` @ 0xad4040; `Bootstrap()` @ 0xacb270; `InstallSceneHook()` @ 0xacc6c0
- `EvoPanelBase` — 方法 56 (有代码 56)，字段 22，属性 18；代表：`get_PanelLayout()` @ 0x365100; `get_Panel()` @ 0x366010; `get_LegacyPanel()` @ 0x366010; `get_IsLegacyPanel()` @ 0xaa1f70
- `DesktopCompanionUIAudioController` — 方法 20 (有代码 20)，字段 8，属性 3；代表：`add_SoundEffectVolumeChanged(value)` @ 0xa3a090; `remove_SoundEffectVolumeChanged(value)` @ 0xa3a170; `ResetStatics()` @ 0xa39c00; `get_Source()` @ 0x34f560
- `DesktopCompanionUiSkin` — 方法 19 (有代码 19)，字段 7，属性 8；代表：`get_Current()` @ 0xa58db0; `get_IsEvo()` @ 0xa59250; `get_IsEvoDrawable()` @ 0xa58eb0; `WarnMissingStageOnce()` @ 0xa58300
- `DesktopCompanionDialogPlacement` — 方法 18 (有代码 18)，字段 4，属性 0；代表：`NextToCharacter(theme, size, anchor, camera)` @ 0xa34a70; `TryBesideCharacter(theme, size, character, placed)` @ 0xa35700; `TryFitOnOwnMonitor(theme, candidate, placed)` @ 0xa35ac0; `PlaceBesideBody(body, area, size)` @ 0xa35060
- `DesktopCompanionLoadingScreen` — 方法 18 (有代码 18)，字段 29，属性 3；代表：`SetMessage(text)` @ 0xa38d60; `get_IsShowing()` @ 0xa39270; `get_DrawCardOnly()` @ 0xa39110; `get_DrawMode()` @ 0xa39130
- `DesktopCompanionUiAction` — 方法 6 (有代码 6)，字段 5，属性 5；代表：`get_FullSizeLabel()` @ 0x82b080; `get_Id()` @ 0x538a70; `get_Label()` @ 0x36d0d0; `get_Enabled()` @ 0x371d70

### Reward / 奖励演出

- `RewardSceneController` — 方法 149 (有代码 149)，字段 114，属性 37；代表：`get_Database()` @ 0x34f560; `get_CurrentScene()` @ 0x331480; `get_SwitchedFromSceneId()` @ 0x42d600; `get_CurrentPhase()` @ 0x46ee50
- `TreasureChestOpeningController` — 方法 116 (有代码 116)，字段 83，属性 27；代表：`PlayTopRarityCelebration()` @ 0xa258a0; `CelebrationRoutine(visual, effects, resultDelay)` @ 0xa21470; `CancelCelebration(hideStage)` @ 0xa21410; `CloseCelebrationStage()` @ 0xa21520
- `DesktopCompanionTreasureController` — 方法 96 (有代码 96)，字段 30，属性 21；代表：`get_Catalog()` @ 0x34f560; `get_Schedule()` @ 0x34f550; `get_UnopenedCount()` @ 0x9d5a80; `get_MaximumUnopenedChests()` @ 0x9d54c0
- `RewardSceneDefinition` — 方法 46 (有代码 46)，字段 34，属性 41；代表：`get_Id()` @ 0x36d0d0; `get_DisplayName()` @ 0x333940; `get_LocalizedDisplayName()` @ 0x823000; `get_LocalizationKey()` @ 0x822f70
- `RewardSensitivityMeterController` — 方法 38 (有代码 38)，字段 54，属性 11；代表：`InviteHeartsRowWidth(hearts)` @ 0x826170; `get_InvitePipCount()` @ 0x828cd0; `get_InviteFilledPipCount()` @ 0x828cc0; `get_LabelText()` @ 0x572050
- `RewardLoopController` — 方法 33 (有代码 33)，字段 9，属性 6；代表：`get_LastAnimationRequestId()` @ 0x31ce80; `set_LastAnimationRequestId(value)` @ 0x8182a0; `get_Selected()` @ 0x818210; `get_Unlocked()` @ 0x36d220
- `RewardVoiceController` — 方法 22 (有代码 22)，字段 9，属性 2；代表：`get_CurrentSensitivityVoice()` @ 0x82ae40; `Awake()` @ 0x8295b0; `Start()` @ 0x82a130; `Configure(modes, audio, touch, rewardScenes)` @ 0x8295c0
- `RewardSensitivityConfig` — 方法 20 (有代码 20)，字段 17，属性 14；代表：`get_MaximumPoints()` @ 0x824350; `get_ClimaxAffectionPoints()` @ 0x824330; `get_StandaloneClimaxAffectionPoints()` @ 0x8243b0; `get_PlacedPointsPerSecond()` @ 0x824360
- `LevelUpRewardController` — 方法 18 (有代码 18)，字段 22，属性 1；代表：`get_PresentedCount()` @ 0xa1b090; `set_PresentedCount(value)` @ 0xa1b1a0; `add_LevelUpPresented(value)` @ 0xa1afd0; `remove_LevelUpPresented(value)` @ 0xa1b0e0
- `DesktopCompanionRewardCatalogEntry` — 方法 15 (有代码 15)，字段 12，属性 12；代表：`get_ItemId()` @ 0x36d0d0; `get_DisplayName()` @ 0x371c00; `get_LocalizedDisplayName()` @ 0xa18fd0; `BuildNameKey(id, itemCategory)` @ 0xa18d30
- `RewardResultPanel` — 方法 14 (有代码 14)，字段 24，属性 1；代表：`get_IsVisible()` @ 0x5785d0; `Show(entry, rarity, collectedBefore)` @ 0xa1c560; `Hide()` @ 0xa1c090; `OnDestroy()` @ 0xa1c0b0
- `RewardScenePlaybackState` — 方法 10 (有代码 10)，字段 3，属性 3；代表：`get_SceneId()` @ 0x823830; `set_SceneId(value)` @ 0x8238d0; `get_StartedBy()` @ 0x823880; `set_StartedBy(value)` @ 0x823940
- `DesktopCompanionRewardCatalog` — 方法 7 (有代码 7)，字段 4，属性 2；代表：`get_Entries()` @ 0xb54930; `get_MutableEntries()` @ 0x333940; `InvalidateIndex()` @ 0x8225c0; `ResolveIdIndex()` @ 0xb54630
- `RewardSceneDatabase` — 方法 7 (有代码 7)，字段 4，属性 2；代表：`get_All()` @ 0x8228f0; `get_AllIncludingLocked()` @ 0x333940; `InvalidateIndex()` @ 0x8225c0; `ResolveIdIndex()` @ 0x8225f0
- `RewardSensitivitySourceRegistry` — 方法 5 (有代码 5)，字段 1，属性 0；代表：`ResetStatics()` @ 0x829290; `Register(source)` @ 0x8291b0; `Unregister(source)` @ 0x829350; `CopyTo(destination)` @ 0x828fd0

### Conversation / 对话与 AI

- `AutoConversationScheduler` — 方法 331 (有代码 329)，字段 410，属性 57；代表：`Part(name, displayName, style, clips)` @ 0x6ae190; `CreateActivityDefaults()` @ 0x6983e0; `get_TypingStartedNoticeLine()` @ 0x6c26d0; `get_LastActivityNoticeLine()` @ 0x6c24a0
- `ConversationController` — 方法 61 (有代码 61)，字段 45，属性 12；代表：`get_LastStartSource()` @ 0x6c9850; `set_LastStartSource(value)` @ 0x6d45b0; `get_LastClosedConversationId()` @ 0x3b0e10; `get_Database()` @ 0x34f560
- `IntimateVoiceManager` — 方法 49 (有代码 49)，字段 34，属性 9；代表：`get_Config()` @ 0x34f560; `get_CurrentMode()` @ 0x371cc0; `get_CurrentState()` @ 0x34f540; `get_CurrentClipName()` @ 0x36d220
- `ConversationReactionController` — 方法 35 (有代码 35)，字段 14，属性 5；代表：`get_Instance()` @ 0x6d6fb0; `get_Database()` @ 0x34f560; `get_LastPlayedId()` @ 0x371ca0; `set_LastPlayedId(value)` @ 0x3ee2d0
- `DialogueView` — 方法 34 (有代码 34)，字段 60，属性 3；代表：`get_DialogScale()` @ 0x6e3c40; `get_ContentScale()` @ 0x6e3bf0; `SetTheme(theme)` @ 0x6e2800; `Configure(conversation, reactions, anchor, cameraToUse)` @ 0x6dfd90
- `ConversationDefinition` — 方法 16 (有代码 16)，字段 12，属性 10；代表：`get_Id()` @ 0x36d0d0; `get_SpeakerText()` @ 0x333940; `get_Choices()` @ 0x34f560; `get_RequiredLevel()` @ 0x36d200
- `ConversationReactionSpeaker` — 方法 14 (有代码 14)，字段 6，属性 3；代表：`get_LastReactionId()` @ 0x6dedc0; `set_LastReactionId(value)` @ 0x6deeb0; `get_LastUsedReaction()` @ 0x6dee10; `set_LastUsedReaction(value)` @ 0x6def20
- `RecordedVoiceLibrary` — 方法 14 (有代码 14)，字段 11，属性 0；代表：`ResetStatics()` @ 0x43c1b0; `IsSpokenLineClip(clip)` @ 0x43bfb0; `HasWords(text)` @ 0x43bf20; `FindId(line)` @ 0x43b9e0
- `ConversationReactionDatabase` — 方法 12 (有代码 12)，字段 2，属性 2；代表：`get_All()` @ 0x333940; `get_Count()` @ 0x6d7d40; `OnValidate()` @ 0x35d620; `OnEnable()` @ 0x35d620
- `ConversationChoiceDefinition` — 方法 10 (有代码 10)，字段 7，属性 7；代表：`get_Text()` @ 0x36d0d0; `get_Reply()` @ 0x333940; `get_AffectionPoints()` @ 0x39e890; `get_ExpressionId()` @ 0x34f550
- `CompanionVoiceLine` — 方法 9 (有代码 9)，字段 3，属性 0；代表：`ResetStatics()` @ 0x40ed70; `Pick(lines, avoid)` @ 0x40ec20; `SayOneOf(lines, avoid, category, volumeMultiplier)` @ 0x40ef10; `Say(japanese, category, volumeMultiplier, audio)` @ 0x40f470
- `VoiceArbiter` — 方法 7 (有代码 7)，字段 3，属性 0；代表：`IntimateCategoryFor(subPriority)` @ 0x43fa20; `IsAdultScene(category)` @ 0x43fa40; `Decide(state, request)` @ 0x43f950; `QueueSecondsFor(request)` @ 0x43fa60
- `ConversationTsvLoader` — 方法 5 (有代码 5)，字段 1，属性 0；代表：`Configure(source)` @ 0x34f5b0; `Parse()` @ 0x6df150; `AddChoice(choices, label, reply, points)` @ 0x6defe0; `ParseBoolean(value, fallback)` @ 0x6df090
- `ConversationDatabase` — 方法 4 (有代码 4)，字段 1，属性 1；代表：`get_All()` @ 0x333940; `Get(id)` @ 0x6d4ba0; `EnsureDefaults()` @ 0x6d45d0
- `VoiceText` — 方法 3 (有代码 3)，字段 1，属性 0；代表：`Baked(japanese)` @ 0x43fca0; `Remember(shown, japanese)` @ 0x43fe20; `FindJapanese(shown)` @ 0x43fce0

### Affection / 好感度

- `AffectionHoverUIController` — 方法 171 (有代码 171)，字段 279，属性 26；代表：`get_ResolvedFontSize()` @ 0xa17fd0; `get_GaugeTrackColor()` @ 0xa17d20; `get_GaugeFillColor()` @ 0xa17c70; `get_MaxLevelLabel()` @ 0xa17e80
- `AffectionLevelController` — 方法 59 (有代码 59)，字段 39，属性 10；代表：`get_CurrentLevel()` @ 0x97a900; `get_EffectiveLevel()` @ 0x97aa40; `get_CurrentPoints()` @ 0x97a9a0; `get_NormalizedProgress()` @ 0x97acc0
- `AffectionPanelFollowSolver` — 方法 21 (有代码 21)，字段 12，属性 0；代表：`ResolveHeadDeadZone(headMinusRootScreen)` @ 0xa2d390; `StepVerticalEdgeLock(edge, heldY, centerY, panelHeight)` @ 0xa2df90; `ShouldFollowCharacter(mode)` @ 0xa2d980; `StepHeadLocalOffset(current, target, deadZonePixels, speedPixelsPerSecond)` @ 0xa2dab0
- `AffectionPanelFollowState` — 方法 9 (有代码 9)，字段 8，属性 2；代表：`get_HasAnchor()` @ 0x572460; `get_AnchorScreen()` @ 0xa2ecb0; `Reset()` @ 0xa2e500; `ResetRoot()` @ 0xa2e4c0
- `AffectionBigGainSfx` — 方法 8 (有代码 8)，字段 8，属性 3；代表：`get_PlayCount()` @ 0x977b20; `set_PlayCount(value)` @ 0x977be0; `get_BelowThresholdCount()` @ 0x977ae0; `set_BelowThresholdCount(value)` @ 0x977ba0
- `AffectionMilestone` — 方法 8 (有代码 8)，字段 7，属性 7；代表：`get_Level()` @ 0x3159e0; `get_Title()` @ 0x333940; `get_Color()` @ 0x848600; `get_Greeting()` @ 0x36d210
- `AffectionMilestones` — 方法 7 (有代码 7)，字段 4，属性 2；代表：`get_All()` @ 0x97b900; `get_Milestones()` @ 0x97ba40; `GetRankIndex(level)` @ 0x97b5a0; `GetTitle(level)` @ 0x97b7e0
- `LifeAffectionRewardSaveData` — 方法 1 (有代码 1)，字段 5，属性 0；代表：(仅无体/构造/编译器生成)

### Avatar / 角色与换装

- `CharacterWindowSitController` — 方法 250 (有代码 250)，字段 381，属性 39；代表：`TryResolveLowestContactWorldY(lowestWorldY)` @ 0x5f8450; `TryResolveTripBodyWorldY(worldY)` @ 0x5f8ce0; `TryGetTripLiftPixels(liftPixels, usingBodyMesh)` @ 0x5f74e0; `TryGetLedgeGapPixels(gapPixels, ledgeScreenY)` @ 0x5f7130
- `CharacterRotationController` — 方法 190 (有代码 190)，字段 157，属性 58；代表：`get_IsSettlingHipsPivot()` @ 0x3f9ed0; `get_HipsPivotSettleRemaining()` @ 0x5d0430; `ResolveHipsRecaptureJump(rotation, localScale, capturedHipsOffset, liveHipsOffset)` @ 0x5c91f0; `ResolveHipsPivotSettleAmount(jump, localScale)` @ 0x5c8f10
- `AvatarModeController` — 方法 133 (有代码 133)，字段 154，属性 30；代表：`ResetStatics()` @ 0x44c3a0; `get_IsActive()` @ 0x452b80; `Toggle()` @ 0x450570; `HandleEscape()` @ 0x4480b0
- `OutfitSetController` — 方法 126 (有代码 126)，字段 46，属性 13；代表：`IsYieldedOwnBraPart(entry, part)` @ 0x3a8b40; `SetOwnBraPartsYielded(value)` @ 0x3adf70; `HonorsRemoved(entry, part)` @ 0x3a7b80; `HandleContentModeChangedForUndress(mode)` @ 0x3a75f0
- `AvatarBodyRetargeter` — 方法 106 (有代码 106)，字段 138，属性 22；代表：`RecoverPartShare(index)` @ 0x426110; `get_Tuning()` @ 0x42d600; `set_Tuning(value)` @ 0x42d840; `get_IsValid()` @ 0x40c030
- `AvatarPoseEstimator` — 方法 73 (有代码 73)，字段 89，属性 21；代表：`get_ArmRejectCount()` @ 0x459c90; `set_ArmRejectCount(value)` @ 0x459de0; `get_HandRejectCount()` @ 0x459d10; `set_HandRejectCount(value)` @ 0x459e40
- `PantyController` — 方法 73 (有代码 73)，字段 32，属性 15；代表：`get_Entries()` @ 0x3b8000; `get_MutableEntries()` @ 0x36d220; `get_CharacterRoot()` @ 0x34f560; `get_CharacterVisualRoot()` @ 0x3b7f70
- `BodyShapeController` — 方法 71 (有代码 71)，字段 73，属性 22；代表：`HyperBreastRideWeight(multiplier)` @ 0x361200; `add_Applied(value)` @ 0x364880; `remove_Applied(value)` @ 0x3651f0; `get_CurrentHyperBreastMultiplier()` @ 0x365140
- `SkinColorController` — 方法 56 (有代码 56)，字段 43，属性 18；代表：`get_SkinTypeLabels()` @ 0x3fa4a0; `get_SkinFinishLabels()` @ 0x3fa240; `get_SkinType()` @ 0x371bf0; `get_SkinFinish()` @ 0x371cc0
- `AvatarSelfTouch` — 方法 44 (有代码 44)，字段 82，属性 8；代表：`get_SensitivitySourceId()` @ 0x465800; `get_SensitivityDisplayName()` @ 0x4657d0; `get_IsSensitivityActive()` @ 0x4657b0; `get_SensitivityStrength()` @ 0x465830
- `HairStyleController` — 方法 34 (有代码 34)，字段 9，属性 7；代表：`get_Styles()` @ 0x388bb0; `get_MutableStyles()` @ 0x34f550; `get_Current()` @ 0x371ca0; `get_BangsVariants()` @ 0x36d210
- `AvatarPoseGame` — 方法 33 (有代码 33)，字段 41，属性 10；代表：`get_Type()` @ 0x40cdb0; `get_Finished()` @ 0x45cb60; `get_Ending()` @ 0x347c00; `get_Status()` @ 0x371bc0
- `EyeColorController` — 方法 26 (有代码 26)，字段 14，属性 5；代表：`get_Save()` @ 0x34f560; `get_ColorEnabled()` @ 0x37a560; `get_CurrentId()` @ 0x37a570; `get_MutableMaterials()` @ 0x36d0c0
- `CostumeController` — 方法 25 (有代码 25)，字段 12，属性 4；代表：`get_Database()` @ 0x34f550; `get_CurrentCostumeId()` @ 0x365100; `get_UnlockedIds()` @ 0x36d210; `get_ActiveModifierIds()` @ 0x36d220
- `AvatarVoicePitchShifter` — 方法 18 (有代码 18)，字段 42，属性 5；代表：`get_Pitch()` @ 0x470b40; `set_Pitch(value)` @ 0x470b60; `get_Formant()` @ 0x470b10; `set_Formant(value)` @ 0x470b50
- `AvatarVoiceChanger` — 方法 17 (有代码 17)，字段 35，属性 3；代表：`get_Capturing()` @ 0x371bd0; `get_Preset()` @ 0x46ee50; `set_Preset(value)` @ 0x46ee60; `get_GateGain()` @ 0x46ee30
- `AvatarRestPose` — 方法 15 (有代码 15)，字段 7，属性 3；代表：`get_Label()` @ 0x333940; `set_Label(value)` @ 0x34f5a0; `get_ClipName()` @ 0x34f560; `set_ClipName(value)` @ 0x34f5b0
- `AvatarGpuCropper` — 方法 11 (有代码 11)，字段 10，属性 2；代表：`TryCreate()` @ 0x441700; `get_FrameWidth()` @ 0x441c70; `get_FrameHeight()` @ 0x441bd0; `Capture(source)` @ 0x440cf0
- `AvatarAffine2` — 方法 6 (有代码 6)，字段 6，属性 0；代表：`Translation(delta)` @ 0x440810; `Scale(sx, sy)` @ 0x4407f0; `Rotation(radians)` @ 0x440780; `op_Multiply(a, b)` @ 0x440850
- `CostumeDatabase` — 方法 6 (有代码 6)，字段 2，属性 2；代表：`get_All()` @ 0x371790; `get_AllIncludingLocked()` @ 0x333940; `Get(id)` @ 0x3715f0; `GetForStage(stage)` @ 0x371540
- `OutfitDatabase` — 方法 3 (有代码 3)，字段 1，属性 1；代表：`get_All()` @ 0x333940; `Get(id)` @ 0x3a3980
- `AvatarFollowTuning` — 方法 2 (有代码 2)，字段 44，属性 0；代表：`AllOff()` @ 0x440940

### Webcam / 摄像头与视频

- `ClipCaptureManager` — 方法 119 (有代码 119)，字段 79，属性 28；代表：`get_State()` @ 0x576b10; `get_IsBusy()` @ 0x62dac0; `get_IsFraming()` @ 0x62db20; `get_IsRecording()` @ 0x62db40
- `PhotoModeController` — 方法 95 (有代码 95)，字段 58，属性 22；代表：`TryBuildBodyPartRect(size, region, orbit)` @ 0x683180; `TryResolveBodyAxes(hips, neck, leftLeg, rightLeg)` @ 0x684710; `BuildButtOrbit(camera, pivot, bodyForward)` @ 0x67fe10; `TryMeasurePixelsPerMeter(camera, world, projected, pixelsPerMeter)` @ 0x683fb0
- `PhotoMemoryCapturer` — 方法 32 (有代码 32)，字段 32，属性 4；代表：`get_HasPlan()` @ 0x67d190; `get_PlannedSceneId()` @ 0x67d1b0; `get_LastSkipReason()` @ 0x67d1a0; `set_LastSkipReason(value)` @ 0x67d200
- `ClipReplayController` — 方法 25 (有代码 25)，字段 35，属性 5；代表：`get_FeatureVisible()` @ 0x342c10; `get_ReplayEnabled()` @ 0x342c10; `get_BufferSeconds()` @ 0x661100; `get_BufferedSeconds()` @ 0x661120
- `DesktopFrameGrabber` — 方法 25 (有代码 25)，字段 20，属性 6；代表：`IsCaptureBltHidingCursor(nowTimestamp)` @ 0x6630a0; `get_BitsPointer()` @ 0x36d0c0; `get_BufferSize()` @ 0x663f70; `get_OutputWidth()` @ 0x3159e0
- `Mp4ClipWriter` — 方法 25 (有代码 25)，字段 15，属性 2；代表：`get_IsStarted()` @ 0x487fd0; `get_HasAudio()` @ 0x6709c0; `Start(filePath, width, height, frameRate)` @ 0x66f630; `TryProbeVideo(width, height, frameRate, error)` @ 0x66fb20
- `JpegFrameCodec` — 方法 19 (有代码 19)，字段 7，属性 0；代表：`EnsureStarted()` @ 0x66c000; `Encode(bgraPixels, width, height, quality)` @ 0x66b9e0; `Decode(jpeg, width, height, destination)` @ 0x66b3a0; `ReadStreamBytes(stream)` @ 0x66caa0
- `ClipRecordingSession` — 方法 18 (有代码 18)，字段 44，属性 6；代表：`get_IsFinished()` @ 0x65e570; `get_Error()` @ 0x65e550; `get_AudioNote()` @ 0x65e530; `get_FilePath()` @ 0x36d220
- `PhotoShotCamera` — 方法 17 (有代码 17)，字段 6，属性 2；代表：`get_ShotCamera()` @ 0x688270; `get_SuperSampling()` @ 0x688280; `Awake()` @ 0x685c10; `TryCapture(region, orbit, width, height)` @ 0x687150
- `CameraShot` — 方法 16 (有代码 16)，字段 12，属性 2；代表：`get_Spec()` @ 0x622500; `get_BodyHeight()` @ 0x364f30; `TryCreate(spec, subject, shot, error)` @ 0x621a90; `EaseInOut(t)` @ 0x620f50
- `PhotoShotFraming` — 方法 15 (有代码 15)，字段 5，属性 0；代表：`GetFractions(size, heightFraction, shoulderRoom)` @ 0x688980; `IsBodyPart(size)` @ 0x688c40; `NeedsButtOrbit(size)` @ 0x688c60; `GetPartFrame(size)` @ 0x688ac0
- `ClipAudioRecorder` — 方法 9 (有代码 9)，字段 8，属性 3；代表：`get_IsRunning()` @ 0x623a80; `get_LastError()` @ 0x36d210; `set_LastError(value)` @ 0x60b740; `get_Status()` @ 0x623aa0
- `CameraShotSpec` — 方法 3 (有代码 3)，字段 7，属性 0；代表：`Fixed(from, target, distance)` @ 0x620a30; `Orbit(from, target, distance, degrees)` @ 0x620a50; `PushIn(from, target, distanceFrom, distanceTo)` @ 0x620aa0

### Admin / 调试与管理

- `FrameRateProbe` — 方法 51 (有代码 51)，字段 52，属性 15；代表：`get_Enabled()` @ 0x928b90; `set_Enabled(value)` @ 0x928cf0; `get_Instance()` @ 0x928c90; `ResetStatics()` @ 0x9267f0
- `BugReportSnapshot` — 方法 40 (有代码 40)，字段 17，属性 12；代表：`get_Comment()` @ 0x36d0d0; `set_Comment(value)` @ 0x905e40; `get_IncludeLog()` @ 0x371d70; `set_IncludeLog(value)` @ 0x905e60
- `BugReportDialog` — 方法 33 (有代码 33)，字段 50，属性 1；代表：`get_IsOpen()` @ 0xa33bb0; `ResetStatics()` @ 0xa32ed0; `Open()` @ 0xa32940; `HandleEscape()` @ 0xa31960
- `FrameStallWatchdog` — 方法 17 (有代码 17)，字段 21，属性 2；代表：`ResetStatics()` @ 0x92aeb0; `get_Enabled()` @ 0x92b6c0; `set_Enabled(value)` @ 0x92b760; `get_LastPhaseLabel()` @ 0x92b710
- `DesktopCompanionDebugDialog` — 方法 16 (有代码 16)，字段 30，属性 4；代表：`get_IsVisible()` @ 0x342c10; `get_IsResetConfirmationPending()` @ 0x342c10; `get_IsEvoDialog()` @ 0x342c10; `get_WindowRect()` @ 0x54e750
- `BugReportSender` — 方法 12 (有代码 12)，字段 3，属性 0；代表：`Send(snapshot, relayUrl, done)` @ 0x903250; `Interpret(text, failure)` @ 0x902800; `BuildJson(snapshot)` @ 0x901060; `BuildLogNote(snapshot)` @ 0x901490
- `ErrorLogFile` — 方法 12 (有代码 12)，字段 15，属性 1；代表：`get_FilePath()` @ 0x915d30; `Install()` @ 0x9144a0; `ReadForReport(note)` @ 0x915340; `OnLogMessageReceived(condition, stackTrace, type)` @ 0x914a60
- `GameModeDiagnosticsLog` — 方法 11 (有代码 11)，字段 13，属性 2；代表：`ResetStatics()` @ 0x412080; `get_Enabled()` @ 0x412800; `set_Enabled(value)` @ 0x412890; `get_FilePath()` @ 0x412850
- `BugReportLogFilter` — 方法 9 (有代码 9)，字段 8，属性 0；代表：`BuildSendTail(anonymizedLog, maxChars)` @ 0x900560; `ComposeSendLog(errorLog, crashSection, playerLog, maxChars)` @ 0x900830; `ComposeCrashSection(title, crashErrorLog, crashPlayerLog)` @ 0x900590; `AppendBlock(builder, text)` @ 0x900460
- `ErrorLogRetention` — 方法 4 (有代码 4)，字段 3，属性 0；代表：`FormatEntryHeader(at, rest)` @ 0x915d80; `Trim(text, now, maxAge, maxBytes)` @ 0x915e90; `TryParseHeader(text, lineStart, lineEnd, at)` @ 0x9163c0
- `DesktopCompanionCheats` — 方法 2 (有代码 2)，字段 0，属性 0；代表：`IsUnlockAllEnabled(data)` @ 0x981400; `IsUnlockAllEnabled(saveManager)` @ 0x981370
- `DesktopCompanionEventHistoryEntry` — 方法 1 (有代码 1)，字段 4，属性 0；代表：(仅无体/构造/编译器生成)

### ContentPack / 内容包与授权

- `AllAgesCoverageGuard` — 方法 32 (有代码 32)，字段 26，属性 3；代表：`get_Instance()` @ 0x354cf0; `set_Instance(value)` @ 0x354de0; `get_RepairCount()` @ 0x354d90; `set_RepairCount(value)` @ 0x354ec0
- `ContentEntitlementController` — 方法 15 (有代码 15)，字段 5，属性 4；代表：`get_LocalService()` @ 0x36d220; `get_Catalog()` @ 0x34f560; `get_Source()` @ 0x371cc0; `get_CanTogglePacks()` @ 0x676a20
- `ContentEntitlement` — 方法 14 (有代码 14)，字段 4，属性 4；代表：`get_Generation()` @ 0x677420; `set_Generation(value)` @ 0x6775c0; `add_Changed(value)` @ 0x677250; `remove_Changed(value)` @ 0x6774c0
- `ContentPackDefinition` — 方法 9 (有代码 9)，字段 7，属性 7；代表：`get_PackId()` @ 0x677bf0; `get_DisplayName()` @ 0x677b60; `get_Description()` @ 0x677b40; `get_BaseGame()` @ 0x388cf0
- `LocalContentEntitlementService` — 方法 7 (有代码 7)，字段 1，属性 1；代表：`get_ServiceName()` @ 0x678300; `HasEntitlement(packId)` @ 0x677e70; `Refresh()` @ 0x316750; `CollectOwned(buffer)` @ 0x677c30
- `TrialFeatureGate` — 方法 7 (有代码 7)，字段 1，属性 3；代表：`get_GuardedCount()` @ 0x68af90; `get_IsTrialEdition()` @ 0x342c10; `get_LockedReason()` @ 0x68aff0; `IsAlwaysOpen(feature)` @ 0x68ada0
- `ContentPackCatalog` — 方法 6 (有代码 6)，字段 2，属性 2；代表：`get_Packs()` @ 0x333940; `get_MutablePacks()` @ 0x333940; `IsBaseGamePackId(packId)` @ 0x677860; `Find(packId)` @ 0x677770
- `TrialContentWhitelist` — 方法 5 (有代码 5)，字段 3，属性 0；代表：`IsPoseAllowed(id)` @ 0x68a8c0; `IsDanceAllowed(id)` @ 0x68a870; `IsRewardAllowed(id)` @ 0x68a910; `Contains(table, id)` @ 0x68a7e0
- `AllContentEntitlementService` — 方法 4 (有代码 4)，字段 0，属性 1；代表：`get_ServiceName()` @ 0x675e60; `HasEntitlement(packId)` @ 0x3e9af0; `Refresh()` @ 0x316750
- `BaseGameEntitlementService` — 方法 4 (有代码 4)，字段 0，属性 1；代表：`get_ServiceName()` @ 0x675ef0; `HasEntitlement(packId)` @ 0x675e90; `Refresh()` @ 0x316750
- `AllAgesEditionSimulation` — 方法 1 (有代码 1)，字段 0，属性 1；代表：`get_Enabled()` @ 0x342c10
- `TrialEditionSimulation` — 方法 1 (有代码 1)，字段 0，属性 1；代表：`get_Enabled()` @ 0x342c10
- `ContentPackFilter`1` — 方法 3 (有代码 0)，字段 5，属性 0；代表：(仅无体/构造/编译器生成)
- `IContentEntitlementService` — 方法 3 (有代码 0)，字段 0，属性 1；代表：(仅无体/构造/编译器生成)
- `IContentPackMember` — 方法 1 (有代码 0)，字段 0，属性 1；代表：(仅无体/构造/编译器生成)

### Save / 存档与设置

- `FavoriteAppearanceController` — 方法 71 (有代码 71)，字段 49，属性 6；代表：`get_SlotCount()` @ 0x382df0; `CalculateSlotCount(affectionLevel, unlockAll)` @ 0x37d910; `GetSlotUnlockLevel(slot)` @ 0x37fa50; `get_NextSlotLevel()` @ 0x382d50
- `DesktopCompanionSaveManager` — 方法 59 (有代码 59)，字段 26，属性 17；代表：`get_Current()` @ 0x371ca0; `set_Current(value)` @ 0x3ee2d0; `get_Data()` @ 0x371ca0; `get_InitialOutfitSetId()` @ 0x9a0820
- `DesktopCompanionSaveData` — 方法 41 (有代码 41)，字段 217，属性 0；代表：`NormalizeGamePlayHistory()` @ 0x997c40; `NormalizeLifeData()` @ 0x9980f0; `NormalizeTodoList(list)` @ 0x998e80; `ClampBreakCoachInterval(minutes)` @ 0x996a30
- `DesktopCompanionPersistenceCoordinator` — 方法 30 (有代码 30)，字段 14，属性 0；代表：`Configure(persistence, costumes, viewing, rewards)` @ 0x9945c0; `Awake()` @ 0x994220; `OnEnable()` @ 0x995020; `Start()` @ 0x995220
- `DesktopCompanionSettings` — 方法 27 (有代码 27)，字段 24，属性 24；代表：`get_SaveFileName()` @ 0x333940; `get_AutoSaveIntervalSeconds()` @ 0x36d6d0; `get_PassiveProgressSaveIntervalSeconds()` @ 0x437340; `get_KeepBackup()` @ 0x388cf0
- `CharacterTransformPersistence` — 方法 24 (有代码 24)，字段 15，属性 0；代表：`Configure(interaction, persistence, cameraToUse)` @ 0x97ef00; `Start()` @ 0x980320; `OnEnable()` @ 0x97fc00; `OnDisable()` @ 0x97fbf0
- `ScheduleController` — 方法 24 (有代码 24)，字段 17，属性 2；代表：`get_Entries()` @ 0x895240; `get_NotifyAtStartup()` @ 0x8952a0; `SetNotifyAtStartup(value)` @ 0x893dc0; `Add(title, date, minuteOfDay, memo)` @ 0x892800
- `MemoryExchange` — 方法 9 (有代码 9)，字段 4，属性 3；代表：`get_ShardName()` @ 0x9894b0; `get_All()` @ 0x989350; `get_Items()` @ 0x9894a0; `Find(id)` @ 0x988e10
- `DesktopCompanionUserSettingsData` — 方法 6 (有代码 6)，字段 194，属性 0；代表：`ResolveWheelZoomPercent()` @ 0x9a1940; `ResolveIdleEventFirstDelaySeconds()` @ 0x9a1900; `ResolveIdleEventIntervalSeconds()` @ 0x9a1900; `LegacyFrequencyToSeconds(frequency)` @ 0x9a0b10
- `DesktopCompanionCrashRecovery` — 方法 5 (有代码 5)，字段 5，属性 0；代表：`DetectPreviousCrash(previousLaunchUtc, evidence)` @ 0x981470; `ApplySafeSettings(settings)` @ 0x981420; `PreviousLogHasCrashMarker(marker)` @ 0x981850; `HasCrashReportSince(previousLaunchUtc, folder)` @ 0x981610
- `FavoriteAppearanceSaveData` — 方法 1 (有代码 1)，字段 50，属性 0；代表：(仅无体/构造/编译器生成)

### Input / 输入与快捷键

- `MouseGestureActionDispatcher` — 方法 53 (有代码 53)，字段 42，属性 0；代表：`ResolvePlacementMode()` @ 0x940ee0; `OnEnable()` @ 0x940110; `OnDisable()` @ 0x93ffb0; `ResolveReferences()` @ 0x940f00
- `ShortcutKeyController` — 方法 47 (有代码 47)，字段 40，属性 6；代表：`get_DisplayKeyCount()` @ 0x954d40; `get_KeyLabels()` @ 0x954dd0; `get_AssignTitles()` @ 0x954ce0; `EnsureLabels()` @ 0x951dc0
- `MouseGestureActionCatalog` — 方法 42 (有代码 42)，字段 3，属性 2；代表：`IsShortcutExcluded(choice)` @ 0x93b760; `IsGestureExcluded(choice)` @ 0x93b750; `IsAdultOnly(choice)` @ 0x93b390; `IsAvailableInThisEdition(action, panel, option)` @ 0x93b520
- `DesktopInputActivityTracker` — 方法 37 (有代码 37)，字段 23，属性 4；代表：`get_IdleSeconds()` @ 0x34f830; `set_IdleSeconds(value)` @ 0x34f850; `get_IsIdle()` @ 0x34f530; `get_IdleThresholdSeconds()` @ 0x90e000
- `MouseGestureController` — 方法 35 (有代码 35)，字段 20，属性 7；代表：`add_GesturePerformed(value)` @ 0x948680; `remove_GesturePerformed(value)` @ 0x948820; `add_GestureDrawn(value)` @ 0x9485d0; `remove_GestureDrawn(value)` @ 0x948770
- `GlobalKeyStrokeHook` — 方法 21 (有代码 21)，字段 29，属性 1；代表：`add_KeyStroke(value)` @ 0x931ce0; `remove_KeyStroke(value)` @ 0x931e50; `get_IsInstalled()` @ 0x931df0; `Install()` @ 0x930090
- `EmergencyEscapeHatch` — 方法 19 (有代码 19)，字段 12，属性 3；代表：`Install()` @ 0x9135f0; `IsComboDown()` @ 0x913730; `IsSnapshotComboDown()` @ 0x913900; `IsModifiersDown()` @ 0x913860
- `MouseGestureRecognizer` — 方法 11 (有代码 11)，字段 10，属性 4；代表：`get_StepPixels()` @ 0x410be0; `set_StepPixels(value)` @ 0x410c00; `get_MaximumSteps()` @ 0x326be0; `set_MaximumSteps(value)` @ 0x948dc0
- `BossKeyScreenBlanker` — 方法 10 (有代码 10)，字段 4，属性 0；代表：`Resolve(host, create)` @ 0x8e5f40; `Apply(hidden)` @ 0x8e5bf0; `HideCameras()` @ 0x8e5d00; `RestoreCameras()` @ 0x8e6060
- `BossKeyMode` — 方法 7 (有代码 7)，字段 2，属性 1；代表：`get_IsHidden()` @ 0x8e5a90; `set_IsHidden(value)` @ 0x8e5bb0; `add_Changed(value)` @ 0x8e59b0; `remove_Changed(value)` @ 0x8e5ad0
- `InputSystemPointerSync` — 方法 3 (有代码 3)，字段 2，属性 0；代表：`Install()` @ 0x931f60; `Sync()` @ 0x9321e0; `OverwriteEventPosition(eventPtr, device)` @ 0x9320c0

### Show / 演出与舞蹈

- `MiniActionController` — 方法 242 (有代码 242)，字段 249，属性 59；代表：`get_LastAnalPressKind()` @ 0x3b0f80; `set_LastAnalPressKind(value)` @ 0x7fc6a0; `get_IsAnalPressRunning()` @ 0x7fc2a0; `get_ButtWaitRunCount()` @ 0x378cb0
- `WatchDirector` — 方法 156 (有代码 156)，字段 136，属性 45；代表：`get_AskUnknownAppCount()` @ 0x634910; `set_AskUnknownAppCount(value)` @ 0xb4a1e0; `get_LastAskUnknownAppResult()` @ 0x365100; `set_LastAskUnknownAppResult(value)` @ 0x485180
- `ThrowGameController` — 方法 89 (有代码 89)，字段 85，属性 27；代表：`get_Instance()` @ 0x9c43b0; `get_Phase()` @ 0x793f70; `set_Phase(value)` @ 0x795fc0; `get_Kind()` @ 0x5bf6f0
- `ShowDirector` — 方法 81 (有代码 80)，字段 78，属性 8；代表：`get_HasDeferredAppearanceRestore()` @ 0x9adaa0; `RestoreDeferredAppearance()` @ 0x9abf70; `get_IsPlaying()` @ 0x4657b0; `get_Sequence()` @ 0x3b0e10
- `AutoMasturbationController` — 方法 66 (有代码 66)，字段 56，属性 19；代表：`get_DisplayName()` @ 0x832d80; `get_IsRunning()` @ 0x4657b0; `get_IsDrivingSceneStart()` @ 0x832e40; `get_CurrentRewardId()` @ 0x67d1a0
- `AutomaticEventDefinition` — 方法 65 (有代码 65)，字段 51，属性 53；代表：`get_VoiceReactionIds()` @ 0x6c9a20; `get_VoiceChance()` @ 0x6c99c0; `get_HasNamedVoices()` @ 0x6c9700; `get_NamedVoiceOnly()` @ 0x6c9870
- `DanceController` — 方法 60 (有代码 60)，字段 41，属性 11；代表：`get_Database()` @ 0x34f560; `get_Current()` @ 0x45cb80; `get_IsPlaying()` @ 0x459db0; `get_IsIdle()` @ 0x8eaa70
- `ShowBuildContext` — 方法 55 (有代码 55)，字段 18，属性 19；代表：`get_Poses()` @ 0x31ce80; `set_Poses(value)` @ 0x3ee3a0; `get_Dances()` @ 0x365100; `set_Dances(value)` @ 0x485180
- `PoseController` — 方法 46 (有代码 46)，字段 31，属性 9；代表：`get_Database()` @ 0x34f560; `get_Current()` @ 0x3a3d70; `get_IsActive()` @ 0x8f1080; `get_IsIdle()` @ 0x8f10b0
- `WatchStateEstimator` — 方法 46 (有代码 46)，字段 34，属性 16；代表：`get_Confirmed()` @ 0x39e890; `set_Confirmed(value)` @ 0x39e960; `get_ConfirmedSince()` @ 0xb67840; `set_ConfirmedSince(value)` @ 0xb678e0
- `ShowTemplateRunner` — 方法 31 (有代码 31)，字段 20，属性 7；代表：`get_Templates()` @ 0x9bdd20; `get_RunningTemplateId()` @ 0x9bdce0; `get_IsPlaying()` @ 0x9bdb60; `get_ProgressText()` @ 0x9bdc90
- `ShowSequence` — 方法 21 (有代码 21)，字段 18，属性 11；代表：`get_Steps()` @ 0x36d0d0; `get_Index()` @ 0x371cd0; `get_Count()` @ 0x9bacf0; `get_HasCurrent()` @ 0x9bb2b0
- `BongoFeature` — 方法 14 (有代码 14)，字段 5，属性 6；代表：`ResetStatics()` @ 0x53ab70; `get_IsAvailable()` @ 0x53ae70; `get_SavedKind()` @ 0x53b090; `get_SavedProp()` @ 0x53b120
- `MiniActionCatalog` — 方法 12 (有代码 12)，字段 3，属性 4；代表：`get_NotImplementedReason()` @ 0x7eaff0; `get_Entries()` @ 0x7eae20; `BuildEntries()` @ 0x7ea480; `get_All()` @ 0x7eae10
- `ShowStep` — 方法 11 (有代码 11)，字段 12，属性 0；代表：`Pose(poseId, emotionId, seconds, label)` @ 0x9bb900; `Dance(danceId, emotionId, seconds, label)` @ 0x9bb650; `Outfit(outfitId, poseId, emotionId, seconds)` @ 0x9bb780; `Undress(action, emotionId, seconds, label)` @ 0x9bba50
- `AutomaticEventTimeline` — 方法 9 (有代码 9)，字段 6，属性 0；代表：`Sample()` @ 0x316750; `NoteStarted(definition, quietGesture, direct, show)` @ 0x316750; `NoteNotStarted(definition, quietGesture, direct, show)` @ 0x316750; `NoteEnded(eventId, interrupted, stopReason)` @ 0x316750
- `DanceDatabase` — 方法 9 (有代码 9)，字段 4，属性 4；代表：`get_All()` @ 0x8eb600; `get_AllIncludingLocked()` @ 0x333940; `get_CheerfulExpressionIds()` @ 0x34f560; `get_Categories()` @ 0x34f550
- `PoseDatabase` — 方法 6 (有代码 6)，字段 2，属性 2；代表：`get_All()` @ 0x8f1760; `get_AllIncludingLocked()` @ 0x333940; `Get(id)` @ 0x8f15b0; `GetByDisplayName(displayName)` @ 0x8f14c0
- `ShowTemplateCatalog` — 方法 4 (有代码 4)，字段 1，属性 1；代表：`get_All()` @ 0x9bc160; `Get(id)` @ 0x9bc050; `Build()` @ 0x9bbce0; `CompareOrder(left, right)` @ 0x9bbf90
- `ViewingModeDatabase` — 方法 4 (有代码 4)，字段 1，属性 1；代表：`get_All()` @ 0x333940; `GetPose(id)` @ 0x8fdac0; `EnsureDefaults()` @ 0x8fd830

### DesktopIntegration / 桌面集成

- `WindowModeController` — 方法 154 (有代码 154)，字段 128，属性 7；代表：`ResetStatics()` @ 0x967be0; `get_FitWindowToVirtualDesktop()` @ 0x9708a0; `get_FitWindowIsOverridden()` @ 0x970800; `get_InitialWindowSettled()` @ 0x970990
- `BackgroundProtector` — 方法 39 (有代码 39)，字段 63，属性 5；代表：`ReleaseHeldCaptureExclusionLocked()` @ 0x61f310; `IsHeldCaptureExclusionInEffectLocked()` @ 0x61e150; `get_PlateGrabTicks()` @ 0x3a3d70; `get_ComposeTicks()` @ 0x45cb80
- `WatchForegroundProbe` — 方法 33 (有代码 33)，字段 17，属性 8；代表：`get_ProcessId()` @ 0x39e950; `set_ProcessId(value)` @ 0x95c1d0; `get_ProcessName()` @ 0x371ca0; `set_ProcessName(value)` @ 0x3ee2d0
- `FullScreenStateProbe` — 方法 32 (有代码 32)，字段 12，属性 3；代表：`get_State()` @ 0x3159e0; `set_State(value)` @ 0x3232f0; `get_CanOverlay()` @ 0x92d970; `Reset()` @ 0x92d4a0
- `DesktopResizeCursor` — 方法 25 (有代码 25)，字段 13，属性 1；代表：`get_IsActive()` @ 0x910440; `Request(owner, shape)` @ 0x90f310; `Release(owner)` @ 0x90ef70; `TryApply(shape)` @ 0x90f4d0
- `DesktopCompanionMonitors` — 方法 17 (有代码 17)，字段 11，属性 2；代表：`get_FitAllMonitors()` @ 0x90cee0; `set_FitAllMonitors(value)` @ 0x90cf80; `get_SelectedMonitorId()` @ 0x90cf30; `set_SelectedMonitorId(value)` @ 0x90cfe0
- `WindowsAutoStart` — 方法 17 (有代码 17)，字段 7，属性 2；代表：`get_IsSupported()` @ 0x3e9af0; `IsEnabled()` @ 0x973210; `SetEnabled(enabled)` @ 0x973c80; `get_ValueName()` @ 0x9741e0
- `DesktopTrayIcon` — 方法 12 (有代码 12)，字段 12，属性 0；代表：`ResetStatics()` @ 0x910740; `Install()` @ 0x910610; `TryCreateWhenMainWindowReady()` @ 0x910930; `OnDestroy()` @ 0x910700
- `DesktopCompanionFrameRateLimit` — 方法 9 (有代码 9)，字段 5，属性 2；代表：`get_ChoiceLabels()` @ 0x90a9f0; `ResetStatics()` @ 0x90a7e0; `Normalize(value)` @ 0x90a700; `ToIndex(value)` @ 0x90a840
- `DesktopWorkAreaProvider` — 方法 9 (有代码 9)，字段 6，属性 0；代表：`GetSnapshot()` @ 0x6648d0; `ResolveWorkArea(x, y, fallback)` @ 0x664ab0; `ClampRectToWorkArea(rect, fallback)` @ 0x663f80; `EnumDisplayMonitors(deviceContext, clip, proc, data)` @ 0x664270
- `DesktopCompanionDisplaySync` — 方法 5 (有代码 5)，字段 2，属性 1；代表：`ResetStatics()` @ 0x90a270; `get_IsEnabled()` @ 0x90a310; `ApplyDefault()` @ 0x90a120; `Apply(enabled)` @ 0x90a1e0

## 4. 其他程序集中的相关候选（按名称匹配）

- `UnityEngine.WebCamTexture` — 方法 17 (有代码 17)，字段 0；代表：`get_devices` @ 0x2299ab0; `Play` @ 0x2299860; `Stop` @ 0x2299920
- `UnityEngine.Rendering.DisallowSmallMeshCulling` — 方法 8 (有代码 8)，字段 2；代表：`get_applyToChildrenRecursively` @ 0x10eaad0; `set_applyToChildrenRecursively` @ 0x1fb0cb0; `OnEnable` @ 0x1fb0bc0
- `System.Runtime.Remoting.Messaging.CADMethodCallMessage` — 方法 6 (有代码 6)，字段 1；代表：`get_Uri` @ 0x36d220; `Create` @ 0x113d180; `GetArguments` @ 0x113d220
- `Evo.UI.NestedScrollManager` — 方法 6 (有代码 6)，字段 4；代表：`Awake` @ 0xbedd10; `OnBeginDrag` @ 0xbeddd0; `OnDrag` @ 0xbedf00
- `Unity.VisualScripting.UnityOnScrollMessageListener` — 方法 2 (有代码 2)，字段 0；代表：`OnScroll` @ 0x21afc40
- `UnityEditor.Analytics.StallMarkerAnalytic` — 方法 2 (有代码 2)，字段 3；代表：`CreateStallMarkerAnalytic` @ 0x26c2a30
- `Unity.VisualScripting.NullMeansSelfAttribute` — 方法 1 (有代码 1)，字段 0；代表：
- `UnityEngine.WebCamDevice` — 方法 1 (有代码 1)，字段 5；代表：`get_name` @ 0xd5dfa0
- `System.Runtime.Remoting.Activation.IConstructionCallMessage` — 方法 6 (有代码 0)，字段 0；代表：
- `System.Runtime.Remoting.Messaging.IMethodCallMessage` — 方法 0 (有代码 0)，字段 0；代表：
- `UnityEngine.Rendering.CullMode` — 方法 0 (有代码 0)，字段 4；代表：
- `.FillMethod` — 方法 0 (有代码 0)，字段 6；代表：
- `UnityEngine.WebCamKind` — 方法 0 (有代码 0)，字段 6；代表：

## 5. 规模最大的 40 个类（按有代码方法数）

| 类 | 方法 | 有代码 | 字段 | 属性 | 前 3 个 RVA |
|---|---:|---:|---:|---:|---|
| `DesktopCompanionFeatureUIController` | 961 | 961 | 508 | 107 | 0x49fdb0, 0x49fa50, 0x492e80 |
| `InviteSexController` | 931 | 931 | 905 | 306 | 0x793ea0, 0x795eb0, 0x7918f0 |
| `AudioLipSyncController` | 618 | 618 | 548 | 163 | 0x3e87c0, 0x3e8720, 0x3e87c0 |
| `CharacterReactionController` | 480 | 480 | 356 | 121 | 0x342c10, 0x371cc0, 0x598540 |
| `AutoConversationScheduler` | 331 | 329 | 410 | 57 | 0x6ae190, 0x6983e0, 0x6c26d0 |
| `CharacterWindowSitController` | 250 | 250 | 381 | 39 | 0x5f8450, 0x5f8ce0, 0x5f74e0 |
| `MiniActionController` | 242 | 242 | 249 | 59 | 0x3b0f80, 0x7fc6a0, 0x7fc2a0 |
| `CharacterContextMenu` | 230 | 230 | 137 | 23 | 0x565630, 0x560040, 0x5656a0 |
| `WhipController` | 229 | 229 | 249 | 66 | 0x34f560, 0x887dd0, 0x888440 |
| `DesktopCompanionUIController` | 215 | 215 | 125 | 56 | 0xa4a130, 0xa49c50, 0xa4a770 |
| `CharacterRotationController` | 190 | 190 | 157 | 58 | 0x3f9ed0, 0x5d0430, 0x5c91f0 |
| `ModeToolPalette` | 179 | 179 | 199 | 22 | 0xafaad0, 0xafab70, 0xaf0b20 |
| `AffectionHoverUIController` | 171 | 171 | 279 | 26 | 0xa17fd0, 0xa17d20, 0xa17c70 |
| `<>c` | 169 | 169 | 1 | 0 | 0x61b0f0, 0x317da0, 0x6167e0 |
| `CharacterThrowController` | 167 | 167 | 315 | 29 | 0x5e5410, 0x5d9c90, 0x5d23f0 |
| `WatchDirector` | 156 | 156 | 136 | 45 | 0x634910, 0xb4a1e0, 0x365100 |
| `WindowModeController` | 154 | 154 | 128 | 7 | 0x967be0, 0x9708a0, 0x970800 |
| `RewardSceneController` | 149 | 149 | 114 | 37 | 0x34f560, 0x331480, 0x42d600 |
| `AvatarModeController` | 133 | 133 | 154 | 30 | 0x44c3a0, 0x452b80, 0x450570 |
| `OutfitSetController` | 126 | 126 | 46 | 13 | 0x3a8b40, 0x3adf70, 0x3a7b80 |
| `ClipCaptureManager` | 119 | 119 | 79 | 28 | 0x576b10, 0x62dac0, 0x62db20 |
| `EvoSettingsPanel` | 118 | 118 | 98 | 18 | 0x3e9af0, 0xab4020, 0xab3f40 |
| `TreasureChestOpeningController` | 116 | 116 | 83 | 27 | 0xa258a0, 0xa21470, 0xa21410 |
| `CharacterInteractionController` | 115 | 115 | 91 | 16 | 0x5870c0, 0x587b70, 0x5835c0 |
| `InviteSexProfile` | 109 | 109 | 50 | 45 | 0x3159e0, 0x3232f0, 0x333940 |
| `AvatarBodyRetargeter` | 106 | 106 | 138 | 22 | 0x426110, 0x42d600, 0x42d840 |
| `PenisInteractionController` | 98 | 98 | 90 | 28 | 0x7949e0, 0x6c2300, 0x8077a0 |
| `BukkakeController` | 97 | 97 | 128 | 17 | 0x71af60, 0x7158d0, 0x71c5e0 |
| `HandCaressController` | 97 | 97 | 82 | 25 | 0x7d6220, 0x7d7920, 0x7d6af0 |
| `DesktopCompanionTreasureController` | 96 | 96 | 30 | 21 | 0x34f560, 0x34f550, 0x9d5a80 |
| `PhotoAlbumDialog` | 96 | 96 | 105 | 8 | 0xb108f0, 0xb0daf0, 0xb0fc30 |
| `PhotoModeController` | 95 | 95 | 58 | 22 | 0x683180, 0x684710, 0x67fe10 |
| `DesktopCompanionUITheme` | 95 | 95 | 88 | 26 | 0xa57970, 0xa572d0, 0xa57900 |
| `CharacterClickTouchProfile` | 94 | 94 | 93 | 79 | 0x571e20, 0x571e60, 0x572170 |
| `InviteSexLines` | 93 | 93 | 27 | 0 | 0x7c5ae0, 0x439e20, 0x7c4f80 |
| `IdleToyRequestController` | 90 | 90 | 106 | 16 | 0x6f02e0, 0x6e6880, 0x6e4210 |
| `ThrowGameController` | 89 | 89 | 85 | 27 | 0x9c43b0, 0x793f70, 0x795fc0 |
| `VibratorInteractionController` | 87 | 87 | 55 | 23 | 0x868910, 0x863a70, 0x8645c0 |
| `EnemaController` | 85 | 85 | 95 | 19 | 0x34f560, 0x83a110, 0x839b60 |
| `NippleShapeController` | 81 | 81 | 87 | 17 | 0x398450, 0x3983e0, 0x398560 |

## 6. 从零重写脚本层的模块清单与工作量提示

重写顺序建议（每项包含：数据定义/加载、运行时控制器、UI 绑定、持久化；数字为 DesktopCompanionMvp 中该类方法量级，供排期参考，不等于原代码行数）：

| 模块 | 范围 | 代表类 | 粗估 |
|---|---|---|---|
| M0 核心骨架 | 启动/单实例/主线程泵、模式状态机、事件总线、设置与存档读写、对象注册表。 | `DesktopCompanionBootstrap`、`WindowsPresentationBootstrap`、`DesktopCompanionModeController`、`DesktopCompanionSaveManager`、`DesktopCompanionPersistenceCoordinator`、`SafeTeardown` | 2–4 人周 |
| M1 输入与窗口 | 全局键鼠钩子、鼠标手势识别、快捷键表、窗口/置顶/鼠标穿透/多显示器、Win32 窗口枚举。 | `ShortcutKeyController`、`MouseGestureController`、`MouseGestureRecognizer`、`GlobalKeyStrokeHook`、`WindowModeController`、`DesktopCompanionMonitors` | 2–3 人周 |
| M2 角色呈现 | 换装/体型/肤色/发型/瞳孔、表情混合形状、视线、二级运动、姿态与动画状态机。 | `CharacterExpressionController`、`CharacterGazeController`、`AvatarModeController`、`OutfitSetController`、`PoseController`、`CharacterRotationController` | 4–6 人周 |
| M3 触摸与反应 | 点击/拖拽命中、身体部位路由、触摸配置与节流、反应选择/动画/语音/字幕、亲密度累加。 | `CharacterReactionController`、`CharacterTouchController`、`ReactionExpressionController`、`CharacterClickReactionDatabase`、`AffectionLevelController` | 3–5 人周 |
| M4 口型与语音 | WASAPI 回环/麦克风采集、PCM 分析、元音→BlendShape、语音仲裁与语音库、录音回放。 | `AudioLipSyncController`、`AudioLipSyncPcmAnalyzer`、`AudioLipSyncWasapiCapture`、`CharacterLipSyncController`、`VoiceArbiter` | 2–3 人周 |
| M5 对话与 AI | 对话定义/TSV 加载、自动对话调度、外部 Chat Completions 请求/解析、情绪标签驱动表情与触摸倾向。 | `ConversationController`、`AutoConversationScheduler`、`ConversationTsvLoader`、`ConversationReactionController`、`ChatCompletionsRequest`（重建等价物见 ai_emotion） | 2–4 人周 |
| M6 主界面 FeatureUI | 981 个按钮/面板/页签的绑定表、主题、提示、帮助、本地化、悬停好感显示。 | `DesktopCompanionFeatureUIController`、`DesktopCompanionUIController`、`DesktopCompanionUITheme`、`FeatureHelpPanel`、`EvoUiRoot` | 5–8 人周 |
| M7 奖励/宝物/小游戏 | 奖励场景定义与播放、宝箱开箱、敏感度计、迷你动作、抛掷/小事(event)调度。 | `RewardSceneController`、`RewardSceneDatabase`、`TreasureChestOpeningController`、`MiniActionController`、`AutomaticEventTimeline`、`ThrowGameController` | 3–5 人周 |
| M8 演出与舞蹈 | ShowTemplate/舞种目录、编舞步进、镜头、灯光、服装切换与脚本时间线。 | `ShowDirector`、`ShowTemplateCatalog`、`DanceController`、`WatchDirector`、`DanceDatabase` | 3–4 人周 |
| M9 内容包/授权/试玩 | 内容包定义与筛选、entitlement 服务、试玩门控、全年龄覆盖守卫。 | `ContentPackCatalog`、`ContentPackDefinition`、`ContentEntitlementController`、`TrialFeatureGate`、`AllAgesCoverageGuard` | 1–2 人周 |
| M10 存档/设置/诊断 | 存档结构（数十个 SaveData 记录类型）、设置面板、崩溃恢复、日志与错误上报、帧率/负载探针。 | `DesktopCompanionSaveData`、`DesktopCompanionSettings`、`DesktopCompanionCrashRecovery`、`BugReportSender`、`FrameRateProbe` | 2–3 人周 |

合计约 **27–47 人周**（单人 6–11 个月）才能得到接近行为等价的重写；若只重建“触摸→反应→口型→情绪→好感”主干（M0/M1/M2/M3/M4 子集），约 8–12 人周。数据表（EmotionEngine、TouchRouter、TakeoverPolicy、ChatCompletionsRequest）已在 `ai_emotion/reconstructed/` 有 C# 等价物，可直接并入 M5。

## 7. 产物与限制

- 全量类表（含类型索引、命名空间、方法/有代码/字段/属性数、代表性 RVA、方法起始下标）：`METHOD_INDEX_classes.csv`。
- 全量签名：`H:\F261216R3-rework\metadata\dump_skeleton.cs`（16,612 类型 / 93,267 字段 / 144,127 方法签名+RVA）；Il2CppDumper 新产物 `recon\decompiled\il2cppdumper\dump.cs`（27.9MB，含字段偏移与签名）与 `DummyDll\`。
- Cpp2IL 产出 dummy DLL/IL 恢复/ISIL 原始反汇编，见 `recon\tools\decompile\ghidra_batch_howto.md` 与 `recon\DECOMPILE_REPORT.md`；本索引的地位是“方法与 RVA 的权威地图”，方法体语义需查 ISIL/反编译或保留的 ai_emotion 等价物。
