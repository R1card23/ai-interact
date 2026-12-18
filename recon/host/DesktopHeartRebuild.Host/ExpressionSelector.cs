using System.Globalization;
using DesktopHeart.Reconstructed;

namespace DesktopHeartRebuild.Host;

/// <summary>Mood decision for one turn. Expression is empty when the catalog offers nothing usable.</summary>
public sealed record MoodDecision(
    string Mood,
    string Expression,
    double Margin,
    string Reason,
    string ExpressionSource);

/// <summary>
/// Emotion values -> one primary mood + expression id.
/// Thresholds mirror sidecar/emotion_server.py DEFAULT_CONFIG["rule_rules"] so the host
/// switches faces on the same crossings as the rule tier. Where several thresholds hold at
/// once we pick the largest threshold margin (e.g. strong Crotch Stroke: aroused 0.45 beats
/// shy 0.075) instead of the fixed sidecar candidate order; rule-tier instructions themselves
/// still come from EmotionEngine.RuleActions and keep the sidecar order/cooldowns.
/// </summary>
public sealed class ExpressionSelector
{
    public double AngerThreshold { get; set; } = 0.55;
    public double ShyThreshold { get; set; } = 0.5;
    public double FatigueThreshold { get; set; } = 0.65;
    public double PleasureThreshold { get; set; } = 0.55;
    public double ArousalGate { get; set; } = 0.45;
    public double HappyValenceThreshold { get; set; } = 0.45;
    public double HappyArousalCeiling { get; set; } = 0.35;
    public double NegativeValenceThreshold { get; set; } = 0.45;

    private readonly EmotionEngine _engine;

    public ExpressionSelector(EmotionEngine engine)
    {
        _engine = engine ?? throw new ArgumentNullException(nameof(engine));
    }

    public MoodDecision Decide()
    {
        double anger = _engine["anger"];
        double shyness = _engine["shyness"];
        double fatigue = _engine["fatigue"];
        double pleasure = _engine["pleasure"];
        double arousal = _engine["arousal"];
        double valence = _engine["valence"];

        var candidates = new List<(string Mood, double Margin, string Reason)>();

        void Add(string mood, double value, double threshold, string dim)
        {
            if (value < threshold) return;
            candidates.Add((mood, value - threshold,
                string.Create(CultureInfo.InvariantCulture, $"{dim}={value:0.000}>={threshold:0.000}")));
        }

        Add("angry", anger, AngerThreshold, "anger");
        Add("shy", shyness, ShyThreshold, "shyness");
        Add("tired", fatigue, FatigueThreshold, "fatigue");
        if (pleasure >= PleasureThreshold && arousal >= ArousalGate)
        {
            double margin = Math.Min(pleasure - PleasureThreshold, arousal - ArousalGate);
            candidates.Add(("aroused", margin, string.Create(CultureInfo.InvariantCulture,
                $"pleasure={pleasure:0.000}>={PleasureThreshold:0.000}, arousal={arousal:0.000}>={ArousalGate:0.000}")));
        }
        if (valence >= HappyValenceThreshold && arousal < HappyArousalCeiling)
        {
            candidates.Add(("happy", valence - HappyValenceThreshold, string.Create(CultureInfo.InvariantCulture,
                $"valence={valence:0.000}>={HappyValenceThreshold:0.000}, arousal={arousal:0.000}<{HappyArousalCeiling:0.000}")));
        }
        if (valence <= -NegativeValenceThreshold)
        {
            candidates.Add(("angry", -valence - NegativeValenceThreshold, string.Create(CultureInfo.InvariantCulture,
                $"valence={valence:0.000}<=-{NegativeValenceThreshold:0.000}")));
        }

        string mood = "neutral";
        double best = double.NegativeInfinity;
        string reason = "below-thresholds";
        foreach ((string candidateMood, double margin, string candidateReason) in candidates)
        {
            if (margin > best)
            {
                best = margin;
                mood = candidateMood;
                reason = candidateReason;
            }
        }

        IReadOnlyList<string> available = _engine.AvailableExpressions;
        string? expression = _engine.PickExpression(mood);
        string source;
        if (expression is not null)
        {
            source = "keyword";
        }
        else if (available.Count == 0)
        {
            source = "none";
        }
        else if (mood == "neutral")
        {
            expression = FirstNeutral(available) ?? available[0];
            source = "neutral";
        }
        else
        {
            expression = FirstNeutral(available);
            source = expression is null ? "none" : "fallback";
        }

        return new MoodDecision(mood, expression ?? string.Empty, Math.Round(best == double.NegativeInfinity ? 0.0 : best, 4), reason, source);
    }

    private static string? FirstNeutral(IReadOnlyList<string> available)
    {
        foreach (string word in new[] { "normal", "default", "neutral" })
        {
            foreach (string id in available)
            {
                if (id.IndexOf(word, StringComparison.OrdinalIgnoreCase) >= 0)
                    return id;
            }
        }
        return null;
    }
}
