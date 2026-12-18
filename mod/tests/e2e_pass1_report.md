# DesktopHeart AI Emotion 端到端验证报告

- 时间: 2026-12-17 23:04:10 ~ 2026-12-17 23:05:10
- 结果: **PASS**
- 游戏: `H:\F261216R3-verify\DesktopHeart_(DLsite).exe`
- 轮询时长: 53.8s / 上限 170s
- 插件 DLL SHA256: `d69ebb5b605e00711e82f41bbe517c4a28e72637f273b603857c8cdfbeab4562`
- 侧车脚本 SHA256: `707d7d3a33117061091caee2ff5e8f6413b3ecfc972d9477f721e5e0e833f58e`
- Mock 请求数: 1
- 最终 /state llm_calls: 1

## 判定项

| 判定项 | 结果 | 证据 |
|---|---|---|
| plugin_installed | PASS | DLL 已复制，SHA256=d69ebb5b605e0071… |
| sidecar_installed | PASS | emotion_server.py 已复制，SHA256=707d7d3a33117061… |
| config_written | PASS | api_base=http://127.0.0.1:18999/v1, model=mock-model, llm.min_interval_seconds=0.5, 无 BOM |
| plugin_config_selftest | PASS | SelfTestTouch=true（同时 AiMode=true, SuppressNativeLanguage=true） |
| save_restored_before_run | PASS | desktop_companion_save.json 与 .bak 哈希与 save_backup 一致 |
| harmony_patches_applied | PASS | 日志含 'Harmony patches applied' |
| selftest_emitted | PASS | 日志含 'SelfTest: Emit(part=...' |
| ai_dialogue_logged | PASS | 日志含 'DesktopHeart AI Emotion] [AI] ...' |
| ai_say_shown_true | PASS | 日志含 'AI say shown in dialogue bubble: True' |
| ai_expression_shy_true | PASS | 日志含 "AI expression 'Shy' ... => True" |
| ai_emotion_updated | PASS | 日志含 'AI emotion {...}' |
| sidecar_llm_calls_ge_1 | PASS | /state llm_calls=1 |
| mock_request_observed | PASS | mock 收到 1 次请求 |
| mock_request_auth_model_ok | PASS | Authorization=Bearer test-key, model=mock-model, /v1/chat/completions |
| sidecar_llm_ok | PASS | sidecar.log 含 'LLM ok:' |
| no_error_log_markers | PASS | 日志未出现 Update error / Harmony patch failed / tick failed / Bad reply |
| session_expressions_164 | PASS | 日志含 'Session sent, available expressions: 164' |
| ai_said_log_written | PASS | ai_said.log 非空 |
| save_restored_after_run | PASS | 清理后存档哈希与 save_backup 一致 |
| processes_stopped | PASS | 游戏、sidecar、mock 进程均已结束 |

## 关键日志摘录

```text
[Info   :DesktopHeart AI Emotion] Sidecar started pid=1408 script=H:\F261216R3-verify\BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\emotion_server.py
[Info   :DesktopHeart AI Emotion] Harmony patches applied (CharacterTouchController.Emit).
[Info   :DesktopHeart AI Emotion] AIEmotion plugin loaded. ServerUrl=http://127.0.0.1:8765 behaviour=True
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.1, "affection": 0.3, "trust": 0.4, "shyness": 0.1, "anger": 0.0, "pain": 0.0, "pleasure": 0.1, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] Found CharacterTouchController; touch events come from Harmony patch on Emit().
[Info   :DesktopHeart AI Emotion] Found CharacterExpressionController. Current=Normal
[Info   :DesktopHeart AI Emotion] Session sent, available expressions: 164, dances: 0, poses: 1
[Info   :DesktopHeart AI Emotion] SelfTest: Emit(part=Breast, gesture=Click) called.
[Info   :DesktopHeart AI Emotion] AI expression 'Aroused' 3.5s => True
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.665, "affection": 0.3, "trust": 0.4, "shyness": 0.346, "anger": 0.0, "pain": 0.0, "pleasure": 0.591, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] [AI] もう、そこばっかり触らないで…
[Info   :DesktopHeart AI Emotion] AI say shown in dialogue bubble: True
[Info   :DesktopHeart AI Emotion] AI expression 'Shy' 3.5s => True
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.623, "affection": 0.4, "trust": 0.4, "shyness": 0.474, "anger": 0.0, "pain": 0.0, "pleasure": 0.551, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.62, "affection": 0.4, "trust": 0.4, "shyness": 0.472, "anger": 0.0, "pain": 0.0, "pleasure": 0.547, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.619, "affection": 0.4, "trust": 0.4, "shyness": 0.471, "anger": 0.0, "pain": 0.0, "pleasure": 0.546, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.617, "affection": 0.4, "trust": 0.4, "shyness": 0.471, "anger": 0.0, "pain": 0.0, "pleasure": 0.545, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.616, "affection": 0.4, "trust": 0.4, "shyness": 0.47, "anger": 0.0, "pain": 0.0, "pleasure": 0.544, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.615, "affection": 0.4, "trust": 0.4, "shyness": 0.469, "anger": 0.0, "pain": 0.0, "pleasure": 0.543, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.614, "affection": 0.4, "trust": 0.4, "shyness": 0.469, "anger": 0.0, "pain": 0.0, "pleasure": 0.541, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.613, "affection": 0.4, "trust": 0.4, "shyness": 0.468, "anger": 0.0, "pain": 0.0, "pleasure": 0.54, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.611, "affection": 0.4, "trust": 0.4, "shyness": 0.467, "anger": 0.0, "pain": 0.0, "pleasure": 0.539, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.61, "affection": 0.399, "trust": 0.4, "shyness": 0.467, "anger": 0.0, "pain": 0.0, "pleasure": 0.538, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.609, "affection": 0.399, "trust": 0.4, "shyness": 0.466, "anger": 0.0, "pain": 0.0, "pleasure": 0.537, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.608, "affection": 0.399, "trust": 0.4, "shyness": 0.465, "anger": 0.0, "pain": 0.0, "pleasure": 0.536, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.607, "affection": 0.399, "trust": 0.4, "shyness": 0.465, "anger": 0.0, "pain": 0.0, "pleasure": 0.535, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.605, "affection": 0.399, "trust": 0.4, "shyness": 0.464, "anger": 0.0, "pain": 0.0, "pleasure": 0.533, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.604, "affection": 0.399, "trust": 0.4, "shyness": 0.463, "anger": 0.0, "pain": 0.0, "pleasure": 0.532, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.601, "affection": 0.399, "trust": 0.4, "shyness": 0.462, "anger": 0.0, "pain": 0.0, "pleasure": 0.53, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.6, "affection": 0.399, "trust": 0.4, "shyness": 0.461, "anger": 0.0, "pain": 0.0, "pleasure": 0.528, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.599, "affection": 0.399, "trust": 0.4, "shyness": 0.461, "anger": 0.0, "pain": 0.0, "pleasure": 0.527, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.598, "affection": 0.399, "trust": 0.4, "shyness": 0.46, "anger": 0.0, "pain": 0.0, "pleasure": 0.526, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.597, "affection": 0.399, "trust": 0.4, "shyness": 0.459, "anger": 0.0, "pain": 0.0, "pleasure": 0.525, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.595, "affection": 0.399, "trust": 0.4, "shyness": 0.459, "anger": 0.0, "pain": 0.0, "pleasure": 0.524, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.594, "affection": 0.399, "trust": 0.4, "shyness": 0.458, "anger": 0.0, "pain": 0.0, "pleasure": 0.523, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.593, "affection": 0.399, "trust": 0.4, "shyness": 0.457, "anger": 0.0, "pain": 0.0, "pleasure": 0.521, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.592, "affection": 0.399, "trust": 0.4, "shyness": 0.457, "anger": 0.0, "pain": 0.0, "pleasure": 0.52, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.591, "affection": 0.399, "trust": 0.4, "shyness": 0.456, "anger": 0.0, "pain": 0.0, "pleasure": 0.519, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.59, "affection": 0.399, "trust": 0.4, "shyness": 0.456, "anger": 0.0, "pain": 0.0, "pleasure": 0.518, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.589, "affection": 0.399, "trust": 0.4, "shyness": 0.455, "anger": 0.0, "pain": 0.0, "pleasure": 0.517, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.587, "affection": 0.399, "trust": 0.4, "shyness": 0.454, "anger": 0.0, "pain": 0.0, "pleasure": 0.516, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.586, "affection": 0.399, "trust": 0.4, "shyness": 0.454, "anger": 0.0, "pain": 0.0, "pleasure": 0.515, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.585, "affection": 0.399, "trust": 0.4, "shyness": 0.453, "anger": 0.0, "pain": 0.0, "pleasure": 0.514, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.584, "affection": 0.399, "trust": 0.4, "shyness": 0.452, "anger": 0.0, "pain": 0.0, "pleasure": 0.513, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.583, "affection": 0.399, "trust": 0.4, "shyness": 0.452, "anger": 0.0, "pain": 0.0, "pleasure": 0.512, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.582, "affection": 0.399, "trust": 0.4, "shyness": 0.451, "anger": 0.0, "pain": 0.0, "pleasure": 0.511, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.581, "affection": 0.399, "trust": 0.4, "shyness": 0.451, "anger": 0.0, "pain": 0.0, "pleasure": 0.509, "fatigue": 0.0, "energy": 0.8}
[Info   :DesktopHeart AI Emotion] AI emotion {"valence": 0.0, "arousal": 0.579, "affection": 0.399, "trust": 0.4, "shyness": 0.45, "anger": 0.0, "pain": 0.0, "pleasure": 0.508, "fatigue": 0.0, "energy": 0.8}
```

## sidecar.log 摘录

```text
[2026-12-17 23:04:21] sidecar listening on http://127.0.0.1:8765 (config=H:\F261216R3-verify\BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\config.json, llm=True, api_base=http://127.0.0.1:18999/v1, model=mock-model)
[2026-12-17 23:04:56] session: expressions=164 dances=0 poses=1
[2026-12-17 23:04:57] LLM ok: actions=3 say='もう、そこばっかり触らないで…'
```

## mock 请求摘要

```json
[
  {
    "path": "/v1/chat/completions",
    "auth": "Bearer test-key",
    "model": "mock-model",
    "message_count": 2,
    "has_system_prompt": true,
    "last_user_has_touch_events": true
  }
]
```

## 最终 /state 快照

```json
{
  "emotion": {
    "valence": 0.0,
    "arousal": 0.579,
    "affection": 0.399,
    "trust": 0.4,
    "shyness": 0.45,
    "anger": 0.0,
    "pain": 0.0,
    "pleasure": 0.508,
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
  "availableDances": [],
  "availablePoses": [
    "pose_33e1d2c1a3d4dff49974ab2c3ef65658_7cd0c24e5f60db37"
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
  "game_pid": 11952,
  "mock_pid": 17000,
  "remaining_processes": [],
  "save_restored": true,
  "save_json_sha256": "b0f07f717fed4979a59feef109038da85c57e08ccc6ee461c3b58bab97e5c7da",
  "save_backup_sha256": "b0f07f717fed4979a59feef109038da85c57e08ccc6ee461c3b58bab97e5c7da",
  "sidecar_log_copied": true,
  "bepinex_log_copied": true,
  "removed_files": [
    "H:\\F261216R3-verify\\BepInEx\\plugins\\DesktopHeart.AIEmotion-sidecar\\state_store.json",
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
python H:\F261216R3-rework\ai_emotion\tests\e2e_verify.py
```
