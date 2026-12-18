using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.IO;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using DesktopCompanionMvp;
using Il2CppInterop.Runtime;
using Il2CppInterop.Runtime.InteropTypes;
using UnityEngine;

namespace DesktopHeartAI
{
    public class TouchEventDto
    {
        public string part { get; set; }
        public string gesture { get; set; }
        public float held { get; set; }
        public float travel { get; set; }
        public int clicks { get; set; }
        public float t { get; set; }
    }

    public class AIEmotionBehaviour : MonoBehaviour
    {
        public AIEmotionBehaviour(IntPtr ptr) : base(ptr) { }

        private static readonly ConcurrentQueue<TouchEventDto> gameEvents = new ConcurrentQueue<TouchEventDto>();

        /// <summary>Set while our own AI text is being shown so the suppression patches allow it.</summary>
        public static bool AllowAiDialogue;

        private readonly object evLock = new object();
        private readonly List<TouchEventDto> pendingEvents = new List<TouchEventDto>();
        private readonly ConcurrentQueue<string> replies = new ConcurrentQueue<string>();

        private HttpClient http;
        private CharacterTouchController touch;
        private CharacterExpressionController expr;
        private AffectionLevelController affection;
        private DesktopCompanionPresentationController presentation;
        private DanceController dance;
        private PoseController pose;
        private RewardSceneController rewardSceneController;
        private DesktopCompanionModeController modeController;
        private string pendingRewardSceneId;
        private float pendingRewardUntil;
        private float pendingRewardRetryAt;
        private float skipModeActionsUntil;
        private MiniActionController miniActionController;
        private MouseGestureActionDispatcher gestureDispatcher;
        private bool touchLogged;
        private bool exprLogged;
        private bool affectionLogged;
        private bool danceLogged;
        private bool poseLogged;
        private bool rewardSceneLogged;
        private bool miniActionLogged;
        private bool gestureLogged;

        private float tickTimer;
        private float resolveTimer;
        private bool inFlight;
        private bool sessionSent;
        private string lastEmotionJson = "";
        private float lastEmotionLogAt;
        private string saidLogPath;

        private const string PriorityOwner = "ai";
        private static readonly string[] ToolNames =
        {
            "Whip", "Lotion", "Bukkake", "Bandage",
            "FixedVibe", "AnalVibe", "NippleRotor", "Enema",
            "MasturbationMachine", "Penis", "Fellatio", "AnalPenis"
        };
        private bool hasPriority;
        private float priorityUntil;
        private bool loggedAlive;
        private int resolveLogCount;
        private int tickErrorLogCount;

        /// <summary>Called by the Harmony prefix on CharacterTouchController.Emit (main thread).</summary>
        public static void OnGameTouch(string part, string gesture, float held, float travel, int clicks)
        {
            try
            {
                gameEvents.Enqueue(new TouchEventDto
                {
                    part = part,
                    gesture = gesture,
                    held = held,
                    travel = travel,
                    clicks = clicks,
                    t = Time.realtimeSinceStartup
                });
                while (gameEvents.Count > 300)
                    gameEvents.TryDequeue(out _);
            }
            catch { }
        }

        private void DrainGameEvents()
        {
            TouchEventDto dto;
            while (gameEvents.TryDequeue(out dto))
            {
                lock (evLock)
                {
                    pendingEvents.Add(dto);
                    if (pendingEvents.Count > 300)
                        pendingEvents.RemoveAt(0);
                }
            }
        }

        private void Update()
        {
            try
            {
                if (Plugin.CfgEnabled.Value && Plugin.CfgToggleHotkey.Value)
                {
                    try
                    {
                        var kb = UnityEngine.InputSystem.Keyboard.current;
                        if (kb != null && kb.f9Key.wasPressedThisFrame)
                        {
                            Plugin.CfgAiMode.Value = !Plugin.CfgAiMode.Value;
                            Plugin.LogInstance.LogInfo("AiMode toggled -> " + Plugin.CfgAiMode.Value);
                        }
                        if (kb != null && kb.f10Key.wasPressedThisFrame)
                            DoPanicReset();
                    }
                    catch { }
                }
                if (!Plugin.CfgEnabled.Value)
                    return;
                if (!loggedAlive)
                {
                    loggedAlive = true;
                    Plugin.LogInstance.LogInfo("AIEmotion Update loop is running.");
                }
                if (http == null)
                {
                    http = new HttpClient { Timeout = TimeSpan.FromSeconds(5) };
                    saidLogPath = Path.Combine(Path.GetDirectoryName(typeof(Plugin).Assembly.Location), "ai_said.log");
                }

                DrainGameEvents();
                DrainReplies();

                if (!string.IsNullOrEmpty(pendingRewardSceneId) && Time.realtimeSinceStartup >= pendingRewardRetryAt)
                {
                    if (Time.realtimeSinceStartup > pendingRewardUntil)
                    {
                        Plugin.LogInstance.LogWarning("AI reward_scene '" + pendingRewardSceneId + "' retries expired.");
                        pendingRewardSceneId = null;
                    }
                    else
                    {
                        pendingRewardRetryAt = Time.realtimeSinceStartup + 0.7f;
                        string rid = pendingRewardSceneId;
                        try { if (modeController != null) modeController.ForceNormal(); } catch { }
                        bool rok = rewardSceneController != null && rewardSceneController.Play(rid, true, 0L, false, "ai", false);
                        Plugin.LogInstance.LogInfo("AI reward_scene retry '" + rid + "' => " + rok);
                        if (rok) pendingRewardSceneId = null;
                    }
                }

                if (hasPriority && Time.realtimeSinceStartup >= priorityUntil)
                {
                    hasPriority = false;
                    try { if (expr != null) expr.ClearPriorityExpression(PriorityOwner); } catch { }
                }

                resolveTimer -= Time.unscaledDeltaTime;
                if (resolveTimer <= 0f)
                {
                    resolveTimer = 1f;
                    ResolveRefs();
                    SendSessionOnce();
                    MaybeSelfTest();
                }

                tickTimer -= Time.unscaledDeltaTime;
                if (tickTimer > 0f)
                    return;
                tickTimer = Math.Max(0.02f, Plugin.CfgTickIntervalMs.Value / 1000f);
                if (inFlight)
                    return;
                SendTick();
            }
            catch (Exception e)
            {
                try { Plugin.LogInstance.LogWarning("Update error: " + e.Message); } catch { }
            }
        }

        private static T FindComp<T>() where T : Il2CppObjectBase
        {
            var arr = UnityEngine.Object.FindObjectsOfType(Il2CppType.Of<T>());
            if (arr != null)
            {
                for (int i = 0; i < arr.Length; i++)
                {
                    var o = arr[i];
                    if (o == null)
                        continue;
                    var t = o.TryCast<T>();
                    if (t != null)
                        return t;
                }
            }
            var all = Resources.FindObjectsOfTypeAll(Il2CppType.Of<T>());
            if (all != null)
            {
                for (int i = 0; i < all.Length; i++)
                {
                    var o = all[i];
                    if (o == null)
                        continue;
                    var t = o.TryCast<T>();
                    if (t != null)
                        return t;
                }
            }
            return null;
        }

        private void ResolveRefs()
        {
            try
            {
                if (touch == null)
                    touch = FindComp<CharacterTouchController>();
                if (expr == null)
                    expr = FindComp<CharacterExpressionController>();
                if (affection == null)
                    affection = FindComp<AffectionLevelController>();
                if (presentation == null)
                    presentation = FindComp<DesktopCompanionPresentationController>();
                if (dance == null)
                    dance = FindComp<DanceController>();
                if (pose == null)
                    pose = FindComp<PoseController>();
                if (rewardSceneController == null)
                    rewardSceneController = FindComp<RewardSceneController>();
                if (miniActionController == null)
                    miniActionController = FindComp<MiniActionController>();
                if (gestureDispatcher == null)
                    gestureDispatcher = FindComp<MouseGestureActionDispatcher>();
                if (modeController == null)
                    modeController = FindComp<DesktopCompanionModeController>();

                if (touch != null && !touchLogged)
                {
                    touchLogged = true;
                    Plugin.LogInstance.LogInfo("Found CharacterTouchController; touch events come from Harmony patch on Emit().");
                }
                if (expr != null && !exprLogged)
                {
                    exprLogged = true;
                    Plugin.LogInstance.LogInfo("Found CharacterExpressionController. Current=" + (expr.CurrentExpressionId ?? "<null>"));
                }
                if (affection != null && !affectionLogged)
                {
                    affectionLogged = true;
                    Plugin.LogInstance.LogInfo("Found AffectionLevelController. Level=" + affection.CurrentLevel + " Points=" + affection.CurrentPoints);
                }
                if (dance != null && !danceLogged)
                {
                    danceLogged = true;
                    Plugin.LogInstance.LogInfo("Found DanceController.");
                }
                if (pose != null && !poseLogged)
                {
                    poseLogged = true;
                    Plugin.LogInstance.LogInfo("Found PoseController.");
                }
                if (rewardSceneController != null && !rewardSceneLogged)
                {
                    rewardSceneLogged = true;
                    Plugin.LogInstance.LogInfo("Found RewardSceneController.");
                }
                if (miniActionController != null && !miniActionLogged)
                {
                    miniActionLogged = true;
                    Plugin.LogInstance.LogInfo("Found MiniActionController.");
                }
                if (gestureDispatcher != null && !gestureLogged)
                {
                    gestureLogged = true;
                    Plugin.LogInstance.LogInfo("Found MouseGestureActionDispatcher.");
                }

                if (resolveLogCount < 8 && (touch == null || expr == null))
                {
                    resolveLogCount++;
                    Plugin.LogInstance.LogInfo("Waiting for scene components (touch=" + (touch != null) + ", expr=" + (expr != null) + ")");
                }
            }
            catch (Exception e)
            {
                Plugin.LogInstance.LogWarning("ResolveRefs error: " + e.Message);
            }
        }

        private bool selfTestTried;

        private void MaybeSelfTest()
        {
            if (!Plugin.CfgSelfTestTouch.Value || selfTestTried || touch == null || !sessionSent)
                return;
            selfTestTried = true;
            try
            {
                CharacterBodyPart target = null;
                var arr = UnityEngine.Object.FindObjectsOfType(Il2CppType.Of<CharacterBodyPart>());
                if (arr != null)
                {
                    for (int i = 0; i < arr.Length; i++)
                    {
                        var o = arr[i];
                        if (o == null) continue;
                        var c = o.TryCast<CharacterBodyPart>();
                        if (c == null) continue;
                        if (target == null) target = c;
                        if (c.BodyPart == CharacterBodyPartType.Head) { target = c; break; }
                    }
                }
                if (target == null)
                {
                    Plugin.LogInstance.LogWarning("SelfTest: no CharacterBodyPart found in scene.");
                    return;
                }
                var partEnum = target.BodyPart;
                touch.Emit(target, CharacterTouchGesture.Click, new Vector2(0f, 0f), 0.6f, 12f, 1);
                Plugin.LogInstance.LogInfo("SelfTest: Emit(part=" + partEnum + ", gesture=Click) called.");
            }
            catch (Exception e)
            {
                Plugin.LogInstance.LogWarning("SelfTest error: " + e.Message);
            }
        }

        private static List<string> FilterPrefix(List<string> ids, string prefix)
        {
            var res = new List<string>();
            if (ids == null)
                return res;
            foreach (var id in ids)
            {
                if (!string.IsNullOrEmpty(id) && id.StartsWith(prefix, StringComparison.OrdinalIgnoreCase) && !res.Contains(id))
                    res.Add(id);
            }
            return res;
        }

        private static List<string> MergeUnique(List<string> a, List<string> b)
        {
            var res = new List<string>();
            foreach (var id in a) if (!string.IsNullOrEmpty(id) && !res.Contains(id)) res.Add(id);
            foreach (var id in b) if (!string.IsNullOrEmpty(id) && !res.Contains(id)) res.Add(id);
            return res;
        }

        private static List<string> ReadUnlockedIds(string fieldName, string label)
        {
            var ids = new List<string>();
            try
            {
                string path = SaveJsonPath();
                if (!File.Exists(path))
                {
                    Plugin.LogInstance.LogWarning("Read " + label + " failed: save file not found at " + path + "; sending empty list.");
                    return ids;
                }
                string json = File.ReadAllText(path, Encoding.UTF8);
                using var doc = JsonDocument.Parse(json);
                var root = doc.RootElement;
                if (root.ValueKind == JsonValueKind.Object
                    && root.TryGetProperty(fieldName, out var arr)
                    && arr.ValueKind == JsonValueKind.Array)
                {
                    foreach (var el in arr.EnumerateArray())
                    {
                        if (el.ValueKind != JsonValueKind.String)
                            continue;
                        string s = el.GetString();
                        if (!string.IsNullOrEmpty(s))
                            ids.Add(s);
                    }
                }
            }
            catch (Exception e)
            {
                Plugin.LogInstance.LogWarning("Read " + label + " from save failed: " + e.Message + "; sending empty list.");
                ids.Clear();
            }
            return ids;
        }

        private static List<string> EnumNames(Type enumType)
        {
            var names = new List<string>();
            var all = Enum.GetNames(enumType);
            if (all == null)
                return names;
            foreach (var name in all)
            {
                if (!string.IsNullOrEmpty(name) && name != "value__")
                    names.Add(name);
            }
            return names;
        }

        private static string SaveJsonPath()
        {
            return Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
                "AppData", "LocalLow", "PinkPenguin", "DesktopHeart_(DLsite)", "desktop_companion_save.json");
        }

        private void SendSessionOnce()
        {
            if (sessionSent || expr == null)
                return;
            sessionSent = true;
            try
            {
                var ids = new List<string>();
                try
                {
                    var db = expr.Database;
                    if (db != null)
                    {
                        var all = db.expressions;
                        if (all != null)
                        {
                            int n = all.Count;
                            for (int i = 0; i < n; i++)
                            {
                                var d = all[i];
                                if (d == null)
                                    continue;
                                var id = d.ExpressionId;
                                if (!string.IsNullOrEmpty(id))
                                    ids.Add(id);
                            }
                        }
                    }
                }
                catch (Exception e) { Plugin.LogInstance.LogWarning("List expressions failed: " + e.Message); }

                var itemIds = ReadUnlockedIds("unlockedItemIds", "unlockedItemIds");
                var rawDanceIds = ReadUnlockedIds("unlockedDanceIds", "availableDances");
                var rawPoseIds = ReadUnlockedIds("unlockedPoseIds", "availablePoses");
                var rawRewardIds = ReadUnlockedIds("unlockedRewardSceneIds", "availableRewardScenes");
                var danceIds = MergeUnique(FilterPrefix(itemIds, "dance_"), rawDanceIds);
                var poseIds = MergeUnique(FilterPrefix(itemIds, "pose_"), rawPoseIds);
                // True reward-scene unlock state is decided by RewardSceneController.IsUnlocked (catalog/item ids),
                // not by the legacy unlockedRewardSceneIds list. Keep only scenes the game currently accepts.
                var candidates = MergeUnique(FilterPrefix(itemIds, "reward_"), rawRewardIds);
                var rewardSceneIds = new List<string>();
                foreach (var rid in candidates)
                {
                    try
                    {
                        if (rewardSceneController != null)
                        {
                            if (rewardSceneController.IsUnlocked(rid))
                                rewardSceneIds.Add(rid);
                        }
                        else if (FilterPrefix(itemIds, "reward_").Contains(rid))
                        {
                            rewardSceneIds.Add(rid);
                        }
                    }
                    catch { }
                }
                if (rewardSceneIds.Count == 0 && FilterPrefix(itemIds, "reward_").Count > 0)
                    rewardSceneIds = FilterPrefix(itemIds, "reward_");
                var miniActionNames = EnumNames(typeof(MiniActionKind));
                var toolNames = new List<string>(ToolNames);
                var contentModes = EnumNames(typeof(ContentMode));
                var photoSizes = EnumNames(typeof(PhotoShotSize));

                var payload = new Dictionary<string, object>
                {
                    ["availableExpressions"] = ids,
                    ["currentExpression"] = expr.CurrentExpressionId ?? "",
                    ["availableDances"] = danceIds,
                    ["availablePoses"] = poseIds,
                    ["availableRewardScenes"] = rewardSceneIds,
                    ["availableMiniActions"] = miniActionNames,
                    ["availableTools"] = toolNames,
                    ["availableContentModes"] = contentModes,
                    ["availablePhotoSizes"] = photoSizes
                };
                string json = JsonSerializer.Serialize(payload);
                string url = Plugin.CfgServerUrl.Value.TrimEnd('/') + "/session";
                Task.Run(async () =>
                {
                    try
                    {
                        using var content = new StringContent(json, Encoding.UTF8, "application/json");
                        using var resp = await http.PostAsync(url, content).ConfigureAwait(false);
                        if (!resp.IsSuccessStatusCode)
                            Plugin.LogInstance.LogWarning("session HTTP " + (int)resp.StatusCode);
                    }
                    catch (Exception e) { Plugin.LogInstance.LogWarning("session send failed: " + e.Message); }
                });
                Plugin.LogInstance.LogInfo("Session sent, available expressions: " + ids.Count + ", dances: " + danceIds.Count + ", poses: " + poseIds.Count + ", rewardScenes: " + rewardSceneIds.Count + ", miniActions: " + miniActionNames.Count + ", tools: " + toolNames.Count);
            }
            catch (Exception e)
            {
                sessionSent = false;
                Plugin.LogInstance.LogWarning("SendSessionOnce error: " + e.Message);
            }
        }

        private void SendTick()
        {
            List<TouchEventDto> evs;
            lock (evLock)
            {
                evs = new List<TouchEventDto>(pendingEvents);
                pendingEvents.Clear();
            }

            var state = new Dictionary<string, object>
            {
                ["expression"] = expr != null ? (expr.CurrentExpressionId ?? "") : "",
                ["affectionLevel"] = affection != null ? affection.CurrentLevel : 0,
                ["affectionPoints"] = affection != null ? affection.CurrentPoints : 0,
                ["aiMode"] = Plugin.CfgAiMode.Value
            };
            var payload = new Dictionary<string, object>
            {
                ["time"] = Time.realtimeSinceStartup,
                ["events"] = evs,
                ["state"] = state
            };
            string json = JsonSerializer.Serialize(payload);
            string url = Plugin.CfgServerUrl.Value.TrimEnd('/') + "/tick";
            inFlight = true;
            Task.Run(async () =>
            {
                try
                {
                    using var content = new StringContent(json, Encoding.UTF8, "application/json");
                    using var resp = await http.PostAsync(url, content).ConfigureAwait(false);
                    string body = await resp.Content.ReadAsStringAsync().ConfigureAwait(false);
                    if (resp.IsSuccessStatusCode)
                        replies.Enqueue(body);
                    else
                        Plugin.LogInstance.LogWarning("tick HTTP " + (int)resp.StatusCode + ": " + body);
                }
                catch (Exception e)
                {
                    if (tickErrorLogCount < 3)
                    {
                        tickErrorLogCount++;
                        Plugin.LogInstance.LogWarning("tick failed: " + e.Message);
                    }
                }
                finally
                {
                    inFlight = false;
                }
            });
        }

        private void DrainReplies()
        {
            string body;
            while (replies.TryDequeue(out body))
                HandleReply(body);
        }

        private void HandleReply(string body)
        {
            try
            {
                using var doc = JsonDocument.Parse(body);
                var root = doc.RootElement;
                if (root.TryGetProperty("actions", out var actions) && actions.ValueKind == JsonValueKind.Array)
                {
                    foreach (var a in actions.EnumerateArray())
                        ExecuteAction(a);
                }
                if (root.TryGetProperty("emotion", out var emo) && emo.ValueKind == JsonValueKind.Object)
                {
                    string s = emo.GetRawText();
                    if (s != lastEmotionJson)
                    {
                        lastEmotionJson = s;
                        // decay changes every tick; log at most once per 5s to keep logs small
                        float now = Time.unscaledTime;
                        if (now - lastEmotionLogAt >= 5f)
                        {
                            lastEmotionLogAt = now;
                            Plugin.LogInstance.LogInfo("AI emotion " + s);
                        }
                    }
                }
            }
            catch (Exception e)
            {
                Plugin.LogInstance.LogWarning("Bad reply: " + e.Message);
            }
        }

        private static string GetStr(JsonElement a, string name)
        {
            return a.TryGetProperty(name, out var el) && el.ValueKind == JsonValueKind.String ? el.GetString() : null;
        }

        private static float GetFloat(JsonElement a, string name, float def)
        {
            if (a.TryGetProperty(name, out var el) && el.ValueKind == JsonValueKind.Number)
                return (float)el.GetDouble();
            return def;
        }

        private static bool IsModelGatedAction(string kind)
        {
            switch (kind)
            {
                case "reward_scene":
                case "tool":
                case "mini_action":
                case "content_mode":
                case "photo":
                case "stop_reward":
                case "stop_all":
                    return true;
                default:
                    return false;
            }
        }

        private void TryExecuteTool(string name)
        {
            if (string.IsNullOrEmpty(name))
                return;
            if (gestureDispatcher == null)
            {
                Plugin.LogInstance.LogWarning("AI tool '" + name + "' skipped: MouseGestureActionDispatcher not found.");
                return;
            }
            try
            {
                switch (name)
                {
                    case "Whip":
                        gestureDispatcher.ToggleWhip();
                        break;
                    case "Lotion":
                        gestureDispatcher.ToggleLotion();
                        break;
                    case "Bukkake":
                        gestureDispatcher.ToggleBukkake();
                        break;
                    case "Bandage":
                        gestureDispatcher.ToggleBandage();
                        break;
                    case "FixedVibe":
                        gestureDispatcher.PlaceFixedVibe();
                        break;
                    case "AnalVibe":
                        gestureDispatcher.PlaceAnalVibe();
                        break;
                    case "NippleRotor":
                        gestureDispatcher.PlaceNippleRotor();
                        break;
                    case "Enema":
                        gestureDispatcher.PlaceEnema();
                        break;
                    case "MasturbationMachine":
                        gestureDispatcher.StartMasturbationMachine();
                        break;
                    case "Penis":
                        gestureDispatcher.StartPenis();
                        break;
                    case "Fellatio":
                        gestureDispatcher.StartFellatio();
                        break;
                    case "AnalPenis":
                        gestureDispatcher.StartAnalPenis();
                        break;
                    default:
                        Plugin.LogInstance.LogWarning("AI tool '" + name + "' skipped: unknown tool.");
                        return;
                }
                Plugin.LogInstance.LogInfo("AI tool '" + name + "' called.");
            }
            catch (Exception e)
            {
                Plugin.LogInstance.LogWarning("AI tool '" + name + "' failed: " + e.Message);
            }
        }

        private bool RewardSceneBusy()
        {
            try
            {
                return (rewardSceneController != null && rewardSceneController.IsPlaying)
                    || Time.realtimeSinceStartup < skipModeActionsUntil;
            }
            catch { return Time.realtimeSinceStartup < skipModeActionsUntil; }
        }

        private static bool IsExclusiveAction(string kind)
        {
            return kind == "reward_scene" || kind == "dance" || kind == "pose" || kind == "tool"
                || kind == "mini_action" || kind == "content_mode" || kind == "photo";
        }

        private void DoPanicReset()
        {
            try
            {
                pendingRewardSceneId = null;
                skipModeActionsUntil = 0f;
                hasPriority = false;
                try { if (expr != null) expr.ClearPriorityExpression(PriorityOwner); } catch { }
                try { if (rewardSceneController != null) rewardSceneController.RequestFinish(); } catch { }
                try { if (dance != null) dance.StopDance(); } catch { }
                try { if (pose != null) pose.StopPose(); } catch { }
                try { if (modeController != null) modeController.ForceNormal(); } catch { }
                Plugin.LogInstance.LogInfo("AI panic reset (F10): ForceNormal/StopDance/StopPose/RequestFinish done.");
            }
            catch (Exception e) { Plugin.LogInstance.LogWarning("Panic reset error: " + e.Message); }
        }

        private void ExecuteAction(JsonElement a)
        {
            try
            {
                string kind = GetStr(a, "kind");
                if (IsModelGatedAction(kind) && !Plugin.CfgAiMode.Value)
                {
                    Plugin.LogInstance.LogInfo("AI " + kind + " skipped: AiMode is off.");
                    return;
                }
                if (IsExclusiveAction(kind) && RewardSceneBusy())
                {
                    Plugin.LogInstance.LogInfo("AI action '" + kind + "' skipped: reward scene is playing/busy.");
                    return;
                }
                switch (kind)
                {
                    case "expression":
                    {
                        string id = GetStr(a, "id");
                        float seconds = GetFloat(a, "seconds", 3f);
                        if (!string.IsNullOrEmpty(id) && expr != null)
                        {
                            bool ok = expr.ApplyTemporaryExpressionById(id, seconds);
                            Plugin.LogInstance.LogInfo("AI expression '" + id + "' " + seconds + "s => " + ok);
                        }
                        break;
                    }
                    case "priority":
                    {
                        string id = GetStr(a, "id");
                        float seconds = GetFloat(a, "seconds", 6f);
                        if (!string.IsNullOrEmpty(id) && expr != null)
                        {
                            bool ok = expr.SetPriorityExpression(PriorityOwner, id);
                            if (ok)
                            {
                                hasPriority = true;
                                priorityUntil = Time.realtimeSinceStartup + seconds;
                            }
                            Plugin.LogInstance.LogInfo("AI priority '" + id + "' " + seconds + "s => " + ok);
                        }
                        break;
                    }
                    case "clear_priority":
                        if (expr != null)
                            expr.ClearPriorityExpression(PriorityOwner);
                        hasPriority = false;
                        break;
                    case "reset_expression":
                        if (expr != null)
                            expr.ResetExpression();
                        break;
                    case "blink":
                        if (expr != null)
                            expr.TriggerBlink();
                        break;
                    case "say":
                    {
                        string text = GetStr(a, "text");
                        if (!string.IsNullOrEmpty(text))
                        {
                            Plugin.LogInstance.LogInfo("[AI] " + text);
                            bool shown = false;
                            if (presentation != null)
                            {
                                bool prev = AllowAiDialogue;
                                AllowAiDialogue = true;
                                try
                                {
                                    presentation.ShowDialogue(text);
                                    shown = true;
                                }
                                catch (Exception ex) { Plugin.LogInstance.LogWarning("ShowDialogue failed: " + ex.Message); }
                                finally { AllowAiDialogue = prev; }
                            }
                            Plugin.LogInstance.LogInfo("AI say shown in dialogue bubble: " + shown);
                            try
                            {
                                if (string.IsNullOrEmpty(saidLogPath))
                                    saidLogPath = Path.Combine(Path.GetDirectoryName(typeof(Plugin).Assembly.Location), "ai_said.log");
                                File.AppendAllText(saidLogPath, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + text + Environment.NewLine, Encoding.UTF8);
                            }
                            catch { }
                        }
                        break;
                    }
                    case "dance":
                    {
                        string id = GetStr(a, "id");
                        if (!string.IsNullOrEmpty(id))
                        {
                            if (dance != null)
                            {
                                bool ok = dance.StartDanceOnce(id, "ai");
                                Plugin.LogInstance.LogInfo("AI dance '" + id + "' => " + ok);
                            }
                            else
                            {
                                Plugin.LogInstance.LogWarning("AI dance '" + id + "' skipped: DanceController not found.");
                            }
                        }
                        break;
                    }
                    case "stop_dance":
                        if (dance != null)
                            dance.StopDance();
                        break;
                    case "pose":
                    {
                        string id = GetStr(a, "id");
                        if (!string.IsNullOrEmpty(id))
                        {
                            if (pose != null)
                            {
                                bool ok = pose.ApplyPose(id);
                                Plugin.LogInstance.LogInfo("AI pose '" + id + "' => " + ok);
                            }
                            else
                            {
                                Plugin.LogInstance.LogWarning("AI pose '" + id + "' skipped: PoseController not found.");
                            }
                        }
                        break;
                    }
                    case "stop_pose":
                        if (pose != null)
                            pose.StopPose();
                        break;
                    case "reward_scene":
                    {
                        string id = GetStr(a, "id");
                        if (string.IsNullOrEmpty(id))
                            break;
                        if (rewardSceneController == null)
                        {
                            Plugin.LogInstance.LogWarning("AI reward_scene '" + id + "' skipped: RewardSceneController not found.");
                            break;
                        }
                        try
                        {
                            var def = rewardSceneController.database != null ? rewardSceneController.database.Get(id) : null;
                            if (def != null)
                            {
                                string reqCostume = def.requiredCostumeId ?? "";
                                bool costumeOk = string.IsNullOrEmpty(reqCostume) || (rewardSceneController.costumeController != null && rewardSceneController.costumeController.IsUnlocked(reqCostume));
                                bool unlocked = rewardSceneController.IsUnlocked(id);
                                bool blocked = InviteSexController.BlocksSceneSwitch(id);
                                string mode = modeController != null ? modeController.CurrentMode.ToString() : "?";
                                int reqAff = def.requiredAffectionLevel;
                                int lvl = affection != null ? affection.CurrentLevel : -1;
                                Plugin.LogInstance.LogInfo("AI reward_scene diag '" + id + "': unlocked=" + unlocked + " requiredCostume='" + reqCostume + "' costumeOk=" + costumeOk + " requiredAffection=" + reqAff + " currentLevel=" + lvl + " inviteBlocks=" + blocked + " mode=" + mode);
                            }
                            else Plugin.LogInstance.LogWarning("AI reward_scene diag '" + id + "': definition not found");
                        }
                        catch (Exception exd) { Plugin.LogInstance.LogWarning("AI reward_scene diag error: " + exd.Message); }
                        bool ok = rewardSceneController.Play(id, true, 0L, false, "ai", false);
                        Plugin.LogInstance.LogInfo("AI reward_scene '" + id + "' => " + ok);
                        if (!ok && modeController != null)
                        {
                            try
                            {
                                var beforeMode = modeController.CurrentMode;
                                modeController.ForceNormal();
                                bool ok2 = rewardSceneController.Play(id, true, 0L, false, "ai", false);
                                Plugin.LogInstance.LogInfo("AI reward_scene retry-after-ForceNormal(mode=" + beforeMode + ") '" + id + "' => " + ok2);
                                ok = ok2;
                            }
                            catch (Exception ex2) { Plugin.LogInstance.LogWarning("reward_scene retry error: " + ex2.Message); }
                        }
                        if (!ok)
                        {
                            pendingRewardSceneId = id;
                            pendingRewardUntil = Time.realtimeSinceStartup + 8f;
                            pendingRewardRetryAt = Time.realtimeSinceStartup + 0.7f;
                            Plugin.LogInstance.LogInfo("AI reward_scene scheduled retry: '" + id + "' (pending up to 8s)");
                        }
                        else
                        {
                            pendingRewardSceneId = null;
                            skipModeActionsUntil = Time.realtimeSinceStartup + 1.5f;
                        }
                        break;
                    }
                    case "tool":
                    {
                        string name = GetStr(a, "name");
                        if (!string.IsNullOrEmpty(name))
                            TryExecuteTool(name);
                        break;
                    }
                    case "mini_action":
                    {
                        string actionName = GetStr(a, "action");
                        if (string.IsNullOrEmpty(actionName))
                            break;
                        if (miniActionController == null)
                        {
                            Plugin.LogInstance.LogWarning("AI mini_action '" + actionName + "' skipped: MiniActionController not found.");
                            break;
                        }
                        if (!Enum.TryParse<MiniActionKind>(actionName, out var miniKind)
                            || !Enum.IsDefined(typeof(MiniActionKind), miniKind))
                        {
                            Plugin.LogInstance.LogWarning("AI mini_action '" + actionName + "' skipped: invalid MiniActionKind.");
                            break;
                        }
                        bool ok = miniActionController.TryRunByPlayer(miniKind, false);
                        Plugin.LogInstance.LogInfo("AI mini_action '" + actionName + "' => " + ok);
                        break;
                    }
                    case "content_mode":
                    {
                        string mode = GetStr(a, "mode");
                        if (string.IsNullOrEmpty(mode))
                            break;
                        if (gestureDispatcher == null)
                        {
                            Plugin.LogInstance.LogWarning("AI content_mode '" + mode + "' skipped: MouseGestureActionDispatcher not found.");
                            break;
                        }
                        if (!Enum.TryParse<ContentMode>(mode, out var contentMode)
                            || !Enum.IsDefined(typeof(ContentMode), contentMode))
                        {
                            Plugin.LogInstance.LogWarning("AI content_mode '" + mode + "' skipped: invalid ContentMode.");
                            break;
                        }
                        gestureDispatcher.SetContentMode(contentMode, "ai");
                        Plugin.LogInstance.LogInfo("AI content_mode '" + mode + "' called.");
                        break;
                    }
                    case "photo":
                    {
                        string size = GetStr(a, "size");
                        if (string.IsNullOrEmpty(size))
                            break;
                        if (gestureDispatcher == null)
                        {
                            Plugin.LogInstance.LogWarning("AI photo '" + size + "' skipped: MouseGestureActionDispatcher not found.");
                            break;
                        }
                        if (!Enum.TryParse<PhotoShotSize>(size, out var shotSize)
                            || !Enum.IsDefined(typeof(PhotoShotSize), shotSize))
                        {
                            Plugin.LogInstance.LogWarning("AI photo '" + size + "' skipped: invalid PhotoShotSize.");
                            break;
                        }
                        gestureDispatcher.TakePhoto(shotSize);
                        Plugin.LogInstance.LogInfo("AI photo '" + size + "' called.");
                        break;
                    }
                    case "stop_reward":
                        if (rewardSceneController != null)
                        {
                            rewardSceneController.RequestFinish();
                            Plugin.LogInstance.LogInfo("AI stop_reward called.");
                        }
                        else
                        {
                            Plugin.LogInstance.LogWarning("AI stop_reward skipped: RewardSceneController not found.");
                        }
                        break;
                    case "stop_all":
                        if (rewardSceneController != null)
                            rewardSceneController.RequestFinish();
                        else
                            Plugin.LogInstance.LogWarning("AI stop_all: RewardSceneController not found.");
                        if (dance != null)
                            dance.StopDance();
                        else
                            Plugin.LogInstance.LogWarning("AI stop_all: DanceController not found.");
                        if (pose != null)
                            pose.StopPose();
                        else
                            Plugin.LogInstance.LogWarning("AI stop_all: PoseController not found.");
                        Plugin.LogInstance.LogInfo("AI stop_all called.");
                        break;
                }
            }
            catch (Exception e)
            {
                Plugin.LogInstance.LogWarning("ExecuteAction error: " + e.Message);
            }
        }
    }
}
