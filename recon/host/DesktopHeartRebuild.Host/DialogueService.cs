using System.Text.Json.Serialization;
using DesktopHeart.Reconstructed;

namespace DesktopHeartRebuild.Host;

/// <summary>
/// One host instruction. JSON shape stays aligned with the existing sidecar action kinds:
/// {"kind":"expression","id":"Shy","seconds":3.5} / {"kind":"say","text":"..."} /
/// {"kind":"mini_action","id":"fidget"} / {"kind":"dance"|"pose"|"reward_scene"|"tool", ...}.
/// Null fields are omitted from JSON.
/// </summary>
public sealed record HostInstruction(
    [property: JsonPropertyName("kind")] string Kind,
    [property: JsonPropertyName("id"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Id = null,
    [property: JsonPropertyName("text"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Text = null,
    [property: JsonPropertyName("seconds"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] double? Seconds = null,
    [property: JsonPropertyName("reason"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Reason = null,
    [property: JsonPropertyName("source"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Source = null)
{
    /// <summary>Action kinds the host executor/sidecar protocol understands.</summary>
    public static readonly string[] SupportedKinds =
    {
        "say", "expression", "dance", "pose", "reward_scene", "tool", "mini_action",
    };

    public static bool IsSupported(string? kind) => kind is not null && Array.IndexOf(SupportedKinds, kind) >= 0;
}

/// <summary>An instruction that was planned but not emitted because the action slot was busy.</summary>
public sealed record SkippedInstruction(
    [property: JsonPropertyName("kind")] string Kind,
    [property: JsonPropertyName("id")] string? Id,
    [property: JsonPropertyName("reason")] string Reason);

public sealed record TurnResult(
    [property: JsonPropertyName("version")] string Version,
    [property: JsonPropertyName("now")] double Now,
    [property: JsonPropertyName("touch")] TouchEvent Touch,
    [property: JsonPropertyName("mood")] string Mood,
    [property: JsonPropertyName("moodReason")] string MoodReason,
    [property: JsonPropertyName("expression")] string? Expression,
    [property: JsonPropertyName("snapshot")] IReadOnlyDictionary<string, double> Snapshot,
    [property: JsonPropertyName("delta")] IReadOnlyDictionary<string, double> Delta,
    [property: JsonPropertyName("instructions")] IReadOnlyList<HostInstruction> Instructions,
    [property: JsonPropertyName("skipped")] IReadOnlyList<SkippedInstruction> Skipped,
    [property: JsonPropertyName("nativeBlockedOutside")] bool NativeBlockedOutside,
    [property: JsonPropertyName("nativeGateOpenedDuringSay")] bool NativeGateOpenedDuringSay);

/// <summary>
/// Rule-driven host brain: TouchEvent -> EmotionEngine -> ExpressionSelector -> JSON instructions.
/// It re-implements the dialogue/expression/action selection locally (no LLM, no Unity API) and
/// reuses the reconstructed emotion core byte-for-byte (see Reconstructed/*.cs provenance).
///
/// Action-slot rule carried over from the previous plugin round: while a reward_scene is
/// occupied, dance/pose/mini_action instructions are skipped (recorded in Skipped) instead of
/// being queued or interrupting it; dialogue and expression still run.
/// </summary>
public sealed class DialogueService
{
    public const string Version = "host-dialogue-1.0";

    private static readonly IReadOnlyDictionary<string, string[]> s_lines = new Dictionary<string, string[]>(StringComparer.Ordinal)
    {
        ["neutral"] = new[]
        {
            "……どうしたの？ なにか用？",
            "ん、そこにいるのは分かってるよ。",
            "ちょっと休んでただけ。呼んだ？",
        },
        ["happy"] = new[]
        {
            "えへへ、なんだか今日はいい気分。",
            "ふふっ、その調子でいてくれると嬉しいな。",
            "ねえねえ、もっとお話ししようよ。",
        },
        ["shy"] = new[]
        {
            "んっ……ちょっと、急に触らないでよ。",
            "も、もう……そんなに見ないで。",
            "ばか……心の準備くらいさせてよ。",
        },
        ["angry"] = new[]
        {
            "もう、いい加減にしてよ！",
            "ふんっ、知らない。",
            "そんなにされたら怒るよ……？",
        },
        ["tired"] = new[]
        {
            "ふわぁ……ちょっと眠くなってきた。",
            "少しだけ休ませて……。",
            "うーん、集中できなくなってきたよ。",
        },
        ["aroused"] = new[]
        {
            "んっ……そんなにされると、変になっちゃうよ……。",
            "はぁ……っ、ちょっと待って……。",
            "そこは……だめ、って言ってるのに……。",
        },
    };

    private readonly EmotionEngine _engine;
    private readonly ExpressionSelector _selector;
    private readonly TakeoverPolicy _policy;
    private readonly ITtsSynthesizer _tts;
    private readonly Dictionary<string, int> _lineCursors = new(StringComparer.Ordinal);

    public DialogueService(
        EmotionEngine engine,
        ExpressionSelector? selector = null,
        TakeoverPolicy? policy = null,
        ITtsSynthesizer? tts = null)
    {
        _engine = engine ?? throw new ArgumentNullException(nameof(engine));
        _selector = selector ?? new ExpressionSelector(engine);
        _policy = policy ?? new TakeoverPolicy();
        _tts = tts ?? new SilentWavTtsStub();
    }

    public EmotionEngine Engine => _engine;

    public TakeoverPolicy Policy => _policy;

    public ITtsSynthesizer Tts => _tts;

    /// <summary>Set by the host while an exclusive reward_scene animation is playing.</summary>
    public bool RewardSceneBusy { get; set; }

    /// <summary>
    /// Runs one turn at logical time <paramref name="now"/> and returns the full decision.
    /// The same EmotionEngine instance keeps mood state across turns; decay happens inside ApplyEvents.
    /// </summary>
    public TurnResult BuildTurn(TouchEvent touch, double now, bool requestRewardScene = false)
    {
        if (touch is null) throw new ArgumentNullException(nameof(touch));
        touch = touch with { T = now };

        IReadOnlyDictionary<string, double> before = _engine.Snapshot();
        _engine.ApplyEvents(new[] { touch }, now);
        IReadOnlyDictionary<string, double> after = _engine.Snapshot();

        var delta = new Dictionary<string, double>(StringComparer.Ordinal);
        foreach (string key in EmotionEngine.Keys)
            delta[key] = Math.Round(after[key] - before[key], 3, MidpointRounding.ToEven);

        MoodDecision mood = _selector.Decide();
        var instructions = new List<HostInstruction>();
        var skipped = new List<SkippedInstruction>();

        // 1) reward_scene request owns the action slot for this turn if it is free.
        if (requestRewardScene)
        {
            if (RewardSceneBusy)
            {
                skipped.Add(new SkippedInstruction("reward_scene", "reward_scene_default", "mutex:reward_scene_busy"));
            }
            else
            {
                RewardSceneBusy = true;
                instructions.Add(new HostInstruction("reward_scene", Id: "reward_scene_default", Seconds: 6.0, Reason: "requested"));
            }
        }

        // 2) expression: rule-tier actions first (same semantics as sidecar RuleActions),
        //    otherwise the selector's mood expression.
        string? expression = null;
        List<RuleAction> ruleActions = _engine.RuleActions(now);
        bool emittedRuleExpression = false;
        foreach (RuleAction action in ruleActions)
        {
            if (action.Kind != "expression") continue;
            expression = action.Id;
            emittedRuleExpression = true;
            instructions.Add(new HostInstruction("expression", Id: action.Id, Seconds: action.Seconds, Reason: "rule-tier"));
        }
        if (!emittedRuleExpression && !string.IsNullOrEmpty(mood.Expression))
        {
            expression = mood.Expression;
            instructions.Add(new HostInstruction("expression", Id: mood.Expression, Seconds: 3.5,
                Reason: "mood:" + mood.Mood + ":" + mood.ExpressionSource));
        }

        // 3) say: emitted inside TakeoverPolicy.WithAiDialogue so the native-dialogue gate is
        //    open for exactly the duration of our presentation call.
        (string text, int lineIndex) = PickLine(mood.Mood);
        HostInstruction? sayInstruction = null;
        bool gateOpenedDuringSay = false;
        _policy.WithAiDialogue(() =>
        {
            gateOpenedDuringSay = !_policy.BlockNative;
            sayInstruction = new HostInstruction("say", Id: $"line_{mood.Mood}_{lineIndex}", Text: text,
                Reason: "mood:" + mood.Mood, Source: "local-linebank");
        });
        instructions.Add(sayInstruction!);

        // 4) motion plan: one primary action for the current mood, skipped while reward_scene is busy.
        (string Kind, string Id)? plan = mood.Mood switch
        {
            "shy" => ("mini_action", "fidget"),
            "angry" => ("mini_action", "turn_away"),
            "tired" => ("mini_action", "doze_off"),
            "happy" => ("dance", "dance_happy"),
            "aroused" => ("pose", "pose_aroused"),
            _ => null,
        };
        if (plan is { } p)
        {
            if (RewardSceneBusy)
                skipped.Add(new SkippedInstruction(p.Kind, p.Id, "mutex:reward_scene_busy"));
            else
                instructions.Add(new HostInstruction(p.Kind, Id: p.Id, Seconds: 4.0, Reason: "mood:" + mood.Mood));
        }

        return new TurnResult(
            Version,
            now,
            touch,
            mood.Mood,
            mood.Reason,
            expression,
            after,
            delta,
            instructions,
            skipped,
            _policy.BlockNative,
            gateOpenedDuringSay);
    }

    /// <summary>Full reset: emotion baseline, router history, reward_scene slot and line cursors.</summary>
    public void Reset()
    {
        _engine.Reset();
        RewardSceneBusy = false;
        _lineCursors.Clear();
    }

    /// <summary>Clears only the action-slot busy flag (e.g. when the reward_scene animation finishes).</summary>
    public void ReleaseRewardScene() => RewardSceneBusy = false;

    private (string Text, int Index) PickLine(string mood)
    {
        string key = s_lines.ContainsKey(mood) ? mood : "neutral";
        string[] bank = s_lines[key];
        int cursor = _lineCursors.TryGetValue(key, out int c) ? c : 0;
        string line = bank[cursor % bank.Length];
        _lineCursors[key] = cursor + 1;
        return (line, cursor);
    }
}
