#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Build METHOD_INDEX.md + METHOD_INDEX_classes.csv from the REA IL2CPP evidence JSON (UTF-16).
Usage: python make_method_index.py [EVIDENCE_JSON] [OUT_DIR]
Defaults: H:\F261216R3-rework\evidence\F261216R3-il2cpp-evidence.json -> H:\F261216R3-rework\recon\decompiled
"""
import json, sys, os, csv, collections, datetime

EV = sys.argv[1] if len(sys.argv) > 1 else r"H:\F261216R3-rework\evidence\F261216R3-il2cpp-evidence.json"
OUT = sys.argv[2] if len(sys.argv) > 2 else r"H:\F261216R3-rework\recon\decompiled"
NS = "DesktopCompanionMvp"

def load():
    with open(EV, encoding="utf-16") as f:
        j = json.load(f)
    return j["data"]["normalized_result"]

def main():
    d = load()
    types, methods, fields, props = d["types"], d["methods"], d["fields"], d["properties"]
    addrs, rtypes, params = d["method_addresses"], d["return_types"], d["parameters"]
    print(f"types={len(types)} methods={len(methods)} fields={len(fields)} props={len(props)} addrs={len(addrs)}")

    # per-declaring-type field/property counts
    fcount = collections.Counter()
    for f in fields: fcount[f["declaring_type"]] += 1
    pcount = collections.Counter()
    for p in props: pcount[p["declaring_type"]] += 1

    # method -> param names (bounded to first 4)
    pcache = collections.defaultdict(list)
    for p in params:
        if len(pcache[p["method"]]) < 4:
            pcache[p["method"]].append(p["name"])

    def rva_of(mi):
        a = addrs[mi]
        return a["state"], a["rva"]

    # ---- aggregate per type ----
    info = []  # dict per type
    for ti, t in enumerate(types):
        st, mc = t["method_start"], t["method_count"]
        code = 0; rvas = []
        if mc and st >= 0:
            for mi in range(st, st + mc):
                s, r = rva_of(mi)
                if s == "code":
                    code += 1
                    if r is not None: rvas.append(r)
        full = (t["namespace"] + "." if t["namespace"] else "") + t["name"]
        info.append(dict(idx=ti, ns=t["namespace"], name=t["name"], full=full,
                         declaring_type=t["declaring_type"],
                         methods=mc, code=code, fields=fcount[ti], props=pcount[ti],
                         rvas=rvas, method_start=st))

    # ---- assembly breakdown ----
    asm_rows = []
    for im in d.get("images", []):
        s, c = im["type_start"], im["type_count"]
        if s < 0 or c <= 0: continue
        grp = info[s:s + c]
        asm_rows.append((im["name"], c, sum(g["methods"] for g in grp), sum(g["code"] for g in grp)))
    asm_rows.sort(key=lambda r: -r[1])

    # ---- DesktopCompanionMvp aggregate (namespace exact + nested types whose declaring_type is in namespace) ----
    ns_idx = {g["idx"] for g in info if g["ns"] == NS and g["declaring_type"] == -1}
    game = [g for g in info if g["idx"] in ns_idx or (g["declaring_type"] in ns_idx)]
    game_idx = {g["idx"] for g in game}
    def agg(rows):
        return (len(rows), sum(g["methods"] for g in rows), sum(g["code"] for g in rows),
                sum(g["fields"] for g in rows), sum(g["props"] for g in rows))
    tot = agg(game)
    all_code = sum(1 for a in addrs if a["state"] == "code")
    all_code_rvas = {a["rva"] for a in addrs if a["state"] == "code" and a["rva"] is not None}

    # ---- key classes (curated, exact names; resolved against DesktopCompanionMvp) ----
    KEY = {
      "Bootstrap / 核心状态机": ["DesktopCompanionBootstrap","WindowsPresentationBootstrap","DesktopCompanionRuntimeUtility","SafeTeardown",
          "DesktopCharacterStateController","CharacterEventDirector","GameSceneDirector","DesktopCompanionInstanceSuffix",
          "StartupCharacterReveal","DesktopCompanionStartupWarmup"],
      "Touch / 触摸交互": ["CharacterTouchController","CharacterClickTouchProfile","CharacterInteractionController","TouchAfterglowController",
          "CharacterBodyPartHighlightController","CharacterTickleController","CharacterClickReactionDatabase","CharacterClickReactionEntry",
          "CharacterTouchReactionMix","CharacterTouchEvent","TouchPartMix","CharacterClickEffectController","MassageInteractionBlocker"],
      "Reaction / 反应": ["CharacterReactionController","ReactionExpressionController","CharacterReactionAudioController","CharacterReactionDatabase",
          "CharacterReactionDefinition","ReactionExpressionDatabase","ReactionExpressionAssignment","ReactionMonologueController",
          "ActivityReactionTable","CharacterReactionAssetDatabase","ReactionExpressionIdEntry","ReactionAnimationIdEntry"],
      "Expression / 表情": ["CharacterExpressionController","CharacterExpressionDatabase","CharacterExpressionDefinition","CharacterExpressionLegacyIds",
          "FaceRednessPolicy","CharacterExpressionType","CharacterExpressionCategory","IntimateExpressionProfile","IntimateExpressionPreset","ReactionToneTable"],
      "LipSync / 口型": ["AudioLipSyncController","AudioLipSyncPcmAnalyzer","AudioLipSyncWasapiCapture","AudioLipSyncFileSource","CharacterLipSyncController",
          "AvatarMicLipSync","AudioLipSyncVocalModel","AudioLipSyncEmotionProfile","AudioLipSyncCueRecorder","AudioLipSyncCueSaveData",
          "AudioLipSyncMath","AudioLipSyncBlendShapeBinding","AudioLipSyncPanels","AudioLipSyncRuntimeState"],
      "Gaze / 视线": ["CharacterGazeController","MouseLookAtController","GazeMode","CharacterClickTouchProfile"],
      "Mode / 模式切换": ["DesktopCompanionModeController","DesktopCompanionContentMode","AvatarModeController","BongoModeController","ViewingModeController",
          "WindowModeController","CharacterPlacementModeController","DesktopCharacterMode","ModeToolPalette","DesktopCompanionMuteMode",
          "AmaeModeCatalog","AmaeModeStage","FeatureStageTakeover","ViewingPresetSaveData"],
      "FeatureUI / 主界面": ["DesktopCompanionFeatureUIController","DesktopCompanionUIController","DesktopCompanionUITheme","DesktopCompanionUiSkin",
          "FeatureHelpPanel","ModeToolPalette","AffectionHoverUIController","DesktopCompanionUiAction","DesktopCompanionUIAudioController",
          "DesktopCompanionDialogPlacement","DesktopCompanionLoadingScreen","EvoUiRoot","EvoMainMenuPanel","EvoSettingsPanel","EvoPanelBase"],
      "Reward / 奖励演出": ["RewardSceneController","RewardSceneDefinition","RewardSceneDatabase","RewardLoopController","RewardResultPanel",
          "RewardVoiceController","RewardScenePlaybackState","RewardSensitivityMeterController","RewardSensitivityConfig","RewardSensitivitySourceRegistry",
          "TreasureChestOpeningController","DesktopCompanionTreasureController","DesktopCompanionRewardCatalog","DesktopCompanionRewardCatalogEntry","LevelUpRewardController"],
      "Conversation / 对话与 AI": ["ConversationController","ConversationDatabase","ConversationDefinition","ConversationTsvLoader","ConversationChoiceDefinition",
          "ConversationReactionController","ConversationReactionDatabase","ConversationReactionSpeaker","DialogueView","AutoConversationScheduler",
          "CompanionVoiceLine","VoiceArbiter","IntimateVoiceManager","VoiceText","RecordedVoiceLibrary"],
      "Affection / 好感度": ["AffectionLevelController","AffectionHoverUIController","AffectionMilestones","AffectionMilestone","AffectionPanelFollowSolver",
          "AffectionPanelFollowState","AffectionPanelFollowSolver","AffectionBigGainSfx","LifeAffectionRewardSaveData"],
      "Avatar / 角色与换装": ["AvatarModeController","AvatarBodyRetargeter","AvatarPoseEstimator","AvatarPoseGame","AvatarSelfTouch","AvatarFollowTuning",
          "AvatarVoiceChanger","AvatarVoicePitchShifter","AvatarGpuCropper","AvatarRestPose","AvatarAffine2","OutfitSetController","OutfitDatabase",
          "CostumeController","CostumeDatabase","BodyShapeController","SkinColorController","HairStyleController","EyeColorController","PantyController",
          "CharacterRotationController","CharacterWindowSitController"],
      "Webcam / 摄像头与视频": ["CameraShot","CameraShotSpec","PhotoShotCamera","PhotoShotFraming","PhotoModeController","PhotoMemoryCapturer",
          "JpegFrameCodec","Mp4ClipWriter","ClipCaptureManager","ClipAudioRecorder","DesktopFrameGrabber","ClipRecordingSession","ClipReplayController"],
      "Admin / 调试与管理": ["DesktopCompanionCheats","DesktopCompanionDebugDialog","BugReportSender","BugReportDialog","BugReportSnapshot","BugReportLogFilter",
          "GameModeDiagnosticsLog","ErrorLogFile","ErrorLogRetention","DesktopCompanionEventHistoryEntry","FrameRateProbe","FrameStallWatchdog"],
      "ContentPack / 内容包与授权": ["ContentPackDefinition","ContentPackCatalog","ContentPackFilter`1","IContentPackMember","ContentEntitlementController",
          "ContentEntitlement","IContentEntitlementService","LocalContentEntitlementService","BaseGameEntitlementService","AllContentEntitlementService",
          "TrialFeatureGate","TrialContentWhitelist","TrialEditionSimulation","AllAgesEditionSimulation","AllAgesCoverageGuard"],
      "Save / 存档与设置": ["DesktopCompanionSaveManager","DesktopCompanionSaveData","DesktopCompanionPersistenceCoordinator","DesktopCompanionSettings",
          "DesktopCompanionUserSettingsData","FavoriteAppearanceController","FavoriteAppearanceSaveData","CharacterTransformPersistence","ScheduleController",
          "MemoryExchange","DesktopCompanionCrashRecovery"],
      "Input / 输入与快捷键": ["ShortcutKeyController","MouseGestureController","MouseGestureActionDispatcher","MouseGestureRecognizer","MouseGestureActionCatalog",
          "GlobalKeyStrokeHook","DesktopInputActivityTracker","InputSystemPointerSync","BossKeyMode","BossKeyScreenBlanker","EmergencyEscapeHatch"],
      "Show / 演出与舞蹈": ["ShowDirector","WatchDirector","WatchStateEstimator","DanceController","PoseController","ShowTemplateCatalog","ShowTemplateRunner",
          "ShowBuildContext","ShowSequence","ShowStep","DanceDatabase","PoseDatabase","ViewingModeDatabase","AutomaticEventDefinition","AutomaticEventTimeline",
          "AutoMasturbationController","MiniActionController","MiniActionCatalog","ThrowGameController","BongoFeature"],
      "DesktopIntegration / 桌面集成": ["DesktopCompanionMonitors","WindowModeController","BackgroundProtector","DesktopResizeCursor","DesktopCompanionFrameRateLimit",
          "FullScreenStateProbe","WindowsAutoStart","DesktopTrayIcon","DesktopWorkAreaProvider","DesktopCompanionDisplaySync","WatchForegroundProbe"],
    }
    by_name = collections.defaultdict(list)
    for g in game: by_name[g["name"]].append(g)
    # global lookup for classes outside the namespace (e.g. ChatCompletionsRequest lives in another asm)
    by_name_all = collections.defaultdict(list)
    for g in info: by_name_all[g["name"]].append(g)

    def method_rows(g, limit=6, only_named=True):
        rows = []
        st, mc = g["method_start"], g["methods"]
        if mc and st >= 0:
            for mi in range(st, st + mc):
                m = methods[mi]; a = addrs[mi]
                if only_named and (m["name"].startswith("<") or m["name"] in (".ctor", ".cctor")): continue
                if a["state"] != "code": continue
                rt = rtypes[mi]["name"] if mi < len(rtypes) else "?"
                ps = ", ".join(pcache.get(mi, []))
                rows.append((m["name"], rt, ps, a["rva"]))
                if len(rows) >= limit: break
        return rows

    def cls_cell(g, limit=4):
        rows = method_rows(g, limit)
        if rows:
            rep = "; ".join(f"`{n}({ps})` @ {r}" if ps else f"`{n}()` @ {r}" for n, rt, ps, r in rows)
        else:
            rep = "(仅无体/构造/编译器生成)"
        return f"`{g['name']}` — 方法 {g['methods']} (有代码 {g['code']})，字段 {g['fields']}，属性 {g['props']}；代表：{rep}"

    lines = []
    A = lines.append
    A("# METHOD_INDEX — DesktopHeart 全量脚本层方法索引")
    A("")
    A(f"生成时间：{datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}　｜　数据源：[evidence JSON](<{EV}>)（UTF-16，REA `inspect_il2cpp_metadata`，metadata v31.1）")
    A("")
    A("> 口径：`方法` = 元数据 method 行数（含 .ctor/.cctor、编译器生成、getter/setter 与嵌套类型）；`有代码` = 二进制 methodPointers 槽位非零（state=code）且给出 RVA；RVA 为相对 GameAssembly.dll 的虚拟地址。`DesktopCompanionMvp` 统计含该命名空间下嵌套类型。")
    A("")
    A("## 1. 总量")
    A("")
    A("| 项 | 数值 |")
    A("|---|---|")
    A(f"| 类型 (type defs) | {len(types):,} |")
    A(f"| 方法 (method defs) | {len(methods):,} |")
    A(f"| 字段 | {len(fields):,} |")
    A(f"| 属性 | {len(props):,} |")
    A(f"| 事件 | {len(d.get('events', [])):,} |")
    A(f"| 参数 | {len(params):,} |")
    A(f"| 方法地址：code / no-body | {all_code:,} / {len(addrs)-all_code:,} |")
    A(f"| 去重 code RVA | {len(all_code_rvas):,} |")
    top_cnt = sum(1 for g in game if g["declaring_type"] == -1)
    nest_cnt = len(game) - top_cnt
    A(f"| DesktopCompanionMvp 类型（顶层命名空间类 {top_cnt} + 嵌套类型 {nest_cnt}） | {tot[0]:,} |")
    A(f"| DesktopCompanionMvp 方法（有代码） | {tot[1]:,}（{tot[2]:,}） |")
    A(f"| DesktopCompanionMvp 字段 / 属性 | {tot[3]:,} / {tot[4]:,} |")
    A("")
    A("### 程序集（按类型数前 15）")
    A("")
    A("| 程序集 | 类型 | 方法 | 有代码方法 |")
    A("|---|---:|---:|---:|")
    for n, c, m, code in asm_rows[:15]:
        A(f"| {n} | {c:,} | {m:,} | {code:,} |")
    A("")
    A("`Assembly-CSharp.dll` 是游戏自有脚本程序集（2370 类型），其余为 Unity/第三方运行库（mscorlib、System.*、UnityEngine.*、Newtonsoft.Json、MagicaCloth2、Unity.InferenceEngine 等）。")
    A("")
    A("## 2. 关键系统索引（DesktopCompanionMvp）")
    A("")
    A("| 系统 | 命中类 | 方法合计 (有代码) | 字段 | 属性 |")
    A("|---|---:|---:|---:|---:|")
    sys_lines = {}
    covered = set()
    for sysname, names in KEY.items():
        rows = []
        for nm in names:
            for g in by_name.get(nm, []):
                if g["idx"] in {x["idx"] for x in rows}: continue
                rows.append(g)
        for g in rows: covered.add(g["idx"])
        sm = sum(g["methods"] for g in rows); sc = sum(g["code"] for g in rows)
        sf = sum(g["fields"] for g in rows)
        A(f"| {sysname} | {len(rows)} | {sm:,} ({sc:,}) | {sf:,} | {sum(g['props'] for g in rows):,} |")
        sys_lines[sysname] = rows
    A("")
    A("## 3. 分系统类清单（方法数 / 有代码数 / 字段 / 代表 RVA）")
    A("")
    for sysname, rows in sys_lines.items():
        A(f"### {sysname}")
        A("")
        if not rows:
            A("（该命名空间无命中；见下方“其他命名空间”候选）")
            A("")
            continue
        # sort by code methods desc
        for g in sorted(rows, key=lambda x: (-x["code"], -x["methods"], x["name"]))[:22]:
            A(f"- {cls_cell(g)}")
        if len(rows) > 22:
            A(f"- …其余 {len(rows)-22} 个同类见 `METHOD_INDEX_classes.csv`")
        A("")

    # non-namespace classes referenced in conversation/AI (ChatCompletionsRequest etc.)
    A("## 4. 其他程序集中的相关候选（按名称匹配）")
    A("")
    extra_pat = ("ChatCompletions", "ChatCompletion", "OpenAI", "LLM", "ChatRequest", "RewardScene", "WebCam", "Webcam")
    found = [g for g in info if any(p.lower() in g["name"].lower() for p in extra_pat) and g["ns"] != NS]
    found.sort(key=lambda x: -x["code"])
    if found:
        for g in found[:40]:
            A(f"- `{g['ns']}.{g['name']}` — 方法 {g['methods']} (有代码 {g['code']})，字段 {g['fields']}；代表：{'; '.join(f'`{n}` @ {r}' for n, rt, ps, r in method_rows(g, 3))}")
    else:
        A("（无命中）")
    A("")

    # biggest classes overall in namespace
    A("## 5. 规模最大的 40 个类（按有代码方法数）")
    A("")
    A("| 类 | 方法 | 有代码 | 字段 | 属性 | 前 3 个 RVA |")
    A("|---|---:|---:|---:|---:|---|")
    for g in sorted(game, key=lambda x: (-x["code"], -x["methods"]))[:40]:
        A(f"| `{g['name']}` | {g['methods']} | {g['code']} | {g['fields']} | {g['props']} | {', '.join(g['rvas'][:3])} |")
    A("")

    A("## 6. 从零重写脚本层的模块清单与工作量提示")
    A("")
    A("重写顺序建议（每项包含：数据定义/加载、运行时控制器、UI 绑定、持久化；数字为 DesktopCompanionMvp 中该类方法量级，供排期参考，不等于原代码行数）：")
    A("")
    modules = [
      ("M0 核心骨架", "启动/单实例/主线程泵、模式状态机、事件总线、设置与存档读写、对象注册表。", "`DesktopCompanionBootstrap`、`WindowsPresentationBootstrap`、`DesktopCompanionModeController`、`DesktopCompanionSaveManager`、`DesktopCompanionPersistenceCoordinator`、`SafeTeardown`", "2–4 人周"),
      ("M1 输入与窗口", "全局键鼠钩子、鼠标手势识别、快捷键表、窗口/置顶/鼠标穿透/多显示器、Win32 窗口枚举。", "`ShortcutKeyController`、`MouseGestureController`、`MouseGestureRecognizer`、`GlobalKeyStrokeHook`、`WindowModeController`、`DesktopCompanionMonitors`", "2–3 人周"),
      ("M2 角色呈现", "换装/体型/肤色/发型/瞳孔、表情混合形状、视线、二级运动、姿态与动画状态机。", "`CharacterExpressionController`、`CharacterGazeController`、`AvatarModeController`、`OutfitSetController`、`PoseController`、`CharacterRotationController`", "4–6 人周"),
      ("M3 触摸与反应", "点击/拖拽命中、身体部位路由、触摸配置与节流、反应选择/动画/语音/字幕、亲密度累加。", "`CharacterReactionController`、`CharacterTouchController`、`ReactionExpressionController`、`CharacterClickReactionDatabase`、`AffectionLevelController`", "3–5 人周"),
      ("M4 口型与语音", "WASAPI 回环/麦克风采集、PCM 分析、元音→BlendShape、语音仲裁与语音库、录音回放。", "`AudioLipSyncController`、`AudioLipSyncPcmAnalyzer`、`AudioLipSyncWasapiCapture`、`CharacterLipSyncController`、`VoiceArbiter`", "2–3 人周"),
      ("M5 对话与 AI", "对话定义/TSV 加载、自动对话调度、外部 Chat Completions 请求/解析、情绪标签驱动表情与触摸倾向。", "`ConversationController`、`AutoConversationScheduler`、`ConversationTsvLoader`、`ConversationReactionController`、`ChatCompletionsRequest`（重建等价物见 ai_emotion）", "2–4 人周"),
      ("M6 主界面 FeatureUI", "981 个按钮/面板/页签的绑定表、主题、提示、帮助、本地化、悬停好感显示。", "`DesktopCompanionFeatureUIController`、`DesktopCompanionUIController`、`DesktopCompanionUITheme`、`FeatureHelpPanel`、`EvoUiRoot`", "5–8 人周"),
      ("M7 奖励/宝物/小游戏", "奖励场景定义与播放、宝箱开箱、敏感度计、迷你动作、抛掷/小事(event)调度。", "`RewardSceneController`、`RewardSceneDatabase`、`TreasureChestOpeningController`、`MiniActionController`、`AutomaticEventTimeline`、`ThrowGameController`", "3–5 人周"),
      ("M8 演出与舞蹈", "ShowTemplate/舞种目录、编舞步进、镜头、灯光、服装切换与脚本时间线。", "`ShowDirector`、`ShowTemplateCatalog`、`DanceController`、`WatchDirector`、`DanceDatabase`", "3–4 人周"),
      ("M9 内容包/授权/试玩", "内容包定义与筛选、entitlement 服务、试玩门控、全年龄覆盖守卫。", "`ContentPackCatalog`、`ContentPackDefinition`、`ContentEntitlementController`、`TrialFeatureGate`、`AllAgesCoverageGuard`", "1–2 人周"),
      ("M10 存档/设置/诊断", "存档结构（数十个 SaveData 记录类型）、设置面板、崩溃恢复、日志与错误上报、帧率/负载探针。", "`DesktopCompanionSaveData`、`DesktopCompanionSettings`、`DesktopCompanionCrashRecovery`、`BugReportSender`、`FrameRateProbe`", "2–3 人周"),
    ]
    A("| 模块 | 范围 | 代表类 | 粗估 |")
    A("|---|---|---|---|")
    for m in modules: A(f"| {m[0]} | {m[1]} | {m[2]} | {m[3]} |")
    A("")
    A("合计约 **27–47 人周**（单人 6–11 个月）才能得到接近行为等价的重写；若只重建“触摸→反应→口型→情绪→好感”主干（M0/M1/M2/M3/M4 子集），约 8–12 人周。数据表（EmotionEngine、TouchRouter、TakeoverPolicy、ChatCompletionsRequest）已在 `ai_emotion/reconstructed/` 有 C# 等价物，可直接并入 M5。")
    A("")
    A("## 7. 产物与限制")
    A("")
    A("- 全量类表（含类型索引、命名空间、方法/有代码/字段/属性数、代表性 RVA、方法起始下标）：`METHOD_INDEX_classes.csv`。")
    A("- 全量签名：`H:\\F261216R3-rework\\metadata\\dump_skeleton.cs`（16,612 类型 / 93,267 字段 / 144,127 方法签名+RVA）；Il2CppDumper 新产物 `recon\\decompiled\\il2cppdumper\\dump.cs`（27.9MB，含字段偏移与签名）与 `DummyDll\\`。")
    A("- Cpp2IL 产出 dummy DLL/IL 恢复/ISIL 原始反汇编，见 `recon\\tools\\decompile\\ghidra_batch_howto.md` 与 `recon\\DECOMPILE_REPORT.md`；本索引的地位是“方法与 RVA 的权威地图”，方法体语义需查 ISIL/反编译或保留的 ai_emotion 等价物。")

    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "METHOD_INDEX.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

    # ---- CSV all types ----
    with open(os.path.join(OUT, "METHOD_INDEX_classes.csv"), "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(["type_index", "namespace", "name", "is_desktop_companion_mvp", "method_start", "methods", "code_methods", "fields", "properties", "first_code_rvas"])
        for g in info:
            w.writerow([g["idx"], g["ns"], g["name"], 1 if g["idx"] in game_idx else 0, g["method_start"], g["methods"], g["code"], g["fields"], g["props"], " ".join(g["rvas"][:8])])
    # stats json for report
    with open(os.path.join(OUT, "METHOD_INDEX_stats.json"), "w", encoding="utf-8") as f:
        json.dump(dict(types=len(types), methods=len(methods), fields=len(fields), properties=len(props),
                       code_methods=all_code, no_body=len(addrs)-all_code, unique_code_rvas=len(all_code_rvas),
                       dcmvp_types=tot[0], dcmvp_methods=tot[1], dcmvp_code=tot[2], dcmvp_fields=tot[3], dcmvp_props=tot[4],
                       assemblies=[dict(name=n, types=c, methods=m, code=code) for n, c, m, code in asm_rows],
                       systems={k: [dict(name=g["name"], methods=g["methods"], code=g["code"], fields=g["fields"], props=g["props"], rvas=g["rvas"][:10]) for g in v] for k, v in sys_lines.items()}),
                      f, ensure_ascii=False, indent=1)
    print("written", os.path.join(OUT, "METHOD_INDEX.md"), os.path.join(OUT, "METHOD_INDEX_classes.csv"))
    print("dcmvp:", tot, "code/no-body:", all_code, len(addrs)-all_code)

if __name__ == "__main__":
    main()
