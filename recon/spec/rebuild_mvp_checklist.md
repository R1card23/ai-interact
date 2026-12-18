# 重建 MVP 任务清单（game-spec 视角）

对应主规格第 11 节。目标不是一次性复刻全部 7.2 GB 资产，而是先做“可编译、可测、AI 契约可回归”的垂直切片。每个任务均附验收点，状态默认 `todo`。

## M0 工程可编译（前置）

- [ ] 保持 `DesktopHeartRebuild` 场景/资产不变，在独立程序集/文件夹新增 MVP 代码，避免覆盖 1,587 个占位脚本（后续替换时按同名类逐个回填并保留 `.meta`）。
- [ ] 解决 `System.Text.Json` 依赖：在 `Assets/Plugins/Rebuild/` 放兼容 DLL，或 MVP 改用 Newtonsoft.Json；定义 `DESKTOP_HEART_REBUILD` 后确认编译通过。
- [ ] 补 manifest 包：先只加编译所需（InputSystem? 以实际引用为准），InferenceEngine 留到 M6；URP/TMP 等先看导入报错再加。
- [ ] Shader 目前为 Dummy：MVP 用占位材质/无光照 UI；不要因此阻塞逻辑。
- 验收：Unity CLI 编译 0 error；空场景进入 Play 无异常；能加载一个最小 MonoBehaviour。

## M1 纯逻辑层（不依赖场景资产，可先做）

- [ ] `SaveData` 最小 DTO：字段名与 `DesktopCompanionSaveData` 一致（尤其 `schemaVersion=55`, `affectionLevel/Points`, `unlockedItemIds`, `unlockedRewardSceneIds`, `localOwnedContentPackIds`），实现 JSON 往返。
- [ ] `AffectionModel`：10000 点/级、点数 0..9999、Trial 上限、MaxLevel、EffectiveLevel≥2000 视为全解锁、`AddPointsCore` 防重复发奖、事件 PointsChanged/LevelUp。
- [ ] `ModeArbiter`：`Priority` 表、`CanRun`、`TryEnter`、Pose↔Dance 特例、reclaimer/waiting/orphan 8s/holdProbe。
- [ ] `UnlockModel`：`IsCatalogManaged` + `IsItemUnlocked` 抽象、`RewardSceneController.IsUnlocked` 精确分支、`MeetsRequirements` 服装/事件条件。
- [ ] `TouchGestureClassifier`：从指针候选得到 15 部位 × 5 手势（阈值可配置）；输出与 `CharacterTouchEvent` 同形。
- [ ] `ReactionRouter`：`CanRun(ClickReaction)` + click-only 只放行 RapidClick + 回调。
- 验收：用 NUnit/EditMode 测试覆盖第 11.4 节矩阵；不启动场景也能跑绿。

## M2 原生接线最小切片

- [ ] 新建桌面/目标窗口，输入系统产生指针候选 → 射线碰撞/矩形身体部位映射 → `TouchGestureClassifier` → 事件广播。
- [ ] `Presentation`：`ShowDialogue(string)` 2.5/4.5/7.0s 逻辑、`DialogueChanged`、气泡占位 UI；`ShowDialogue(voice)` 四态返回。
- [ ] `ExpressionController`：15 基础类型 + 临时/优先级/Reset/Blink 状态机；BlendShape 写入可先用占位 Renderer。
- [ ] `RewardGate`：仿真 `RewardSceneController.IsUnlocked` + `Play` 的 6 步门控 + `InviteSexController.BlocksSceneSwitch`（bool+固定 sceneId 版本），先不接动画。
- [ ] `GestureDispatcher`：实现 `tool`/`mini_action`/`content_mode`/`photo` 的空实现与日志，使 AI 契约先跑通。
- 验收：AI 侧车 `/session` 能拿到 9 个字段；`say`/`expression`/`priority`/`reward_scene` 八类动作均能返回可诊断结果。

## M3 数据/资产接入

- [ ] 导入或转换 `CharacterExpressionDatabase`（先 15 条，后 164 条）与 `RewardSceneDatabase`/`RewardCatalog` 最小条目。
- [ ] 接入 `CostumeController.IsUnlocked`、`ItemUnlockController`、`RewardCatalog` 的真实状态；跑通 `requiredCostumeId` 与目录解锁。
- [ ] `DanceDatabase`/`PoseDatabase` 最小条目 + `DanceController`/`PoseController` 真实播放与 mode/reclaimer。
- [ ] `InviteSexController` 最小状态机：Active 标志、固定 sceneId、BlocksSceneSwitch、EndNow。
- 验收：M1 的测试迁移到真实资产，旧 `unlockedRewardSceneIds` 不能绕过 catalog 解锁。

## M4 真实触摸/反应/语音

- [ ] `CharacterTouchController` 等价实现替换占位（保留序列化字段名/类名），接入真实场景。
- [ ] `CharacterTouchReactionMix` 权重表 + `CharacterClickReactionDatabase`（Inspector+TSV 覆盖）。
- [ ] `CharacterReactionController.TryReact/TryClickReaction` 主路径与反应播放（动画/表情/语音/对白）；`CharacterReactionAudioController.RequestVoice` + `VoiceArbiter.Decide` 四态。
- [ ] `CharacterLipSyncController` 真实 viseme + `CharacterExpressionController.SetLipSyncOverlay/Suppression`。
- 验收：触摸事件到动作/表情/语音/气泡全链路；口型与表情不互相覆盖；语音四态可观测。

## M5 模式化功能

- [ ] `DesktopCompanionFeatureUIController` 面板栈、打开/关闭/位置、`FeaturePanel` 映射与 `IsFeatureUnlocked/IsPanelUsable`。
- [ ] `MouseGestureActionDispatcher` 全动作表：切换/放置/启动成人工具、TakePhoto、RunMiniAction、StartConversation、SetContentMode。
- [ ] `MiniActionController` 12 种桥段 + yield/resume 流程。
- [ ] `PhotoModeController` + `PhotoShotCamera`/`PhotoComposite`（先占位截图，后真实合成）。
- [ ] `Dance/Pose` 的连续播放与 yield 恢复；`RewardSceneController` 完整阶段/敏感度/恢复。
- 验收：P0 模式矩阵 + 互斥/恢复；AI 所有动作能在原生 UI 上触发与停止。

## M6 AvatarMode / 物理 / 内容包

- [ ] 引入 InferenceEngine 包与 `AvatarMode/` 模型资源；`AvatarPoseEstimator` 四 Worker 阶段机 + `AvatarBodyRetargeter`；摄像头输入与降级（无摄像头时禁用）。
- [ ] `AvatarPoseGame`（Stretch/Dance）判定/台词。
- [ ] MagicaCloth2 依赖包与网格绑定（美术后期）。
- [ ] `ContentEntitlement` Local/AllOwned/BaseGameOnly + `ContentPackFilter<T>` Generation 刷新；UI 锁定占位。
- 验收：摄像头帧率/丢帧/超时指标接近原实现；内容包开关即时影响可用条目。

## 不要做 / 延后

- 不要重写 1,587 个占位脚本中的 UI/第三方库垃圾代码；按调用链替换即可。
- 不要在 MVP 前导入/修复全部 3,352 PNG、1,915 OGG、678 AnimationClip；用占位资产先锁定逻辑。
- 不要用插件 Prefix 的触摸上报作为原生是否接受触摸的依据；MVP 必须分离 input intent 与 accepted event。

## 参考

- 主规格：`H:\F261216R3-rework\recon\docs\GAME_LOGIC_SPEC.md`
- AI 契约：`H:\F261216R3-rework\recon\spec\ai_takeover_contract.md`
- 现有逻辑源码：`H:\F261216R3-rework\ai_emotion\reconstructed\`（只读参考）
- 当前工程：`H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild`
