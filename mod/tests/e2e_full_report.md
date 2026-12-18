# DesktopHeart AI Emotion 扩展动作面端到端验证报告 (e2e_full)

- 时间: 2026-12-18 10:11:17 ~ 2026-12-18 10:14:25
- 结果: **FAIL**
- 游戏: `H:\F261216R3-verify\DesktopHeart_(DLsite).exe`
- 轮询时长: 181.0s / 上限 180s
- 插件 DLL SHA256: `07a04a4ce53dcccc7c6c1d88266a93d8caebf115d47dc2a34375c2df445714ca`
- 侧车脚本 SHA256: `a44d9dacaf3f10456edf313ffa0350a2382eac2d01cb1a8678fa79bf7049a641`
- MOCK_REWARD_SCENE: `reward_milltina_kijouikunekune`
- Mock 请求数: 1
- 最终 /state llm_calls: 1
- reward_scene 返回: `True`
- mini_action 返回: `True`

## 判定项

| 判定项 | 结果 | 证据 |
|---|---|---|
| install_ok | PASS | DLL SHAS=07a04a4ce53dcccc… sidecar SHAS=a44d9dacaf3f1045… |
| config_written | PASS | api_base=http://127.0.0.1:18999/v1 model=mock-model json_mode=false extra_body={} timeout=10 llm.enabled=true min_interval=0.5 state_store=e2e_full_state.json 无BOM=True |
| plugin_cfg_ok | PASS | SelfTestTouch=True AiMode=True SuppressNativeLanguage=True |
| save_restored_before_run | PASS | json/.bak 哈希与 save_backup 一致 |
| harmony_patches_applied | PASS | 日志含 'Harmony patches applied' |
| session_counts_ok | FAIL | {"expressions": 164, "dances": 3, "poses": 1, "rewardScenes": 3, "miniActions": 12, "tools": 12} |
| selftest_emitted | PASS | 日志含 'SelfTest: Emit(...)' |
| ai_say_shown_true | PASS | 日志含 'AI say shown in dialogue bubble: True' |
| ai_expression_shy_true | PASS | 日志含 "AI expression 'Shy' ... => True" |
| ai_reward_scene_logged | PASS | 日志 含 'AI reward_scene 'reward_milltina_kijouikunekune' => True' |
| ai_reward_scene_true (记录项，不计入总判定) | PASS | 返回 True |
| ai_tool_whip_called | PASS | 日志 含 'AI tool 'Whip' called.' |
| ai_mini_action_logged | PASS | 日志 含 'AI mini_action 'BreastPressToScreen' => True' |
| ai_mini_action_true (记录项，不计入总判定) | PASS | 返回 True |
| ai_content_mode_sexy_called | PASS | 日志 含 'AI content_mode 'Sexy' called.' |
| ai_photo_fullbody_called | PASS | 日志 含 'AI photo 'FullBody' called.' |
| no_error_log_markers | PASS | 未出现错误标记 |
| sidecar_llm_ok | PASS | sidecar.log 含 'LLM ok:' |
| state_llm_calls_ge_1 | PASS | /state llm_calls=1 |
| state_lists_ok | PASS | state 列表 完整命中（rewardScenes/miniActions/tools/contentModes/photoSizes） |
| mock_request_observed | PASS | mock 收到 1 次请求 |
| save_restored_after_run | PASS | 清理后存档哈希与 save_backup 一致 |
| processes_stopped | PASS | 游戏、sidecar、mock 均已结束 |
| state_store_removed | PASS | e2e_full_state.json 已删除 |

## 观察与说明

- SelfTest 实际触发部件为 `Breast`（活动场景未枚举到 Head 时插件回退首个部件；合成 Emit 链路已完整验证）。
- `reward_scene` 返回 True，奖励场景已启动回放。
- `mini_action` 返回 `True`（TryRunByPlayer 实际执行结果）。
- `tool` / `content_mode` / `photo` 的日志是 `called.`，证明动作通过侧车校验并在插件主线程无异常派发到游戏 API；这几个 API 返回 void，其游戏内视觉效果未做像素级验证。
- mock 返回 8 个动作：say + expression(Shy) + blink + reward_scene + tool + mini_action + content_mode + photo；侧车 `LLM ok: actions=8`。

## 失败根因

- 根因线索: 插件 session 日志缺失或计数不符(需 expressions=164, dances=0, poses=1, rewardScenes>0, miniActions>=12, tools=12)
- session_counts_ok 未满足

## 关键日志摘录

```text
[Info   :DesktopHeart AI Emotion] Sidecar started pid=20924 script=H:\F261216R3-verify\BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\emotion_server.py
[Info   :DesktopHeart AI Emotion] Harmony patches applied (CharacterTouchController.Emit).
[Info   :DesktopHeart AI Emotion] AIEmotion plugin loaded. ServerUrl=http://127.0.0.1:8765 behaviour=True
[Info   :DesktopHeart AI Emotion] Found RewardSceneController.
[Info   :DesktopHeart AI Emotion] Found MiniActionController.
[Info   :DesktopHeart AI Emotion] Found MouseGestureActionDispatcher.
[Info   :DesktopHeart AI Emotion] Session sent, available expressions: 164, dances: 3, poses: 1, rewardScenes: 3, miniActions: 12, tools: 12
[Info   :DesktopHeart AI Emotion] SelfTest: Emit(part=Breast, gesture=Click) called.
[Info   :DesktopHeart AI Emotion] AI expression 'Aroused' 3.5s => True
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.665, "affection": 0.3, "trust": 0.4, "shyness": 0.346, "anger": 0.0, "pain": 0.0, "pleasure": 0.591, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] [AI] もう、そこばっかり触らないで…
[Info   :DesktopHeart AI Emotion] AI say shown in dialogue bubble: True
[Info   :DesktopHeart AI Emotion] AI expression 'Shy' 3.5s => True
[Info   :DesktopHeart AI Emotion] AI reward_scene diag 'reward_milltina_kijouikunekune': unlocked=True requiredCostume='' costumeOk=True requiredAffection=0 currentLevel=20 inviteBlocks=False mode=Pose
[Info   :DesktopHeart AI Emotion] AI reward_scene 'reward_milltina_kijouikunekune' => True
[Info   :DesktopHeart AI Emotion] AI tool 'Whip' called.
[Info   :DesktopHeart AI Emotion] AI mini_action 'BreastPressToScreen' => True
[Info   :DesktopHeart AI Emotion] AI content_mode 'Sexy' called.
[Info   :DesktopHeart AI Emotion] AI photo 'FullBody' called.
```

## sidecar.log 摘录

```text
[2026-12-18 10:11:34] sidecar listening on http://127.0.0.1:8765 (config=H:\F261216R3-verify\BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\config.json, llm=True, api_base=http://127.0.0.1:18999/v1, model=mock-model)
[2026-12-18 10:12:10] session: expressions=164 dances=3 poses=1 reward_scenes=3 mini_actions=12 tools=12 content_modes=3 photo_sizes=7
[2026-12-18 10:12:11] LLM ok: actions=10 say='もう、そこばっかり触らないで…'
```

## mock 标准输出

```text
MOCK GOT /v1/chat/completions auth= Bearer test-key model= mock-model msgs= 2
```

## 最终 /state 快照

```json
{
  "emotion": {
    "valence": 0.0,
    "arousal": 0.329,
    "affection": 0.396,
    "trust": 0.4,
    "shyness": 0.301,
    "anger": 0.0,
    "pain": 0.0,
    "pleasure": 0.278,
    "fatigue": 0.0,
    "energy": 0.8
  },
  "availableExpressions": [
    "Normal",
    "Smile",
    "Blush",
    "Surprise",
    "Displeased",
    "Seductive",
    "Aroused",
    "Shy",
    "Surprised",
    "LewdWeak",
    "Lewd",
    "LewdStrong",
    "NearClimax",
    "Climax",
    "Exhausted",
    "Face_SAFE_平_十字瞳_1",
    "Face_ADULT_前戯_口閉じ_タレ目煽り1_1",
    "Face_ADULT_前戯_口閉じ_ツリ目甘え_1",
    "Face_ADULT_前戯_舌出し_目閉じ舌出し控えめ_1",
    "Face_ADULT_本番_舌出し_無口ジト目アヘ_1",
    "Face_SEXY_楽_ジト目おねだり_1",
    "Face_SAFE_平_妖しげ猫目_1",
    "Face_ADULT_前戯_舌出し_ジト目舌出し_1",
    "Face_ADULT_前戯_舌出し_ツリ目舌出し控えめ_1",
    "Face_ADULT_前戯_舌出し_目閉じ舌出し_1",
    "Face_SEXY_楽_ダークアイドル_1",
    "Face_ADULT_前戯_口閉じ_無口ツリ目キス_1",
    "Face_SEXY_楽_とろけにやけ_1",
    "Face_ADULT_前戯_口閉じ_無口ジト目キス_1",
    "Face_ADULT_本番_舌出し_ジト目アヘ控えめ_1",
    "Face_ADULT_本番_口開け_ジト目オッ_1",
    "Face_ADULT_本番_舌出し_目閉じアヘ控えめ_1",
    "Face_ADULT_前戯_舌出し_ペロリ猫目_1",
    "Face_SEXY_楽_ジトキラ_1",
    "Face_SAFE_哀_泣き笑い_1",
    "Face_ADULT_本番_口開け_ツリ目オッ_1",
    "Face_ADULT_本番_口開け_とろけおねだり_1",
    "Face_ADULT_前戯_口閉じ_キス寄せ_1",
    "Face_SAFE_哀_困り_1",
    "Face_ADULT_前戯_口閉じ_タレ目煽り2_1",
    "Face_SEXY_楽_洗脳_1",
    "Face_SAFE_喜_にっこりジト目_1",
    "Face_ADULT_前戯_口閉じ_ジト目甘え_1",
    "Face_ADULT_本番_舌出し_無口目閉じアヘ控えめ_1",
    "Face_ADULT_前戯_口閉じ_無口タレ目キス_1",
    "Face_ADULT_本番_口開け_無口ジト目オッ_1",
    "Face_SEXY_喜_キラキラ_1",
    "Face_SAFE_怒_作り笑い_1",
    "Face_SEXY_楽_メスガキ煽り_1",
    "Face_SAFE_哀_絶望_1",
    "Face_ADULT_本番_舌出し_ジト目アヘ_1",
    "Face_ADULT_前戯_舌出し_ジト目ペロリ_1",
    "Face_ADULT_本番_舌出し_無口ツリ目アヘ控えめ_1",
    "Face_ADULT_前戯_口閉じ_ツリ目煽り2_1",
    "Face_SAFE_哀_目そらし_1",
    "Face_ADULT_前戯_口閉じ_ジト目煽り2_1",
    "Face_ADULT_本番_口開け_タレ目オッ_1",
    "Face_ADULT_本番_舌出し_無口タレ目アヘ_1",
    "Face_ADULT_前戯_舌出し_ツリ目舌出し_1",
    "Face_ADULT_前戯_舌出し_上目遣い舌出し_1",
    "Face_ADULT_本番_口開け_ツリ目イッ_1",
    "Face_ADULT_前戯_舌出し_無口ジト目舌出し控えめ_1",
    "Face_ADULT_前戯_舌出し_とろけあっかんべー_1",
    "Face_ADULT_賢者_口開け_放心ハート_1",
    "Face_ADULT_前戯_口閉じ_普通目煽り2_1",
    "Face_SAFE_楽_ドヤ顔_1",
    "Face_SAFE_哀_しょんぼり_1",
    "Face_ADULT_前戯_口閉じ_ツリ目煽り1_1",
    "Face_SEXY_楽_ヴァンプ_1",
    "Face_ADULT_前戯_舌出し_タレ目ペロリ_1",
    "Face_SAFE_哀_困り顔_1",
    "Face_ADULT_本番_口開け_とろけおねだり_2",
    "Face_ADULT_本番_口開け_目閉じオッ控えめ_1",
    "Face_ADULT_前戯_舌出し_タレ目舌出しハート_1",
    "Face_ADULT_本番_口開け_ジト目イッ_1",
    "Face_SAFE_平_クール_1",
    "Face_ADULT_本番_舌出し_とろけ舌出し_1",
    "Face_ADULT_本番_口開け_普通目イッ_1",
    "Face_SAFE_哀_泣き笑い_2",
    "Face_ADULT_本番_口開け_ジト目オッ控えめ_1"
  ],
  "availableDances": [
    "dance_01",
    "dance_b3e7955b42623a648b21c3f1e77943b4_70ea40",
    "dance_f5aa2886f0816164c8cef74a902206a6_70ea40"
  ],
  "availablePoses": [
    "pose_33e1d2c1a3d4dff49974ab2c3ef65658_7cd0c24e5f60db37"
  ],
  "availableRewardScenes": [
    "reward_milltina_kijouikunekune",
    "reward_milltina_matsubakuzushi2",
    "reward_milltina_neback4"
  ],
  "availableMiniActions": [
    "BreastPressToScreen",
    "ButtPressToScreen",
    "CrotchPressToScreen",
    "KissToScreen",
    "CrotchMasturbationShow",
    "FellatioMime",
    "AnalMasturbationShow",
    "EnemaSplash",
    "HolyWaterSplash",
    "BreastPressToFace",
    "CrotchPressToFace",
    "ButtPressToFace"
  ],
  "availableTools": [
    "Whip",
    "Lotion",
    "Bukkake",
    "Bandage",
    "FixedVibe",
    "AnalVibe",
    "NippleRotor",
    "Enema",
    "MasturbationMachine",
    "Penis",
    "Fellatio",
    "AnalPenis"
  ],
  "availableContentModes": [
    "Safe",
    "Sexy",
    "Adult"
  ],
  "availablePhotoSizes": [
    "FullBody",
    "UpperBody",
    "BustUp",
    "Face",
    "Crotch",
    "Chest",
    "Butt"
  ],
  "aiMode": true,
  "llm_busy": false,
  "llm_calls": 1,
  "last_llm_error": ""
}
```

## 清理

```json
{
  "game_pid": 17752,
  "mock_pid": 20816,
  "remaining_processes": [],
  "save_restored": true,
  "save_json_sha256": "b0f07f717fed4979a59feef109038da85c57e08ccc6ee461c3b58bab97e5c7da",
  "save_backup_sha256": "b0f07f717fed4979a59feef109038da85c57e08ccc6ee461c3b58bab97e5c7da",
  "removed_files": [
    "H:\\F261216R3-verify\\BepInEx\\plugins\\DesktopHeart.AIEmotion-sidecar\\e2e_full_state.json",
    "H:\\F261216R3-verify\\BepInEx\\plugins\\DesktopHeart.AIEmotion-sidecar\\sidecar.log"
  ],
  "ports_free": {
    "8765": true,
    "18999": true
  }
}
```

## 复现

```powershell
python H:\F261216R3-rework\ai_emotion\tests\e2e_full_test.py
```
