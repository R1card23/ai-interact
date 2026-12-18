using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using UnityEngine;
using UnityEngine.Networking;
using DesktopHeart.Reconstructed;

namespace DesktopHeart.Rebuild
{
    /// <summary>
    /// Optional text-to-speech seam. A real implementation can wrap Windows SAPI
    /// (System.Speech.Synthesis.SpeechSynthesizer), a local TTS server, or an
    /// AudioSource. The default provider only logs, so nothing is played.
    /// </summary>
    public interface ITtsProvider
    {
        void Speak(string text);
    }

    public sealed class NullTtsProvider : ITtsProvider
    {
        public void Speak(string text)
        {
            if (!string.IsNullOrEmpty(text))
                Debug.Log("[AIGameBootstrap][TTS:placeholder] " + text);
        }
    }

    /// <summary>
    /// Stand-alone AI host for the rebuilt scene:
    /// mouse/screen touch -> part hit test -> EmotionEngine -> rule expression,
    /// offline dialogue (always) and optional OpenAI Chat Completions (if ai_config.json
    /// has an api_key). Everything is IMGUI / Event.current, no Input System dependency.
    /// </summary>
    [DisallowMultipleComponent]
    public class AIGameBootstrap : MonoBehaviour
    {
        [Header("AI takeover")]
        public bool AiMode = true;
        public bool SuppressNative = true;
        public bool EnableLlm = true;
        public bool EnableTts = false;

        [Header("Scene wiring")]
        public Transform characterRoot;
        public Camera viewCamera;
        public string characterObjectName = "Character";

        [Header("Config")]
        public string configFileName = "ai_config.json";
        public int maxLlmChars = 120;

        private sealed class ShapeRef
        {
            public SkinnedMeshRenderer renderer;
            public int index;
            public string name;
        }

        private readonly List<string> _availableExpressions = new List<string>();
        private readonly HashSet<string> _skippedExpressions = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        private readonly List<ShapeRef> _allShapes = new List<ShapeRef>();
        private readonly List<ShapeRef> _activeShapes = new List<ShapeRef>();
        private readonly HashSet<string> _triggerParams = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        private readonly List<Transform> _bones = new List<Transform>();
        private readonly List<Renderer> _renderers = new List<Renderer>();
        private readonly List<string> _lines = new List<string>();

        private EmotionEngine _engine;
        private TakeoverPolicy _policy;
        private Transform _character;
        private Animator _animator;
        private ITtsProvider _tts = new NullTtsProvider();

        private string _currentLine = "……（还没有互动，点一下或摸一摸角色吧）";
        private string _status = "offline";
        private string _lastExpression = string.Empty;
        private string _lastShapeNote = "none";
        private double _expressionUntil;

        // pointer state (GUI space, top-left origin)
        private bool _down;
        private Vector2 _downPos;
        private Vector2 _lastMouse;
        private float _downTime;
        private float _travel;
        private string _downPart = "Body";
        private float _lastClickTime = -10f;
        private int _clickCount;

        private Rect _panelRect;
        private Rect _bubbleRect;
        private GUIStyle _boxStyle;
        private GUIStyle _labelStyle;
        private GUIStyle _bubbleStyle;
        private GUIStyle _hintStyle;
        private GUIStyle _smallStyle;

        // LLM config
        private string _llmApiBase = "https://api.openai.com/v1";
        private string _llmApiKey = string.Empty;
        private string _llmModel = "gpt-4o-mini";
        private string _llmReasoningEffort = "none";
        private string _llmConfigPath = string.Empty;
        private bool _llmBusy;
        private double _lastLlmRequest = -100.0;

        public EmotionEngine Engine { get { EnsureInit(); return _engine; } }
        public TakeoverPolicy Policy { get { EnsureInit(); return _policy; } }
        public string CurrentLine { get { return _currentLine; } }
        public string LastExpression { get { return _lastExpression; } }
        public string Status { get { return _status; } }
        public string LastShapeNote { get { return _lastShapeNote; } }

        private double Now { get { return Time.realtimeSinceStartupAsDouble; } }

        private void Awake()
        {
            EnsureInit();
        }

        private void OnDestroy()
        {
            ResetActiveShapes();
        }

        private void Update()
        {
            EnsureInit();
            double now = Now;
            _engine.Decay(now);
            _policy.AiMode = AiMode;
            _policy.SuppressNative = SuppressNative;
            if (_activeShapes.Count > 0 && now > _expressionUntil)
                ResetActiveShapes();
        }

        // ------------------------------------------------------------------
        // init / discovery
        // ------------------------------------------------------------------

        private void EnsureInit()
        {
            if (_engine != null) return;
            _policy = new TakeoverPolicy { AiMode = AiMode, SuppressNative = SuppressNative };
            if (viewCamera == null) viewCamera = Camera.main;
            if (viewCamera == null) viewCamera = FindFirstObjectByType<Camera>();
            ResolveCharacter();
            _engine = new EmotionEngine(now: Now, availableExpressions: _availableExpressions.ToArray());
            LoadLlmConfig();
            _status = (EnableLlm && _llmApiKey.Length > 0) ? "llm-ready" : "offline";
        }

        private void ResolveCharacter()
        {
            _character = characterRoot;
            if (_character == null)
            {
                GameObject go = GameObject.Find(characterObjectName);
                if (go != null) _character = go.transform;
            }
            if (_character == null)
            {
                SkinnedMeshRenderer any = FindFirstObjectByType<SkinnedMeshRenderer>();
                if (any != null) _character = any.transform.root;
            }
            if (_character == null)
            {
                GameObject go = GameObject.Find("Character");
                if (go != null) _character = go.transform;
            }
            if (_character == null) return;

            _bones.Clear();
            _renderers.Clear();
            _allShapes.Clear();
            _availableExpressions.Clear();
            _triggerParams.Clear();

            _character.GetComponentsInChildren(true, _bones);
            _character.GetComponentsInChildren(true, _renderers);

            foreach (Renderer r in _renderers)
            {
                SkinnedMeshRenderer smr = r as SkinnedMeshRenderer;
                if (smr == null || smr.sharedMesh == null) continue;
                Mesh mesh = smr.sharedMesh;
                for (int i = 0; i < mesh.blendShapeCount; i++)
                {
                    string shapeName = mesh.GetBlendShapeName(i);
                    if (string.IsNullOrEmpty(shapeName)) continue;
                    _allShapes.Add(new ShapeRef { renderer = smr, index = i, name = shapeName });
                    if (!_availableExpressions.Contains(shapeName)) _availableExpressions.Add(shapeName);
                }
            }

            _animator = _character.GetComponentInChildren<Animator>(true);
            if (_animator != null && _animator.runtimeAnimatorController != null)
            {
                foreach (AnimatorControllerParameter p in _animator.parameters)
                {
                    if (p.type == AnimatorControllerParameterType.Trigger)
                    {
                        _triggerParams.Add(p.name);
                        if (!_availableExpressions.Contains(p.name)) _availableExpressions.Add(p.name);
                    }
                }
            }
            Debug.Log(string.Format(CultureInfo.InvariantCulture,
                "[AIGameBootstrap] character={0} bones={1} renderers={2} blendShapes={3} animator={4} triggers={5} expressions={6}",
                _character.name, _bones.Count, _renderers.Count, _allShapes.Count,
                _animator != null ? "yes" : "no", _triggerParams.Count, _availableExpressions.Count));
        }

        // ------------------------------------------------------------------
        // config (manual JSON, no Newtonsoft / System.Text.Json dependency)
        // ------------------------------------------------------------------

        private void LoadLlmConfig()
        {
            _llmApiBase = "https://api.openai.com/v1";
            _llmApiKey = string.Empty;
            _llmModel = "gpt-4o-mini";
            _llmReasoningEffort = "none";
            _llmConfigPath = string.Empty;

            string[] candidates =
            {
                Path.Combine(Application.streamingAssetsPath, configFileName),
                Path.Combine(Application.dataPath, "StreamingAssets", configFileName),
                Path.Combine(Application.dataPath, "..", configFileName),
                Path.Combine(Application.dataPath, "..", "StreamingAssets", configFileName),
            };
            foreach (string path in candidates)
            {
                string full;
                bool exists;
                try { full = Path.GetFullPath(path); exists = File.Exists(full); }
                catch (Exception) { continue; }
                if (!exists) continue;

                string text;
                try { text = File.ReadAllText(full, Encoding.UTF8); }
                catch (Exception ex)
                {
                    Debug.LogWarning("[AIGameBootstrap] failed to read ai config: " + ex.Message);
                    continue;
                }

                string apiBase = ExtractJsonString(text, "api_base");
                string apiKey = ExtractJsonString(text, "api_key");
                string model = ExtractJsonString(text, "model");
                string reasoning = ExtractJsonString(text, "reasoning_effort");
                if (!string.IsNullOrEmpty(apiBase)) _llmApiBase = apiBase;
                if (!string.IsNullOrEmpty(model)) _llmModel = model;
                if (!string.IsNullOrEmpty(reasoning)) _llmReasoningEffort = reasoning;
                if (!string.IsNullOrEmpty(apiKey)) _llmApiKey = apiKey.Trim();
                _llmConfigPath = full;
                break;
            }

            Debug.Log(string.Format(CultureInfo.InvariantCulture,
                "[AIGameBootstrap] llm config: path={0} apiBase={1} model={2} reasoning_effort={3} hasKey={4} enabled={5}",
                _llmConfigPath.Length > 0 ? _llmConfigPath : "(none)",
                _llmApiBase, _llmModel, _llmReasoningEffort,
                _llmApiKey.Length > 0 ? "yes" : "no", EnableLlm));
        }

        private static string ExtractJsonString(string json, string key)
        {
            if (string.IsNullOrEmpty(json) || string.IsNullOrEmpty(key)) return null;
            string needle = "\"" + key + "\"";
            int from = 0;
            while (true)
            {
                int k = json.IndexOf(needle, from, StringComparison.Ordinal);
                if (k < 0) return null;
                int i = k + needle.Length;
                while (i < json.Length && char.IsWhiteSpace(json[i])) i++;
                if (i >= json.Length || json[i] != ':') { from = k + needle.Length; continue; }
                i++;
                while (i < json.Length && char.IsWhiteSpace(json[i])) i++;
                if (i >= json.Length) return null;
                if (json[i] == '"')
                {
                    int end;
                    string decoded = ReadJsonStringLiteral(json, i, out end);
                    if (decoded != null) return decoded;
                    return null;
                }
                // non-string value: read a bare token (used only for keys we expect to be strings)
                int stop = i;
                while (stop < json.Length && json[stop] != ',' && json[stop] != '}' && json[stop] != '\n' && json[stop] != '\r') stop++;
                string token = json.Substring(i, stop - i).Trim();
                if (token.Length == 0 || token == "null") return null;
                return token;
            }
        }

        private static string ReadJsonStringLiteral(string text, int quoteIndex, out int endIndex)
        {
            endIndex = quoteIndex;
            if (quoteIndex < 0 || quoteIndex >= text.Length || text[quoteIndex] != '"') return null;
            var sb = new StringBuilder();
            int i = quoteIndex + 1;
            while (i < text.Length)
            {
                char c = text[i];
                if (c == '"') { endIndex = i + 1; return sb.ToString(); }
                if (c == '\\' && i + 1 < text.Length)
                {
                    char e = text[i + 1];
                    switch (e)
                    {
                        case '"': sb.Append('"'); i += 2; break;
                        case '\\': sb.Append('\\'); i += 2; break;
                        case '/': sb.Append('/'); i += 2; break;
                        case 'b': sb.Append('\b'); i += 2; break;
                        case 'f': sb.Append('\f'); i += 2; break;
                        case 'n': sb.Append('\n'); i += 2; break;
                        case 'r': sb.Append('\r'); i += 2; break;
                        case 't': sb.Append('\t'); i += 2; break;
                        case 'u':
                            if (i + 5 < text.Length)
                            {
                                int code;
                                if (int.TryParse(text.Substring(i + 2, 4), NumberStyles.HexNumber, CultureInfo.InvariantCulture, out code))
                                {
                                    sb.Append((char)code);
                                    i += 6;
                                    break;
                                }
                            }
                            sb.Append(e);
                            i += 2;
                            break;
                        default: sb.Append(e); i += 2; break;
                    }
                    continue;
                }
                sb.Append(c);
                i++;
            }
            endIndex = i;
            return sb.ToString();
        }

        private static string EscapeJson(string s)
        {
            if (string.IsNullOrEmpty(s)) return string.Empty;
            var sb = new StringBuilder(s.Length + 16);
            foreach (char c in s)
            {
                switch (c)
                {
                    case '"': sb.Append("\\\""); break;
                    case '\\': sb.Append("\\\\"); break;
                    case '\n': sb.Append("\\n"); break;
                    case '\r': sb.Append("\\r"); break;
                    case '\t': sb.Append("\\t"); break;
                    case '\b': sb.Append("\\b"); break;
                    case '\f': sb.Append("\\f"); break;
                    default:
                        if (c < 32) sb.Append("\\u").Append(((int)c).ToString("x4", CultureInfo.InvariantCulture));
                        else sb.Append(c);
                        break;
                }
            }
            return sb.ToString();
        }

        // ------------------------------------------------------------------
        // touch pipeline
        // ------------------------------------------------------------------

        /// <summary>Single entry point used by the GUI and by the batch-mode self test.</summary>
        public string SimulateTouch(string part, string gesture, double held = 1.5, double travel = 300.0, int clicks = 8)
        {
            HandleTouch(part, gesture, held, travel, clicks);
            return _currentLine;
        }

        public void HandleTouch(string part, string gesture, double held, double travel, int clicks)
        {
            EnsureInit();
            _policy.AiMode = AiMode;
            _policy.SuppressNative = SuppressNative;
            if (!AiMode)
            {
                _currentLine = "（AI 接管已关闭，保持原生行为）";
                return;
            }

            double now = Now;
            string touchPart = string.IsNullOrEmpty(part) ? "Body" : part;
            string touchGesture = string.IsNullOrEmpty(gesture) ? "Click" : gesture;
            var ev = new TouchEvent(touchPart, touchGesture, held, travel, clicks, now);
            _engine.ApplyEvents(new[] { ev }, now);

            List<RuleAction> actions = _engine.RuleActions(now);
            foreach (RuleAction a in actions)
            {
                if (a.Kind == "expression")
                    TryApplyExpression(a.Id, a.Seconds);
            }

            string mood = PickMood();
            string offline = OfflineLine(mood, touchPart, touchGesture);
            _currentLine = offline;
            _lines.Add(offline);
            if (_lines.Count > 40) _lines.RemoveAt(0);

            if (EnableTts && _tts != null) _tts.Speak(_currentLine);

            Debug.Log(string.Format(CultureInfo.InvariantCulture,
                "[AIGameBootstrap] TOUCH part={0} gesture={1} held={2:0.00} travel={3:0} clicks={4} | mood={5} | ruleExpr={6} | expr={7} ({8}) | {9} | line={10}",
                touchPart, touchGesture, held, travel, clicks, mood,
                actions.Count > 0 ? actions[0].Id : "-", _lastExpression, _lastShapeNote,
                _engine.FormatVector(), _currentLine));

            bool canLlm = EnableLlm && Application.isPlaying && !_llmBusy && _llmApiKey.Length > 0;
            if (canLlm && (now - _lastLlmRequest) >= 2.5)
            {
                _lastLlmRequest = now;
                StartCoroutine(SendLlmRequest(touchPart, touchGesture, held, travel, clicks, mood, offline));
            }
        }

        private string PickMood()
        {
            double anger = _engine["anger"];
            double shy = _engine["shyness"];
            double fatigue = _engine["fatigue"];
            double pleasure = _engine["pleasure"];
            double arousal = _engine["arousal"];
            double valence = _engine["valence"];
            if (anger >= 0.55) return "angry";
            if (shy >= 0.5) return "shy";
            if (fatigue >= 0.65) return "tired";
            if (pleasure >= 0.55 && arousal >= 0.45) return "aroused";
            if (valence >= 0.45 && arousal < 0.35) return "happy";
            if (valence <= -0.45) return "angry";
            if (shy >= 0.3) return "shy";
            return "neutral";
        }

        private static string OfflineLine(string mood, string part, string gesture)
        {
            switch (mood)
            {
                case "angry":
                    return "哼……再这样下去，我可要真的生气了。";
                case "shy":
                    return "呀……别、别突然这样啦，会害羞的……";
                case "tired":
                    return "呼……稍微让我休息一下嘛，有点累了。";
                case "aroused":
                    return "嗯……那里、感觉有点奇怪……";
                case "happy":
                    return "嘻嘻，再多陪我一会儿也可以哦。";
            }

            switch (part)
            {
                case "Head": return "唔……头顶被碰到了呢。";
                case "Hair": return "头发被弄乱了啦……";
                case "Face": return "脸……被碰到了呢。";
                case "Chest": return "胸口……突然碰过来的话会吓一跳的。";
                case "Breast": return "呀，那里不可以随便碰啦……";
                case "Belly": return "肚子……有点痒呢。";
                case "Waist": return "腰、腰间很怕痒的……";
                case "Crotch": return "等、等一下！那里不可以突然碰啦！";
                case "Butt":
                case "Buttocks": return "喂、喂！别碰后面啦！";
                case "Thigh": return "腿……被碰到的话会有点痒呢。";
                case "Leg": return "脚边也被你发现了呢。";
                case "Hand": return "手被握住了呢……";
                case "Arm": return "手臂被碰到啦。";
                case "Back": return "后背……感觉有点暖暖的。";
            }
            if (gesture == "Stroke") return "唔……这样轻轻滑动的话，有点舒服呢。";
            if (gesture == "LongPress") return "一直按着这里……你想做什么呀？";
            if (gesture == "RapidClick") return "连点这么多下，是在逗我吗？";
            if (gesture == "DoubleClick") return "嗯？点了两下，是想让我注意你吗？";
            return "嗯？怎么啦，突然戳我一下。";
        }

        // ------------------------------------------------------------------
        // expression mapping
        // ------------------------------------------------------------------

        private void TryApplyExpression(string id, double seconds)
        {
            if (string.IsNullOrEmpty(id)) return;
            ResetActiveShapes();

            var matched = new List<ShapeRef>();
            foreach (ShapeRef s in _allShapes)
            {
                if (string.Equals(s.name, id, StringComparison.OrdinalIgnoreCase))
                {
                    matched.Add(s);
                }
            }
            if (matched.Count == 0 && _allShapes.Count > 0)
            {
                string mood = id.ToLowerInvariant();
                foreach (ShapeRef s in _allShapes)
                {
                    string n = s.name.ToLowerInvariant();
                    if (n.Contains(mood) || (mood == "shy" && n.Contains("blush")) || (mood == "happy" && n.Contains("smile")))
                        matched.Add(s);
                }
            }

            if (matched.Count > 0)
            {
                foreach (ShapeRef s in matched)
                {
                    if (s.renderer == null) continue;
                    s.renderer.SetBlendShapeWeight(s.index, 100f);
                    _activeShapes.Add(s);
                }
                _expressionUntil = Now + Math.Max(0.1, seconds);
                _lastExpression = id;
                _lastShapeNote = "blendShape x" + matched.Count;
                Debug.Log("[AIGameBootstrap] EXPRESSION " + id + " -> " + _lastShapeNote + " for " + seconds.ToString("0.0", CultureInfo.InvariantCulture) + "s");
                return;
            }

            if (_animator != null && _animator.runtimeAnimatorController != null && _triggerParams.Contains(id))
            {
                _animator.SetTrigger(id);
                _expressionUntil = Now + Math.Max(0.1, seconds);
                _lastExpression = id;
                _lastShapeNote = "animator trigger";
                Debug.Log("[AIGameBootstrap] EXPRESSION " + id + " -> animator trigger for " + seconds.ToString("0.0", CultureInfo.InvariantCulture) + "s");
                return;
            }

            _lastExpression = id;
            _lastShapeNote = "unmapped (skipped)";
            if (_skippedExpressions.Add(id))
                Debug.Log("[AIGameBootstrap] EXPRESSION " + id + " has no matching blendShape/trigger; skipped");
        }

        private void ResetActiveShapes()
        {
            foreach (ShapeRef s in _activeShapes)
            {
                if (s.renderer != null)
                {
                    try { s.renderer.SetBlendShapeWeight(s.index, 0f); }
                    catch (Exception) { }
                }
            }
            _activeShapes.Clear();
        }

        // ------------------------------------------------------------------
        // LLM (OpenAI-compatible Chat Completions over UnityWebRequest)
        // ------------------------------------------------------------------

        private static string NormalizeChatUrl(string apiBase)
        {
            string b = (apiBase ?? string.Empty).Trim().TrimEnd('/');
            if (b.Length == 0) return "https://api.openai.com/v1/chat/completions";
            if (b.EndsWith("/chat/completions", StringComparison.Ordinal)) return b;
            string path = string.Empty;
            Uri uri;
            if (Uri.TryCreate(b, UriKind.Absolute, out uri)) path = uri.AbsolutePath;
            if (path.Length == 0 || path == "/") return b + "/v1/chat/completions";
            return b + "/chat/completions";
        }

        private string BuildLlmBody(string part, string gesture, double held, double travel, int clicks, string mood, string offlineLine)
        {
            const string system = "你是桌面伴侣游戏里的角色。根据玩家刚刚的触摸和你的情绪状态，用中文说一句简短、自然、口语化的台词（不超过40字），可以带一点括号里的动作描写。只输出台词本身，不要解释。";
            string user = string.Format(CultureInfo.InvariantCulture,
                "touch: part={0} gesture={1} held={2:0.00}s travel={3:0}px clicks={4}; mood={5}; emotion: {6}. 参考台词（可改写）: {7}",
                part, gesture, held, travel, clicks, mood, _engine.FormatVector(), offlineLine);

            var sb = new StringBuilder(512);
            sb.Append("{\"model\":\"").Append(EscapeJson(_llmModel)).Append("\",");
            sb.Append("\"messages\":[");
            sb.Append("{\"role\":\"system\",\"content\":\"").Append(EscapeJson(system)).Append("\"},");
            sb.Append("{\"role\":\"user\",\"content\":\"").Append(EscapeJson(user)).Append("\"}");
            sb.Append("],");
            sb.Append("\"temperature\":0.9,\"max_tokens\":").Append(maxLlmChars).Append(",\"stream\":false,");
            sb.Append("\"reasoning_effort\":\"").Append(EscapeJson(_llmReasoningEffort)).Append("\"}");
            return sb.ToString();
        }

        private IEnumerator SendLlmRequest(string part, string gesture, double held, double travel, int clicks, string mood, string offlineLine)
        {
            _llmBusy = true;
            string url = NormalizeChatUrl(_llmApiBase);
            string body = BuildLlmBody(part, gesture, held, travel, clicks, mood, offlineLine);
            byte[] payload = Encoding.UTF8.GetBytes(body);

            var request = new UnityWebRequest(url, "POST");
            request.uploadHandler = new UploadHandlerRaw(payload);
            request.downloadHandler = new DownloadHandlerBuffer();
            request.timeout = 15;
            request.SetRequestHeader("Content-Type", "application/json");
            request.SetRequestHeader("Accept", "application/json");
            if (_llmApiKey.Length > 0)
                request.SetRequestHeader("Authorization", "Bearer " + _llmApiKey);

            yield return request.SendWebRequest();

            string responseText = request.downloadHandler != null ? request.downloadHandler.text : string.Empty;
            bool ok = request.result == UnityWebRequest.Result.Success;
            long code = request.responseCode;
            string error = request.error;
            request.Dispose();

            if (ok)
            {
                string content = ExtractJsonString(responseText, "content");
                if (!string.IsNullOrEmpty(content))
                {
                    string line = content.Trim();
                    int limit = Mathf.Max(20, maxLlmChars * 2);
                    if (line.Length > limit) line = line.Substring(0, limit);
                    _currentLine = line;
                    _status = "llm";
                    Debug.Log("[AIGameBootstrap] LLM OK url=" + url + " line=" + _currentLine);
                }
                else
                {
                    Debug.LogWarning("[AIGameBootstrap] LLM response has no content; keeping offline line. body=" + Truncate(responseText, 240));
                }
            }
            else
            {
                Debug.LogWarning("[AIGameBootstrap] LLM failed code=" + code + " result=" + (ok ? "ok" : "error") + " err=" + error + "; keeping offline line.");
            }
            _llmBusy = false;
        }

        private static string Truncate(string s, int max)
        {
            if (string.IsNullOrEmpty(s)) return string.Empty;
            return s.Length <= max ? s : s.Substring(0, max) + "...";
        }

        // ------------------------------------------------------------------
        // hit testing
        // ------------------------------------------------------------------

        private static bool HasAny(string lowerName, params string[] keys)
        {
            foreach (string k in keys)
                if (lowerName.IndexOf(k, StringComparison.Ordinal) >= 0) return true;
            return false;
        }

        /// <summary>Maps a bone / collider / renderer name to an EmotionEngine part key; unknown -> "Body".</summary>
        public static string PartFromName(string name)
        {
            if (string.IsNullOrEmpty(name)) return "Body";
            string n = name.ToLowerInvariant();
            if (HasAny(n, "crotch", "pelvis", "groin", "vagina", "vulva", "genital", "pussy", "waist", "股", "下半身")) return "Crotch";
            if (HasAny(n, "butt", "ass", "hip", "尻", "お尻", "ケツ")) return "Butt";
            if (HasAny(n, "breast", "bust", "boob", "oppai", "mune", "乳", "おっぱい", "胸")) return "Breast";
            if (HasAny(n, "belly", "stomach", "abdomen", "tummy", "腹", "お腹")) return "Belly";
            if (HasAny(n, "head", "neck", "頭", "首")) return "Head";
            if (HasAny(n, "hair", "髪")) return "Hair";
            if (HasAny(n, "face", "eye", "mouth", "cheek", "chin", "顔", "目", "口")) return "Face";
            if (HasAny(n, "thigh", "leg", "knee", "foot", "ankle", "toe", "腿", "脚", "足", "太もも", "ひざ")) return "Thigh";
            if (HasAny(n, "hand", "wrist", "finger", "palm", "手", "指")) return "Hand";
            if (HasAny(n, "arm", "shoulder", "elbow", "腕", "肩", "ひじ")) return "Arm";
            if (HasAny(n, "back", "spine", "背中", "背")) return "Back";
            if (HasAny(n, "chest", "torso", "spine", "body", "upper", "chest")) return "Chest";
            return "Body";
        }

        private string HitTestPart(Vector2 guiPos)
        {
            if (_character == null || viewCamera == null) return "Body";
            // GUI y is top-left based; screen/camera y is bottom-left based.
            Vector3 screenPos = new Vector3(guiPos.x, Screen.height - guiPos.y, 0f);
            Ray ray = viewCamera.ScreenPointToRay(screenPos);

            RaycastHit hit;
            if (Physics.Raycast(ray, out hit, 500f, ~0, QueryTriggerInteraction.Ignore))
            {
                Transform ht = hit.collider != null ? hit.collider.transform : null;
                if (ht != null && (ht == _character || ht.IsChildOf(_character)))
                    return PartFromName(ht.name);
            }

            // No collider (SkinnedMeshRenderer only): nearest projected bone within a radius.
            float best = float.MaxValue;
            string bestPart = null;
            float radius = Mathf.Max(40f, Screen.height * 0.06f);
            foreach (Transform bone in _bones)
            {
                if (bone == null) continue;
                Vector3 sp = viewCamera.WorldToScreenPoint(bone.position);
                if (sp.z <= 0f) continue;
                float d = Vector2.Distance(new Vector2(sp.x, sp.y), new Vector2(screenPos.x, screenPos.y));
                if (d <= radius && d < best)
                {
                    best = d;
                    bestPart = PartFromName(bone.name);
                }
            }
            if (bestPart != null) return bestPart;

            // Fallback: projected renderer bounds.
            foreach (Renderer r in _renderers)
            {
                if (r == null) continue;
                Bounds b = r.bounds;
                Vector3 c = viewCamera.WorldToScreenPoint(b.center);
                if (c.z <= 0f) continue;
                Vector3 rx = viewCamera.WorldToScreenPoint(b.center + viewCamera.transform.right * b.extents.x);
                Vector3 uy = viewCamera.WorldToScreenPoint(b.center + viewCamera.transform.up * b.extents.y);
                float w = Mathf.Abs(rx.x - c.x);
                float h = Mathf.Abs(uy.y - c.y);
                if (Mathf.Abs(screenPos.x - c.x) <= w && Mathf.Abs(screenPos.y - c.y) <= h)
                    return PartFromName(r.name);
            }
            return "Body";
        }

        // ------------------------------------------------------------------
        // IMGUI
        // ------------------------------------------------------------------

        private void OnGUI()
        {
            EnsureInit();
            EnsureStyles();

            float panelW = Mathf.Min(350f, Screen.width * 0.36f);
            _panelRect = new Rect(12f, 12f, panelW, 318f);
            GUI.Box(_panelRect, GUIContent.none, _boxStyle);

            GUILayout.BeginArea(new Rect(_panelRect.x + 10f, _panelRect.y + 8f, _panelRect.width - 20f, _panelRect.height - 16f));
            GUILayout.Label("DesktopHeart AI Rebuild   [" + _status + "]", _labelStyle);
            GUILayout.Label("AI Mode: " + (AiMode ? "ON" : "OFF") + "   Native blocked: " + (_policy != null && _policy.BlockNative ? "yes" : "no"), _smallStyle);
            GUILayout.Label("Character: " + (_character != null ? _character.name + "  bones=" + _bones.Count + " shapes=" + _allShapes.Count : "(none)"), _smallStyle);
            GUILayout.Label("Expression: " + (_lastExpression.Length > 0 ? _lastExpression + " [" + _lastShapeNote + "]" : "-"), _smallStyle);
            GUILayout.Space(4f);
            for (int i = 0; i < EmotionEngine.Keys.Length; i++)
            {
                string key = EmotionEngine.Keys[i];
                double v = _engine[key];
                GUILayout.Label(string.Format(CultureInfo.InvariantCulture, "{0,-9} {1,6:0.000}  {2}", key, v, Bar(v)), _smallStyle);
            }
            GUILayout.EndArea();

            float bubbleW = Mathf.Min(660f, Screen.width - 40f);
            _bubbleRect = new Rect((Screen.width - bubbleW) * 0.5f, Screen.height - 160f, bubbleW, 96f);
            GUI.Box(_bubbleRect, _currentLine, _bubbleStyle);
            GUI.Label(new Rect(0f, Screen.height - 56f, Screen.width, 24f),
                "左键 点击 / 拖动 角色 = 触摸（Click / LongPress / DoubleClick / RapidClick / Stroke）", _hintStyle);
            GUI.Label(new Rect(0f, Screen.height - 34f, Screen.width, 24f),
                "触摸 → EmotionEngine → 规则表情 + 台词（未配置 ai_config.json 时使用离线台词）", _hintStyle);

            HandleGuiPointer();
        }

        private static string Bar(double v)
        {
            int n = (int)Math.Round((Math.Max(-1.0, Math.Min(1.0, v)) + 1.0) / 2.0 * 10.0);
            var sb = new StringBuilder(10);
            sb.Append('[');
            for (int i = 0; i < 10; i++) sb.Append(i < n ? '#' : '-');
            sb.Append(']');
            return sb.ToString();
        }

        private void EnsureStyles()
        {
            if (_boxStyle != null) return;
            Font font = null;
            try { font = Font.CreateDynamicFontFromOSFont(new[] { "Microsoft YaHei", "SimHei", "Arial Unicode MS", "Arial" }, 15); }
            catch (Exception) { }

            _boxStyle = new GUIStyle(GUI.skin.box);
            _boxStyle.alignment = TextAnchor.UpperLeft;
            _boxStyle.fontSize = 13;
            _labelStyle = new GUIStyle(GUI.skin.label);
            _labelStyle.fontSize = 14;
            _labelStyle.wordWrap = true;
            _smallStyle = new GUIStyle(GUI.skin.label);
            _smallStyle.fontSize = 12;
            _smallStyle.wordWrap = false;
            _bubbleStyle = new GUIStyle(GUI.skin.box);
            _bubbleStyle.fontSize = 18;
            _bubbleStyle.wordWrap = true;
            _bubbleStyle.alignment = TextAnchor.MiddleCenter;
            _hintStyle = new GUIStyle(GUI.skin.label);
            _hintStyle.fontSize = 12;
            _hintStyle.alignment = TextAnchor.MiddleCenter;
            _hintStyle.normal.textColor = new Color(0.82f, 0.86f, 0.95f, 1f);

            if (font != null)
            {
                _boxStyle.font = font;
                _labelStyle.font = font;
                _smallStyle.font = font;
                _bubbleStyle.font = font;
                _hintStyle.font = font;
            }
        }

        private void HandleGuiPointer()
        {
            Event e = Event.current;
            if (e == null) return;

            Vector2 mouse = e.mousePosition;
            bool overUi = _panelRect.Contains(mouse) || _bubbleRect.Contains(mouse);

            if (e.type == EventType.MouseDown && e.button == 0)
            {
                if (overUi) return;
                _down = true;
                _downPos = mouse;
                _lastMouse = mouse;
                _downTime = Time.timeSinceLevelLoad;
                _travel = 0f;
                _downPart = HitTestPart(mouse);
                e.Use();
            }
            else if (e.type == EventType.MouseDrag && _down)
            {
                _travel += Vector2.Distance(mouse, _lastMouse);
                _lastMouse = mouse;
                e.Use();
            }
            else if (e.type == EventType.MouseUp && _down)
            {
                _down = false;
                float held = Time.timeSinceLevelLoad - _downTime;
                float dist = Vector2.Distance(mouse, _downPos);
                float travel = Mathf.Max(_travel, dist);
                if (Time.timeSinceLevelLoad - _lastClickTime <= 0.4f && dist <= 18f)
                    _clickCount++;
                else
                    _clickCount = 1;
                _lastClickTime = Time.timeSinceLevelLoad;

                string gesture;
                if (travel >= 40f) gesture = "Stroke";
                else if (held >= 0.6f) gesture = "LongPress";
                else if (_clickCount >= 4) gesture = "RapidClick";
                else if (_clickCount == 2) gesture = "DoubleClick";
                else gesture = "Click";

                HandleTouch(_downPart, gesture, held, travel, _clickCount);
                e.Use();
            }
            _lastMouse = mouse;
        }

        // ------------------------------------------------------------------
        // diagnostics / controls
        // ------------------------------------------------------------------

        public void SetAiMode(bool on)
        {
            AiMode = on;
            if (_policy != null) _policy.AiMode = on;
        }

        public void ResetEmotion()
        {
            EnsureInit();
            _engine.Reset();
            ResetActiveShapes();
            _currentLine = "……（情绪已重置，重新开始吧）";
            _lastExpression = string.Empty;
            _lastShapeNote = "reset";
        }

        public string DescribeState()
        {
            EnsureInit();
            return string.Format(CultureInfo.InvariantCulture,
                "mode={0} status={1} expr={2} ({3}) line={4} | {5}",
                AiMode ? "AI" : "native", _status,
                _lastExpression.Length > 0 ? _lastExpression : "-", _lastShapeNote, _currentLine,
                _engine.FormatVector());
        }
    }
}