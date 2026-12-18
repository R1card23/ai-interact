# recon/spec 目录说明

主规格在 `../docs/GAME_LOGIC_SPEC.md`（11 节 + 全局未决问题）。本目录是随规格生成的证据/落地件：

| 文件 | 内容 |
|---|---|
| `ai_takeover_contract.md` | AI 侧车 `/session` 字段来源、`/reply` 动作→原生 API 映射、独占门与回归用例 |
| `rebuild_mvp_checklist.md` | 按 P0–P3 拆分的 MVP 任务、验收点和明确延后项 |
| `class_extract2.txt` | 44 个目标类的 `dump.cs` 原文（字段偏移、方法签名、RVA、嵌套类型） |
| `enum_extract.txt` | 关键枚举值（手势、部位、模式、FeaturePanel、MiniActionKind、VoiceCategory 等） |
| `_extract_classes.py` | 从 `dump.cs` 抽类的脚本（参数：类名列表；输出 `class_extract2.txt`） |
| `_extract_enums.py` | 从 `dump.cs` 抽枚举的脚本（输出 `enum_extract.txt`） |
| `_disasm.py` | 用 pefile+capstone 按 RVA 反汇编 `GameAssembly.dll`：`python _disasm.py <dll> <rvaHex> [lenHex]` |

## 重组要点（与主规格一致）

1. `CharacterTouchController.Emit` 原生门控在事件广播前；插件 Prefix 会在门控之前上报，重写时将两者分离。
2. `DesktopCompanionModeController` 的优先级是固定跳表：Normal100 < MouseHandIK200 < AudioLipSync250 < ClickReaction300 < Dressing/BodyCustomize400 < Pose/Avatar/Bongo500 < Dance600 < Thrown650 < Conversation700 < Reward800；Pose↔Dance 强制互切。
3. `RewardSceneController.Play` 不直接检查 `requiredAffectionLevel`；实际门槛为 InviteSex 场景锁、`IsUnlocked`、`requiredCostumeId`、`TryEnter(Reward)`、动画请求接受。
4. `RewardSceneController.IsUnlocked` 对 catalog-managed 条目委托 `ItemUnlockController.IsItemUnlocked(def)`，忽略 `unlockedRewardSceneIds`；非 catalog-managed 才先看运行时 `unlockedIds` 再回退物品解锁。`unlockedItemIds` 为主数据，`unlockedRewardSceneIds` 为旧版/展示镜像。
5. `CompanionVoiceLine`/`ShowDialogue(voice)` 走 VoiceArbiter 四态（Played/Queued/Dropped/Blocked）；AI `say` 仅走 `ShowDialogue(string)`。
6. `DesktopCompanionFeatureUIController` 管面板，`DesktopCompanionModeController` 管模式；面板打开不等于进入模式。

## 置信度标签

`[E]` 反汇编/元数据直接可见；`[P]` 控制流重建；`[I]` 由命名/字段/插件行为推断；`[U]` 当前证据不足。写入任何新结论时请沿用标签。
