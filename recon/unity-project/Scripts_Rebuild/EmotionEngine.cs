using System;
using System.Collections.Generic;
using System.Linq;
using System.Globalization;

namespace DesktopHeart.Reconstructed
{

/// <summary>
/// Tunables copied from sidecar/emotion_server.py DEFAULT_CONFIG["emotion"] / ["expressions"] / ["rule_rules"].
/// Values are plain data so the clean-room engine can be compared against a sidecar config diff.
/// </summary>
public sealed class EmotionScale
{
    public double HeldSecondsFull { get; set; } = 1.5;
    public double TravelPixelsFull { get; set; } = 300.0;
    public double ClicksFull { get; set; } = 8.0;
    public double RepeatWindowSeconds { get; set; } = 8.0;
    public double RepeatSoftCap { get; set; } = 8.0;
    public double Clamp { get; set; } = 1.0;
}

public sealed class RuleThresholds
{
    public double AngerThreshold { get; set; } = 0.55;
    public double ShyThreshold { get; set; } = 0.5;
    public double PleasureThreshold { get; set; } = 0.55;
    public double FatigueThreshold { get; set; } = 0.65;
    public double RuleCooldownSeconds { get; set; } = 4.0;
}

public sealed class EmotionConfig
{
    public Dictionary<string, double> Base { get; } = new(StringComparer.Ordinal)
    {
        ["valence"] = 0.0, ["arousal"] = 0.1, ["affection"] = 0.3, ["trust"] = 0.4,
        ["shyness"] = 0.1, ["anger"] = 0.0, ["pain"] = 0.0, ["pleasure"] = 0.1,
        ["fatigue"] = 0.0, ["energy"] = 0.8,
    };

    public Dictionary<string, double> DecaySeconds { get; } = new(StringComparer.Ordinal)
    {
        ["valence"] = 120, ["arousal"] = 45, ["affection"] = 900, ["trust"] = 1200,
        ["shyness"] = 60, ["anger"] = 40, ["pain"] = 30, ["pleasure"] = 40,
        ["fatigue"] = 300, ["energy"] = 600,
    };

    public Dictionary<string, Dictionary<string, double>> Parts { get; } = new(StringComparer.Ordinal)
    {
        ["Head"] = new(StringComparer.Ordinal) { ["affection"] = 0.35, ["shyness"] = 0.18, ["valence"] = 0.12, ["pleasure"] = 0.05 },
        ["Hair"] = new(StringComparer.Ordinal) { ["affection"] = 0.2, ["shyness"] = 0.1, ["valence"] = 0.08 },
        ["Face"] = new(StringComparer.Ordinal) { ["affection"] = 0.25, ["shyness"] = 0.25, ["valence"] = 0.1 },
        ["Chest"] = new(StringComparer.Ordinal) { ["arousal"] = 0.3, ["pleasure"] = 0.25, ["shyness"] = 0.15 },
        ["Breast"] = new(StringComparer.Ordinal) { ["arousal"] = 0.4, ["pleasure"] = 0.35, ["shyness"] = 0.2 },
        ["Belly"] = new(StringComparer.Ordinal) { ["arousal"] = 0.2, ["shyness"] = 0.15, ["pleasure"] = 0.1 },
        ["Waist"] = new(StringComparer.Ordinal) { ["arousal"] = 0.15, ["shyness"] = 0.15 },
        ["Crotch"] = new(StringComparer.Ordinal) { ["arousal"] = 0.5, ["pleasure"] = 0.45, ["shyness"] = 0.2 },
        ["Buttocks"] = new(StringComparer.Ordinal) { ["arousal"] = 0.3, ["pleasure"] = 0.25, ["shyness"] = 0.2 },
        ["Butt"] = new(StringComparer.Ordinal) { ["arousal"] = 0.3, ["pleasure"] = 0.25, ["shyness"] = 0.2 },
        ["Thigh"] = new(StringComparer.Ordinal) { ["arousal"] = 0.2, ["pleasure"] = 0.15, ["shyness"] = 0.15 },
        ["Leg"] = new(StringComparer.Ordinal) { ["arousal"] = 0.1, ["pleasure"] = 0.08, ["shyness"] = 0.12 },
        ["Hand"] = new(StringComparer.Ordinal) { ["affection"] = 0.2, ["shyness"] = 0.1, ["pleasure"] = 0.1 },
        ["Back"] = new(StringComparer.Ordinal) { ["affection"] = 0.15, ["shyness"] = 0.08, ["pleasure"] = 0.08 },
        ["Arm"] = new(StringComparer.Ordinal) { ["affection"] = 0.15, ["shyness"] = 0.1, ["pleasure"] = 0.05 },
    };

    public Dictionary<string, double> DefaultPart { get; } = new(StringComparer.Ordinal)
    {
        ["valence"] = 0.05, ["pleasure"] = 0.05,
    };

    public Dictionary<string, Dictionary<string, double>> Gestures { get; } = new(StringComparer.Ordinal)
    {
        ["Click"] = new(StringComparer.Ordinal) { ["arousal"] = 0.06, ["pleasure"] = 0.05 },
        ["DoubleClick"] = new(StringComparer.Ordinal) { ["arousal"] = 0.08, ["pleasure"] = 0.07, ["shyness"] = 0.03 },
        ["LongPress"] = new(StringComparer.Ordinal) { ["affection"] = 0.05, ["shyness"] = 0.06, ["arousal"] = 0.05 },
        ["Stroke"] = new(StringComparer.Ordinal) { ["arousal"] = 0.1, ["pleasure"] = 0.1, ["shyness"] = 0.05 },
        ["RapidClick"] = new(StringComparer.Ordinal) { ["arousal"] = 0.08, ["pleasure"] = 0.05, ["anger"] = -0.02 },
    };

    public EmotionScale Scale { get; } = new();

    public Dictionary<string, List<string>> ExpressionKeywords { get; } = new(StringComparer.Ordinal)
    {
        ["angry"] = new() { "angry", "displeased", "pout", "anger" },
        ["shy"] = new() { "shy", "blush" },
        ["happy"] = new() { "smile", "happy", "joy" },
        ["aroused"] = new() { "aroused", "lewd", "nearclimax", "climax" },
        ["tired"] = new() { "tired", "exhausted", "sleepy" },
        ["surprised"] = new() { "surprised", "surprise" },
    };

    public RuleThresholds Rules { get; } = new();

    // DEFAULT_CONFIG["llm"] fields that affect engine-side queues/history.
    public int MaxEventsPerCall { get; set; } = 12;
    public int HistorySize { get; set; } = 10;
}

/// <summary>Rule-tier action shape, matching {"kind":"expression","id":...,"seconds":3.5}.</summary>
public sealed record RuleAction(string Kind, string Id, double Seconds);

/// <summary>
/// Ten-dimensional affect state: valence, arousal, affection, trust, shyness,
/// anger, pain, pleasure, fatigue, energy.
/// Per-dimension decay is exponential toward baseline with dt capped at 30s per
/// call, exactly like the sidecar. Touch impulses scale with held/travel/clicks,
/// add the part vector and gesture vector, then same-part repeats in the 8s
/// window add overstimulation (fatigue up, valence down, anger up).
/// </summary>
public sealed class EmotionEngine
{
    public const string Version = "clean-room-csharp-1.0";

    public static readonly string[] Keys =
    {
        "valence", "arousal", "affection", "trust", "shyness",
        "anger", "pain", "pleasure", "fatigue", "energy",
    };

    private static readonly Dictionary<string, double> s_empty = new(StringComparer.Ordinal);
    private readonly Dictionary<string, double> _values;
    private readonly Dictionary<string, double> _base;
    private readonly Dictionary<string, double> _ruleCooldown = new(StringComparer.Ordinal);
    private readonly List<TouchEvent> _pendingLlmEvents = new();
    private readonly List<string> _availableExpressions = new();
    private readonly EmotionConfig _config;
    private double _lastUpdate;

    public TouchRouter Router { get; }
    public List<ChatMessage> History { get; } = new();

    public EmotionEngine(EmotionConfig? config = null, double now = 0.0, IEnumerable<string>? availableExpressions = null)
    {
        _config = config ?? new EmotionConfig();
        _base = new Dictionary<string, double>(StringComparer.Ordinal);
        _values = new Dictionary<string, double>(StringComparer.Ordinal);
        foreach (string key in Keys)
        {
            double b = _config.Base.TryGetValue(key, out double v) ? v : 0.0;
            _base[key] = b;
            _values[key] = ClampValue(b);
        }
        _lastUpdate = now;
        Router = new TouchRouter(_config.Scale.RepeatWindowSeconds);
        if (availableExpressions is not null)
            SetAvailableExpressions(availableExpressions);
    }

    public double this[string key] => _values[key];

    public IReadOnlyDictionary<string, double> Values => _values;

    public IReadOnlyDictionary<string, double> Base => _base;

    public IReadOnlyList<TouchEvent> PendingLlmEvents => _pendingLlmEvents;

    public IReadOnlyList<string> AvailableExpressions => _availableExpressions;

    /// <summary>Sidecar clamp(): non-finite input becomes 0 before clamping.</summary>
    public static double ClampValue(double value, double lo = -1.0, double hi = 1.0)
    {
        if (double.IsNaN(value) || double.IsInfinity(value))
            return 0.0;
        return Math.Max(lo, Math.Min(hi, value));
    }

    public void SetAvailableExpressions(IEnumerable<string> ids)
    {
        _availableExpressions.Clear();
        foreach (string id in ids)
            if (!string.IsNullOrEmpty(id))
                _availableExpressions.Add(id);
    }

    /// <summary>Exponential decay toward baseline; dt is clamped to [0, 30] like the sidecar.</summary>
    public void Decay(double now)
    {
        double dt = Math.Max(0.0, Math.Min(now - _lastUpdate, 30.0));
        _lastUpdate = now;
        foreach (string key in Keys)
        {
            double tau = _config.DecaySeconds.TryGetValue(key, out double t) ? t : 60.0;
            if (tau > 0.0)
                _values[key] = _base[key] + (_values[key] - _base[key]) * Math.Exp(-dt / tau);
        }
    }

    /// <summary>Applies an LLM-provided emotion_delta with optional gain.</summary>
    public void ApplyDelta(IReadOnlyDictionary<string, double>? delta, double gain = 1.0)
    {
        if (delta is null) return;
        foreach (KeyValuePair<string, double> kv in delta)
        {
            if (!_values.ContainsKey(kv.Key)) continue;
            _values[kv.Key] = ClampValue(_values[kv.Key] + ClampValue(kv.Value) * gain);
        }
    }

    /// <summary>
    /// Applies one tick's touch events at the same logical time. Mirrors
    /// apply_events(): one decay first, then each event's impulse and repeat check.
    /// </summary>
    public void ApplyEvents(IEnumerable<TouchEvent>? events, double now)
    {
        Decay(now);
        EmotionScale scale = _config.Scale;
        double clampV = scale.Clamp;
        double heldFull = scale.HeldSecondsFull == 0.0 ? 1.5 : scale.HeldSecondsFull;
        double travelFull = scale.TravelPixelsFull == 0.0 ? 300.0 : scale.TravelPixelsFull;
        double clicksFull = scale.ClicksFull == 0.0 ? 8.0 : scale.ClicksFull;
        double softCap = scale.RepeatSoftCap;
        int maxEvents = Math.Max(1, _config.MaxEventsPerCall);

        if (events is null) return;
        foreach (TouchEvent ev in events)
        {
            if (ev is null) continue;
            string part = ev.Part ?? string.Empty;
            string gesture = ev.Gesture ?? string.Empty;
            double held = Math.Max(0.0, ev.Held);
            double travel = Math.Max(0.0, ev.Travel);
            int clicks = Math.Max(0, ev.Clicks);

            double intensity = 1.0;
            intensity += 0.5 * Math.Min(1.0, held / heldFull);
            intensity += 0.25 * Math.Min(1.0, travel / travelFull);
            intensity += 0.15 * Math.Min(1.0, clicks / clicksFull);
            intensity = Math.Min(intensity, 2.5);

            Dictionary<string, double> partVec = _config.Parts.TryGetValue(part, out var pv) ? pv : _config.DefaultPart;
            Dictionary<string, double> gestVec = _config.Gestures.TryGetValue(gesture, out var gv) ? gv : s_empty;
            var vec = new Dictionary<string, double>(StringComparer.Ordinal);
            foreach (Dictionary<string, double> src in new[] { partVec, gestVec })
            {
                foreach (KeyValuePair<string, double> kv in src)
                {
                    if (_values.ContainsKey(kv.Key))
                        vec[kv.Key] = (vec.TryGetValue(kv.Key, out double old) ? old : 0.0) + kv.Value;
                }
            }
            foreach (KeyValuePair<string, double> kv in vec)
                _values[kv.Key] = ClampValue(_values[kv.Key] + kv.Value * intensity, -clampV, clampV);

            // Router records the event and prunes entries older than repeatWindow.
            int same = Router.Record(ev, now);
            if (same > softCap)
            {
                double over = Math.Min(1.0, (same - softCap) / Math.Max(1.0, softCap));
                _values["fatigue"] = ClampValue(_values["fatigue"] + 0.08 * over, -clampV, clampV);
                _values["valence"] = ClampValue(_values["valence"] - 0.05 * over, -clampV, clampV);
                _values["anger"] = ClampValue(_values["anger"] + 0.03 * over, -clampV, clampV);
            }

            _pendingLlmEvents.Add(ev);
            if (_pendingLlmEvents.Count > maxEvents)
                _pendingLlmEvents.RemoveRange(0, _pendingLlmEvents.Count - maxEvents);
        }
    }

    /// <summary>Returns queued LLM events and clears the queue (sidecar /tick worker semantics).</summary>
    public IReadOnlyList<TouchEvent> TakePendingLlmEvents()
    {
        TouchEvent[] events = _pendingLlmEvents.ToArray();
        _pendingLlmEvents.Clear();
        return events;
    }

    /// <summary>First available expression whose id contains any keyword, case-insensitively.</summary>
    public string? PickExpression(string moodKey)
    {
        if (!_config.ExpressionKeywords.TryGetValue(moodKey, out List<string>? keywords))
            keywords = null;
        if (_availableExpressions.Count == 0 || keywords is null)
            return null;
        foreach (string keyword in keywords)
        {
            foreach (string expression in _availableExpressions)
            {
                if (expression.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0)
                    return expression;
            }
        }
        return null;
    }

    /// <summary>
    /// Rule-tier threshold expressions with per-mood 4s cooldown, matching
    /// EmotionEngine.rule_actions in the sidecar (including its candidate order
    /// and the negative-valence angry check).
    /// </summary>
    public List<RuleAction> RuleActions(double now)
    {
        var actions = new List<RuleAction>();
        RuleThresholds rules = _config.Rules;
        double cooldown = rules.RuleCooldownSeconds;
        var candidates = new List<(string Mood, string Dim, double Threshold)>
        {
            ("angry", "anger", rules.AngerThreshold),
            ("shy", "shyness", rules.ShyThreshold),
            ("tired", "fatigue", rules.FatigueThreshold),
        };
        if (_values["pleasure"] >= rules.PleasureThreshold && _values["arousal"] >= 0.45)
            candidates.Add(("aroused", "pleasure", rules.PleasureThreshold));
        if (_values["valence"] >= 0.45 && _values["arousal"] < 0.35)
            candidates.Add(("happy", "valence", 0.45));
        if (_values["valence"] <= -0.45)
            candidates.Add(("angry", "valence", -0.45));

        foreach ((string mood, string dim, double threshold) in candidates)
        {
            // Deliberately identical to the Python sidecar's two checks.
            if (dim == "valence" && threshold < 0 && _values[dim] > threshold)
                continue;
            if (_values[dim] < threshold)
                continue;
            double until = _ruleCooldown.TryGetValue(mood, out double u) ? u : 0.0;
            if (now < until)
                continue;
            string? expression = PickExpression(mood);
            if (expression is not null)
            {
                actions.Add(new RuleAction("expression", expression, 3.5));
                _ruleCooldown[mood] = now + cooldown;
            }
        }
        return actions;
    }

    /// <summary>Rounded snapshot for wire/report comparison (sidecar rounds to 3 decimals).</summary>
    public IReadOnlyDictionary<string, double> Snapshot()
    {
        var snap = new Dictionary<string, double>(StringComparer.Ordinal);
        foreach (string key in Keys)
            snap[key] = Math.Round(ClampValue(_values[key]), 3, MidpointRounding.ToEven);
        return snap;
    }

    /// <summary>
    /// Sidecar /reset: restore baseline, clear pending LLM events, cooldown and
    /// history. Recent-event repetition history and available expressions stay.
    /// </summary>
    public void Reset()
    {
        foreach (string key in Keys)
            _values[key] = _base[key];
        _pendingLlmEvents.Clear();
        _ruleCooldown.Clear();
        History.Clear();
    }

    public string FormatVector()
    {
        return string.Join(" ", Keys.Select(k =>
            string.Format(CultureInfo.InvariantCulture, "{0}={1:0.000}", k, _values[k])));
    }
}
}