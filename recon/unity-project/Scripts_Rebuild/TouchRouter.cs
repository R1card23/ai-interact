using System;
using System.Collections.Generic;
using System.Linq;
using System.Globalization;

namespace DesktopHeart.Reconstructed
{

/// <summary>
/// Clean-room C# equivalent of sidecar/emotion_server.py (TouchEvent, TouchRouter).
/// A touch event mirrors the JSON sent by the plugin:
/// {"part":"Head","gesture":"Stroke","held":1.5,"travel":300,"clicks":8,"t":0.0}.
/// </summary>
public sealed record TouchEvent(
    string Part,
    string Gesture,
    double Held = 0.0,
    double Travel = 0.0,
    int Clicks = 0,
    double T = 0.0);

/// <summary>Per-part counters used by the self-test and diagnostics.</summary>
public sealed record PartTouchStats(string Part, int Total, int InRepeatWindow);

/// <summary>
/// Owns the event log, the recent-events window and same-part repetition counting.
/// The window semantics match the sidecar: an event stays in the window while
/// now - eventTime &lt;= repeatWindowSeconds, and the just-recorded event is included
/// in the returned same-part count.
/// </summary>
public sealed class TouchRouter
{
    private readonly object _gate = new();
    private readonly List<TouchEvent> _events = new();
    private readonly List<(double Time, string Part)> _recent = new();
    private readonly Dictionary<string, int> _totals = new(StringComparer.Ordinal);

    public double RepeatWindowSeconds { get; }
    public int MaxHistory { get; }

    public TouchRouter(double repeatWindowSeconds = 8.0, int maxHistory = 1000)
    {
        if (repeatWindowSeconds < 0)
            throw new ArgumentOutOfRangeException(nameof(repeatWindowSeconds));
        if (maxHistory <= 0)
            throw new ArgumentOutOfRangeException(nameof(maxHistory));
        RepeatWindowSeconds = repeatWindowSeconds;
        MaxHistory = maxHistory;
    }

    /// <summary>Records an event and returns how many events for the same part are inside the repeat window.</summary>
    public int Record(TouchEvent touch, double now)
    {
        if (touch is null) throw new ArgumentNullException(nameof(touch));
        string part = touch.Part ?? string.Empty;
        lock (_gate)
        {
            _events.Add(touch);
            if (_events.Count > MaxHistory)
                _events.RemoveRange(0, _events.Count - MaxHistory);

            _totals[part] = _totals.TryGetValue(part, out int total) ? total + 1 : 1;
            _recent.Add((now, part));
            PruneRecent(now);
            return _recent.Count(r => string.Equals(r.Part, part, StringComparison.Ordinal));
        }
    }

    public int CountInWindow(string part, double now)
    {
        lock (_gate)
        {
            PruneRecent(now);
            return _recent.Count(r => string.Equals(r.Part, part, StringComparison.Ordinal));
        }
    }

    public IReadOnlyList<TouchEvent> Snapshot()
    {
        lock (_gate) return _events.ToArray();
    }

    public IReadOnlyList<PartTouchStats> GetStats(double now)
    {
        lock (_gate)
        {
            PruneRecent(now);
            return _totals
                .OrderBy(kv => kv.Key, StringComparer.Ordinal)
                .Select(kv => new PartTouchStats(
                    kv.Key,
                    kv.Value,
                    _recent.Count(r => string.Equals(r.Part, kv.Key, StringComparison.Ordinal))))
                .ToArray();
        }
    }

    public void Reset()
    {
        lock (_gate)
        {
            _events.Clear();
            _recent.Clear();
            _totals.Clear();
        }
    }

    private void PruneRecent(double now)
    {
        // Sidecar keeps entries while now - t <= window (inclusive boundary).
        _recent.RemoveAll(r => now - r.Time > RepeatWindowSeconds);
    }

    public override string ToString() =>
        string.Format(CultureInfo.InvariantCulture, "TouchRouter(events={0}, window={1}s)", _events.Count, RepeatWindowSeconds);
}
}