using System.Text.Json;

namespace DesktopHeart.Reconstructed;

internal static class Program
{
    private static int _passed;
    private static int _failed;

    private static int Main()
    {
        Console.WriteLine("DesktopHeart.Reconstructed self-test (no Unity / no network)");
        Console.WriteLine("Engine: " + EmotionEngine.Version);
        Console.WriteLine();

        TestBaselineAndTouchImpulse();
        TestDecay();
        TestRepetitionAndTouchRouter();
        TestRuleTier();
        TestClampingAndFallback();
        TestTakeoverPolicy();
        TestUrlNormalization();
        TestChatRequest();
        TestQueueAndReset();

        Console.WriteLine();
        Console.WriteLine($"SELFTEST {(_failed == 0 ? "PASS" : "FAIL")} assertions={_passed} failed={_failed}");
        return _failed == 0 ? 0 : 1;
    }

    private static void Check(bool condition, string name, string? detail = null)
    {
        if (condition)
        {
            _passed++;
            Console.WriteLine("PASS  " + name);
            return;
        }
        _failed++;
        Console.WriteLine("FAIL  " + name + (detail is null ? string.Empty : " | " + detail));
    }

    private static void Near(double actual, double expected, double eps, string name)
    {
        Check(Math.Abs(actual - expected) <= eps, name,
            $"actual={actual:R} expected={expected:R} eps={eps:R}");
    }

    private static EmotionConfig DefaultConfig() => new();

    private static TouchEvent StrongHeadStroke() =>
        new("Head", "Stroke", Held: 1.5, Travel: 300.0, Clicks: 8, T: 0.0);

    private static EmotionEngine StrongEngine(params string[] expressions)
    {
        return new EmotionEngine(DefaultConfig(), now: 0.0, availableExpressions: expressions);
    }

    private static void TestBaselineAndTouchImpulse()
    {
        Console.WriteLine("-- baseline / touch impulse --");
        var engine = new EmotionEngine(now: 0.0);
        Check(EmotionEngine.Keys.Length == 10, "vector has 10 dimensions");
        Check(engine.Values.Count == 10, "engine initialises 10 values");
        Near(engine["affection"], 0.3, 1e-12, "baseline affection=0.3");
        Near(engine["energy"], 0.8, 1e-12, "baseline energy=0.8");
        Near(engine["anger"], 0.0, 1e-12, "baseline anger=0.0");

        double before = engine["affection"];
        var click = new TouchEvent("Head", "Click", Held: 0.6, Travel: 12.0, Clicks: 1);
        engine.ApplyEvents(new[] { click }, now: 0.0);
        // intensity = 1 + 0.5*(0.6/1.5) + 0.25*(12/300) + 0.15*(1/8) = 1.22875
        double intensity = 1.0 + 0.5 * (0.6 / 1.5) + 0.25 * (12.0 / 300.0) + 0.15 * (1.0 / 8.0);
        Near(intensity, 1.22875, 1e-12, "held/travel/clicks intensity formula");
        Check(engine["affection"] > before, "Head click raises affection");
        Near(engine["affection"], 0.3 + 0.35 * intensity, 1e-9, "Head click affection impulse exact");
        Check(engine.Router.CountInWindow("Head", 0.0) == 1, "TouchRouter recorded Head event");

        var strong = new EmotionEngine(now: 0.0);
        strong.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        // intensity = 1 + 0.5 + 0.25 + 0.15 = 1.9 (below the 2.5 cap)
        Near(strong["affection"], 0.3 + 0.35 * 1.9, 1e-9, "strong Head Stroke affection impulse");
        Near(strong["shyness"], 0.1 + (0.18 + 0.05) * 1.9, 1e-9, "Head + Stroke shyness impulse");
        Near(strong["valence"], 0.0 + 0.12 * 1.9, 1e-9, "Head valence impulse");
        Check(strong.PendingLlmEvents.Count == 1, "touch event queued for LLM");
    }

    private static void TestDecay()
    {
        Console.WriteLine("-- exponential decay toward baseline --");
        var decayed = StrongEngine();
        decayed.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        double shyBefore = decayed["shyness"];
        decayed.Decay(30.0);
        double expected = 0.1 + (shyBefore - 0.1) * Math.Exp(-30.0 / 60.0);
        Near(decayed["shyness"], expected, 1e-9, "shyness decay over 30s uses tau=60s");

        var capped = StrongEngine();
        capped.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        capped.Decay(1000.0); // dt is capped at 30 seconds
        Near(capped["shyness"], expected, 1e-9, "decay dt capped at 30s");
        Near(capped["affection"], 0.3 + 0.35 * 1.9 * Math.Exp(-30.0 / 900.0), 1e-9, "affection tau=900s decay");

        var backwards = StrongEngine();
        backwards.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        double shyAtZero = backwards["shyness"];
        backwards.Decay(-10.0); // negative dt becomes 0
        Near(backwards["shyness"], shyAtZero, 1e-12, "negative dt does not decay");

        var longRun = new EmotionEngine(now: 0.0);
        longRun.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        for (int i = 0; i < 600; i++)
            longRun.Decay((i + 1) * 30.0);
        Near(longRun["shyness"], 0.1, 1e-6, "many decay ticks converge to baseline");
    }

    private static void TestRepetitionAndTouchRouter()
    {
        Console.WriteLine("-- same-part repetition / router window --");
        var router = new TouchRouter(8.0);
        int last = 0;
        for (int i = 0; i < 9; i++)
            last = router.Record(new TouchEvent("Head", "Click"), now: 0.0);
        Check(last == 9, "router returns 9 for the ninth same-part touch", "got=" + last);
        Check(router.CountInWindow("Head", 8.0) == 9, "repeat window boundary is inclusive");
        Check(router.CountInWindow("Head", 8.0001) == 0, "events older than window are pruned");
        Check(router.CountInWindow("Face", 0.0) == 0, "per-part counts are isolated");

        var engine = new EmotionEngine(now: 0.0);
        for (int i = 0; i < 9; i++)
            engine.ApplyEvents(new[] { new TouchEvent("Head", "Click") }, now: 0.0);
        // 9th event: same=9 > soft cap 8; over = 1/8; fatigue += 0.08 * 0.125 = 0.01
        Near(engine["fatigue"], 0.01, 1e-12, "ninth repeat adds fatigue 0.01");
        Check(engine.Router.CountInWindow("Head", 0.0) == 9, "engine/router repeat count stays in sync");

        var tenth = new EmotionEngine(now: 0.0);
        for (int i = 0; i < 10; i++)
            tenth.ApplyEvents(new[] { new TouchEvent("Head", "Click") }, now: 0.0);
        Near(tenth["fatigue"], 0.03, 1e-12, "tenth repeat accumulates fatigue over=0.25");
    }

    private static void TestRuleTier()
    {
        Console.WriteLine("-- rule tier expression switching --");
        var engine = StrongEngine("Normal", "Smile", "Shy", "Angry", "Tired", "Aroused", "Happy");
        engine.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        Check(engine["shyness"] >= 0.5, "strong Head Stroke crosses shy threshold");
        Check(engine.PickExpression("shy") == "Shy", "shy keyword resolves to Shy expression");

        List<RuleAction> actions = engine.RuleActions(0.0);
        Check(actions.Count == 1, "one rule action on first threshold crossing", "count=" + actions.Count);
        Check(actions.Any(a => a.Kind == "expression" && a.Id == "Shy" && Math.Abs(a.Seconds - 3.5) < 1e-12),
            "rule emits expression Shy for 3.5s");
        Check(engine.RuleActions(1.0).Count == 0, "rule cooldown suppresses re-trigger at t=1");
        List<RuleAction> afterCooldown = engine.RuleActions(4.0);
        Check(afterCooldown.Count == 1 && afterCooldown.Any(a => a.Id == "Shy"),
            "cooldown boundary t=4 is eligible again");

        var noAvail = new EmotionEngine(now: 0.0);
        noAvail.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        Check(noAvail.RuleActions(0.0).Count == 0, "no expression database means no rule action");

        var face = StrongEngine("Normal", "Shy");
        face.ApplyEvents(new[] { new TouchEvent("Face", "Stroke", Held: 0.6, Travel: 60, Clicks: 1) }, now: 0.0);
        Check(face["shyness"] > 0.1, "Face Stroke also raises shyness");
        Check(face.RuleActions(0.0).Count == 0, "below-threshold Face touch emits no rule action");

        var crotch = StrongEngine("Normal", "Shy", "Aroused");
        crotch.ApplyEvents(new[] { new TouchEvent("Crotch", "Stroke", Held: 1.5, Travel: 300, Clicks: 8) }, now: 0.0);
        List<RuleAction> crotchActions = crotch.RuleActions(0.0);
        Check(crotchActions.Any(a => a.Id == "Shy"), "Crotch Stroke can trigger Shy");
        Check(crotchActions.Any(a => a.Id == "Aroused"), "Crotch Stroke triggers Aroused rule");
    }

    private static void TestClampingAndFallback()
    {
        Console.WriteLine("-- clamp / unknown part fallback / delta --");
        var delta = new EmotionEngine(now: 0.0);
        delta.ApplyDelta(new Dictionary<string, double> { ["affection"] = 5.0, ["shyness"] = double.NaN, ["unknown"] = 1.0 });
        Near(delta["affection"], 1.0, 1e-12, "apply_delta clamps positive overflow to +1");
        Near(delta["shyness"], 0.1, 1e-12, "apply_delta treats NaN as 0");
        Check(!delta.Values.ContainsKey("unknown"), "apply_delta ignores unknown dimensions");

        var fallback = new EmotionEngine(now: 0.0);
        fallback.ApplyEvents(new[] { new TouchEvent("Tail", "Unknown", Held: 0, Travel: 0, Clicks: 0) }, now: 0.0);
        Near(fallback["valence"], 0.05, 1e-12, "unknown part uses default_part valence");
        Near(fallback["pleasure"], 0.15, 1e-12, "unknown part uses default_part pleasure");

        var negative = new EmotionEngine(now: 0.0);
        negative.ApplyEvents(new[] { new TouchEvent("Head", "Click", Held: -5, Travel: -20, Clicks: -2) }, now: 0.0);
        Near(negative["affection"], 0.3 + 0.35 * 1.0, 1e-12, "negative held/travel/clicks clamp to zero");

        var capped = new EmotionEngine(now: 0.0);
        for (int i = 0; i < 5; i++)
            capped.ApplyEvents(new[] { new TouchEvent("Crotch", "Stroke") }, now: 100.0 * i);
        Check(capped["arousal"] <= 1.0 && capped["arousal"] >= -1.0, "arousal remains inside [-1,1]");
        Check(capped["pleasure"] <= 1.0 && capped["pleasure"] >= -1.0, "pleasure remains inside [-1,1]");
    }

    private static void TestTakeoverPolicy()
    {
        Console.WriteLine("-- takeover / native suppression policy --");
        var policy = new TakeoverPolicy();
        Check(policy.BlockNative, "AiMode && SuppressNative blocks native by default");
        Check(!policy.RunNative, "Harmony prefix would skip native by default");

        policy.AllowAiDialogue = true;
        Check(!policy.BlockNative, "AllowAiDialogue lets the AI's own dialogue pass");
        policy.AllowAiDialogue = false;

        bool during = false;
        bool after = true;
        policy.WithAiDialogue(() =>
        {
            during = policy.BlockNative;
        });
        after = policy.BlockNative;
        Check(!during, "WithAiDialogue opens the gate inside the callback");
        Check(after, "WithAiDialogue restores BlockNative afterwards");

        policy.AiMode = false;
        Check(!policy.BlockNative, "AiMode off leaves native behaviour untouched");
        policy.AiMode = true;
        policy.SuppressNative = false;
        Check(!policy.BlockNative, "SuppressNative off leaves native voice/dialogue untouched");
        policy.SuppressNative = true;
        Check(policy.BlockNative, "both switches on block again");

        policy.AllowAiDialogue = true;
        policy.WithAiDialogue(() => Check(policy.AllowAiDialogue, "nested callback runs with gate open"));
        Check(policy.AllowAiDialogue, "previous AllowAiDialogue=true is restored, not forced false");
    }

    private static void TestUrlNormalization()
    {
        Console.WriteLine("-- Chat Completions URL normalisation --");
        var cases = new (string Input, string Expected)[]
        {
            ("https://api.openai.com/v1", "https://api.openai.com/v1/chat/completions"),
            ("https://api.openai.com/v1/", "https://api.openai.com/v1/chat/completions"),
            ("http://127.0.0.1:1234", "http://127.0.0.1:1234/v1/chat/completions"),
            ("http://127.0.0.1:1234/", "http://127.0.0.1:1234/v1/chat/completions"),
            ("https://example.com/chat/completions", "https://example.com/chat/completions"),
            ("https://example.com/v1/chat/completions/", "https://example.com/v1/chat/completions"),
            ("https://example.com/api", "https://example.com/api/chat/completions"),
            ("https://example.com/openai/v1/", "https://example.com/openai/v1/chat/completions"),
            ("  https://api.openai.com/v1/  ", "https://api.openai.com/v1/chat/completions"),
        };
        foreach ((string input, string expected) in cases)
        {
            string actual = ChatCompletionsRequest.NormalizeChatUrl(input);
            Check(actual == expected, "normalize: " + input.Trim(), $"actual={actual} expected={expected}");
        }

        bool threw = false;
        try
        {
            ChatCompletionsRequest.NormalizeChatUrl("   ");
        }
        catch (ArgumentException)
        {
            threw = true;
        }
        Check(threw, "empty api_base throws ArgumentException");
    }

    private static void TestChatRequest()
    {
        Console.WriteLine("-- Chat Completions request body / headers --");
        var options = new ChatCompletionsOptions
        {
            ApiBase = "http://127.0.0.1:1234",
            ApiKey = "  sk-test  ",
            Model = "unit-model",
            Temperature = 0.2,
            MaxTokens = 321,
            MaxTokensField = "max_completion_tokens",
            JsonMode = true,
        };
        options.ExtraBody["top_p"] = 0.8;
        options.ExtraBody["stop"] = "END";
        options.ExtraHeaders["X-Trace"] = "trace-1";

        var messages = new[]
        {
            new ChatMessage("system", "只输出 JSON"),
            new ChatMessage("user", "{\"touch_events\":[{\"part\":\"Head\"}]} 测试"),
        };
        string json = ChatCompletionsRequest.SerializeBody(options, messages);
        using (JsonDocument doc = JsonDocument.Parse(json))
        {
            JsonElement root = doc.RootElement;
            Check(root.GetProperty("model").GetString() == "unit-model", "body model copied");
            Check(Math.Abs(root.GetProperty("temperature").GetDouble() - 0.2) < 1e-12, "body temperature copied");
            Check(root.GetProperty("max_completion_tokens").GetInt32() == 321, "custom max-token field used");
            Check(!root.TryGetProperty("max_tokens", out _), "default max_tokens key not emitted when renamed");
            Check(root.GetProperty("response_format").GetProperty("type").GetString() == "json_object",
                "json_mode adds response_format json_object");
            Check(Math.Abs(root.GetProperty("top_p").GetDouble() - 0.8) < 1e-12, "extra_body merged");
            Check(root.GetProperty("stop").GetString() == "END", "extra_body string merged");

            JsonElement msgs = root.GetProperty("messages");
            Check(msgs.GetArrayLength() == 2, "two messages serialized");
            Check(msgs[0].GetProperty("role").GetString() == "system", "first role is system");
            Check(msgs[1].GetProperty("content").GetString()!.Contains("测试"), "Unicode content preserved");
        }

        Dictionary<string, string> headers = ChatCompletionsRequest.BuildHeaders(options);
        Check(headers["Content-Type"] == "application/json", "Content-Type header");
        Check(headers["Accept"] == "application/json", "Accept header");
        Check(headers["Authorization"] == "Bearer sk-test", "Bearer token trimmed");
        Check(headers["X-Trace"] == "trace-1", "extra header copied");

        using HttpRequestMessage request = ChatCompletionsRequest.CreateHttpRequest(options, messages);
        Check(request.Method == HttpMethod.Post, "HTTP method is POST");
        Check(request.RequestUri!.ToString() == "http://127.0.0.1:1234/v1/chat/completions", "request URI normalized");
        Check(request.Content is not null, "request has a body");
        string sent = request.Content!.ReadAsStringAsync().GetAwaiter().GetResult();
        Check(sent.Contains("\"model\":\"unit-model\"", StringComparison.Ordinal), "request body carries model");
        Check(request.Content.Headers.ContentType?.MediaType == "application/json", "request content type is application/json");

        var plain = new ChatCompletionsOptions { Model = "plain", MaxTokens = null };
        using (JsonDocument doc = JsonDocument.Parse(ChatCompletionsRequest.SerializeBody(plain, messages)))
        {
            Check(!doc.RootElement.TryGetProperty("max_tokens", out _), "null max_tokens omitted");
            Check(!doc.RootElement.TryGetProperty("response_format", out _), "json_mode=false omits response_format");
        }
    }

    private static void TestQueueAndReset()
    {
        Console.WriteLine("-- pending queue / reset --");
        var engine = new EmotionEngine(now: 0.0, availableExpressions: new[] { "Normal", "Shy" });
        var batch = new List<TouchEvent>();
        for (int i = 0; i < 15; i++)
            batch.Add(new TouchEvent(i % 2 == 0 ? "Head" : "Face", "Click"));
        engine.ApplyEvents(batch, now: 0.0);
        Check(engine.PendingLlmEvents.Count == 12, "pending LLM event queue bounded to 12",
            "count=" + engine.PendingLlmEvents.Count);
        IReadOnlyList<TouchEvent> taken = engine.TakePendingLlmEvents();
        Check(taken.Count == 12 && engine.PendingLlmEvents.Count == 0, "TakePendingLlmEvents drains queue");

        engine.ApplyEvents(new[] { StrongHeadStroke() }, now: 1.0);
        Check(engine.Snapshot().Count == 10, "snapshot contains 10 dimensions");
        double rounded = engine.Snapshot()["affection"];
        Check(Math.Abs(rounded - Math.Round(rounded, 3)) < 1e-12, "snapshot rounds to 3 decimals");

        engine.Reset();
        Near(engine["affection"], 0.3, 1e-12, "reset restores baseline");
        Check(engine.PendingLlmEvents.Count == 0, "reset clears pending LLM events");
        Check(engine.AvailableExpressions.Count == 2, "reset preserves available expression catalog");
        Check(engine.Router.CountInWindow("Head", 1.0) == 9, "reset preserves recent-event repetition history");
    }
}
