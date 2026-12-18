using System.Text;
using System.Text.Json;
using DesktopHeart.Reconstructed;

namespace DesktopHeartRebuild.Host;

/// <summary>
/// Self-contained self-test: 触摸 → 情绪 → 决策 → 指令 → JSON → TTS stub → 资源清单。
/// Needs no game files (only a throw-away temp directory for the WAV and scanner fixture,
/// which is deleted afterwards).
/// </summary>
internal static class SelfTest
{
    private static int _pass;
    private static int _fail;

    private static readonly string[] Expressions =
    {
        "Normal", "Smile", "Shy", "Angry", "Tired", "Aroused", "Happy",
    };

    private static readonly string[] MotionKinds = { "mini_action", "dance", "pose" };

    private static void Check(bool condition, string name, string? detail = null)
    {
        if (condition)
        {
            _pass++;
            Console.WriteLine("PASS  " + name);
            return;
        }
        _fail++;
        Console.WriteLine("FAIL  " + name + (detail is null ? string.Empty : " | " + detail));
    }

    private static void Near(double actual, double expected, double eps, string name) =>
        Check(Math.Abs(actual - expected) <= eps, name, $"actual={actual:R} expected={expected:R} eps={eps:R}");

    private static TouchEvent StrongHeadStroke() => new("Head", "Stroke", Held: 1.5, Travel: 300.0, Clicks: 8, T: 0.0);

    private static TouchEvent StrongCrotchStroke() => new("Crotch", "Stroke", Held: 1.5, Travel: 300.0, Clicks: 8, T: 0.0);

    public static int Run()
    {
        _pass = 0;
        _fail = 0;
        Console.WriteLine("DesktopHeartRebuild.Host selftest (standalone; Unity/BepInEx/game files not needed)");
        Console.WriteLine($"engine={EmotionEngine.Version} dialogue={DialogueService.Version} tts={SilentWavTtsStub.EngineName}");

        string tempRoot = Path.Combine(Path.GetTempPath(), "DesktopHeartRebuild.Host.selftest." + Guid.NewGuid().ToString("N"));
        try
        {
            Directory.CreateDirectory(tempRoot);
            TestEmotionCore();
            TestFullChain();
            TestMoreMoods();
            TestTakeoverAndMutex();
            TestTts(tempRoot);
            TestAssetManifest(tempRoot);
            TestMissingAssets(tempRoot);
        }
        catch (Exception ex)
        {
            _fail++;
            Console.WriteLine("FAIL  unhandled exception: " + ex);
        }
        finally
        {
            try
            {
                if (Directory.Exists(tempRoot)) Directory.Delete(tempRoot, recursive: true);
            }
            catch
            {
                // best-effort temp cleanup
            }
        }

        Console.WriteLine();
        Console.WriteLine($"SELFTEST {(_fail == 0 ? "PASS" : "FAIL")} assertions={_pass} failed={_fail}");
        return _fail == 0 ? 0 : 1;
    }

    private static void TestEmotionCore()
    {
        Console.WriteLine("-- emotion core: TouchRouter / EmotionEngine (reused reconstructed sources) --");
        var baseline = new EmotionEngine(now: 0.0);
        Check(EmotionEngine.Keys.Length == 10, "emotion vector has 10 dimensions");
        Near(baseline["affection"], 0.3, 1e-12, "baseline affection=0.3");
        Near(baseline["energy"], 0.8, 1e-12, "baseline energy=0.8");

        var strong = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        strong.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        Near(strong["shyness"], 0.1 + (0.18 + 0.05) * 1.9, 1e-9, "strong Head Stroke shyness exact (intensity 1.9)");
        Near(strong["affection"], 0.3 + 0.35 * 1.9, 1e-9, "strong Head Stroke affection exact");
        Check(strong.Router.CountInWindow("Head", 0.0) == 1, "router recorded Head event");
        Check(strong.PickExpression("shy") == "Shy", "keyword lookup shy -> Shy");
        Check(strong.PendingLlmEvents.Count == 1, "touch event queued for LLM-side consumption");

        var repeat = new EmotionEngine(now: 0.0);
        for (int i = 0; i < 9; i++)
            repeat.ApplyEvents(new[] { new TouchEvent("Head", "Click") }, now: 0.0);
        Near(repeat["fatigue"], 0.01, 1e-12, "9th same-part touch adds fatigue 0.01");
        Check(repeat.Router.CountInWindow("Head", 8.0) == 9, "repeat window inclusive at 8s");
        Check(repeat.Router.CountInWindow("Head", 8.0001) == 0, "repeat window pruned just after 8s");

        var decay = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        decay.ApplyEvents(new[] { StrongHeadStroke() }, now: 0.0);
        double shyBefore = decay["shyness"];
        decay.Decay(30.0);
        Near(decay["shyness"], 0.1 + (shyBefore - 0.1) * Math.Exp(-30.0 / 60.0), 1e-9, "shyness decays toward baseline (tau=60s)");
        decay.Decay(1000.0);
        Check(decay["shyness"] >= 0.1, "decay dt is capped at 30s per call and never undershoots baseline");
    }

    private static void TestFullChain()
    {
        Console.WriteLine("-- full chain: touch -> emotion -> expression decision -> JSON instructions --");
        var policy = new TakeoverPolicy();
        var engine = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        var service = new DialogueService(engine, policy: policy, tts: new SilentWavTtsStub());

        TurnResult turn = service.BuildTurn(StrongHeadStroke(), now: 0.0);
        Check(turn.Mood == "shy", "strong Head Stroke resolves mood=shy", "mood=" + turn.Mood + " reason=" + turn.MoodReason);
        Check(turn.Expression == "Shy", "chosen expression id is Shy", "expr=" + turn.Expression);
        HostInstruction? expr = turn.Instructions.FirstOrDefault(i => i.Kind == "expression");
        Check(expr is not null && expr.Id == "Shy" && Math.Abs((expr.Seconds ?? 0.0) - 3.5) < 1e-12,
            "rule-tier expression instruction Shy 3.5s", expr?.ToString());
        HostInstruction? say = turn.Instructions.FirstOrDefault(i => i.Kind == "say");
        Check(say is not null && !string.IsNullOrWhiteSpace(say.Text), "say instruction carries dialogue text");
        Check(turn.Instructions.Any(i => i.Kind == "mini_action" && i.Id == "fidget"), "shy mood plans mini_action fidget");
        Check(turn.NativeBlockedOutside, "native dialogue is blocked outside the AI say window");
        Check(turn.NativeGateOpenedDuringSay, "gate is open inside WithAiDialogue while say is emitted");
        Check(turn.Instructions.All(i => HostInstruction.IsSupported(i.Kind)), "all instruction kinds are sidecar-aligned");
        Check(Math.Abs(turn.Snapshot["shyness"] - 0.537) < 1e-3, "snapshot reports shyness≈0.537", "got=" + turn.Snapshot["shyness"]);
        Near(turn.Delta["shyness"], 0.437, 1e-3, "delta reports shyness change ≈0.437");
        Check(turn.Touch.T == 0.0 && turn.Touch.Part == "Head", "turn echoes the touch event with timestamp");

        string json = HostJson.Serialize(turn);
        using (JsonDocument doc = JsonDocument.Parse(json))
        {
            JsonElement root = doc.RootElement;
            Check(root.GetProperty("mood").GetString() == "shy", "JSON mood=shy");
            Check(root.GetProperty("snapshot").GetProperty("shyness").GetDouble() > 0.5, "JSON snapshot.shyness serialized");
            Check(root.GetProperty("nativeBlockedOutside").GetBoolean(), "JSON nativeBlockedOutside=true");
            JsonElement instrs = root.GetProperty("instructions");
            Check(instrs.ValueKind == JsonValueKind.Array && instrs.GetArrayLength() >= 3, "JSON instructions array has >=3 entries");
            Check(instrs.EnumerateArray().All(e => e.TryGetProperty("kind", out JsonElement k) && k.ValueKind == JsonValueKind.String),
                "every JSON instruction has lowercase 'kind'");
            Check(json.Contains("\"kind\": \"say\"", StringComparison.Ordinal), "JSON uses lowercase 'kind' wire name");
            Check(json.Contains("ん", StringComparison.Ordinal), "CJK dialogue is not \\u-escaped in JSON");
        }
        Check(!json.Contains("\"seconds\": null", StringComparison.Ordinal), "null fields are omitted from JSON");

        // rule cooldown: a gentle follow-up within 4s emits no new rule-tier expression
        TurnResult second = service.BuildTurn(new TouchEvent("Head", "Click", Held: 0.1, Travel: 0, Clicks: 1), now: 1.0);
        Check(!second.Instructions.Any(i => i.Kind == "expression" && i.Reason == "rule-tier"),
            "rule cooldown suppresses a second rule-tier expression at t=1.0");
        Check(second.Instructions.Any(i => i.Kind == "expression" && i.Reason is not null && i.Reason.StartsWith("mood:", StringComparison.Ordinal)),
            "mood expression fallback still emitted during rule cooldown");
        TurnResult later = service.BuildTurn(new TouchEvent("Head", "Click", Held: 0.2, Travel: 5, Clicks: 1), now: 4.2);
        Check(later.Instructions.Any(i => i.Kind == "expression" && i.Reason == "rule-tier"),
            "rule cooldown elapsed at t=4.2: rule-tier expression emitted again");
    }

    private static void TestMoreMoods()
    {
        Console.WriteLine("-- mood coverage: aroused / happy / neutral / tired / angry --");
        var tts = new SilentWavTtsStub();

        var arousedEngine = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        var aroused = new DialogueService(arousedEngine, tts: tts);
        TurnResult crotch = aroused.BuildTurn(StrongCrotchStroke(), now: 0.0);
        Check(crotch.Mood == "aroused", "strong Crotch Stroke resolves mood=aroused (largest threshold margin)", "mood=" + crotch.Mood + " reason=" + crotch.MoodReason);
        Check(crotch.Expression == "Aroused", "primary expression is Aroused", "expr=" + crotch.Expression);
        Check(crotch.Instructions.Any(i => i.Kind == "expression" && i.Id == "Shy"), "rule tier also emits Shy expression (sidecar candidate order)");
        Check(crotch.Instructions.Any(i => i.Kind == "expression" && i.Id == "Aroused"), "rule tier emits Aroused expression");
        Check(crotch.Instructions.Any(i => i.Kind == "pose" && i.Id == "pose_aroused"), "aroused mood plans pose instruction");

        var happyEngine = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        happyEngine.ApplyDelta(new Dictionary<string, double> { ["valence"] = 0.6, ["arousal"] = -0.2, ["shyness"] = -0.1 });
        var happy = new DialogueService(happyEngine, tts: tts);
        TurnResult happyTurn = happy.BuildTurn(new TouchEvent("Head", "Click", Held: 0.2, Travel: 5, Clicks: 1), now: 0.0);
        Check(happyTurn.Mood == "happy", "adjusted valence/arousal resolves mood=happy", "mood=" + happyTurn.Mood + " reason=" + happyTurn.MoodReason);
        Check(happyTurn.Expression == "Smile" || happyTurn.Expression == "Happy", "happy mood picks Smile/Happy expression", "expr=" + happyTurn.Expression);
        Check(happyTurn.Instructions.Any(i => i.Kind == "dance" && i.Id == "dance_happy"), "happy mood plans dance instruction");

        var neutral = new DialogueService(new EmotionEngine(now: 0.0, availableExpressions: Expressions), tts: tts);
        TurnResult neutralTurn = neutral.BuildTurn(new TouchEvent("Head", "Click", Held: 0.05, Travel: 0, Clicks: 1), now: 0.0);
        Check(neutralTurn.Mood == "neutral", "tiny click leaves mood=neutral", "mood=" + neutralTurn.Mood + " reason=" + neutralTurn.MoodReason);
        Check(neutralTurn.Expression == "Normal", "neutral mood falls back to Normal expression", "expr=" + neutralTurn.Expression);
        Check(!neutralTurn.Instructions.Any(i => MotionKinds.Contains(i.Kind)), "neutral mood plans no motion");

        var tiredEngine = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        tiredEngine.ApplyDelta(new Dictionary<string, double> { ["fatigue"] = 0.85, ["shyness"] = -0.1 });
        var tired = new DialogueService(tiredEngine, tts: tts);
        TurnResult tiredTurn = tired.BuildTurn(new TouchEvent("Head", "Click", Held: 0.05, Travel: 0, Clicks: 1), now: 0.0);
        Check(tiredTurn.Mood == "tired", "adjusted fatigue resolves mood=tired", "mood=" + tiredTurn.Mood + " reason=" + tiredTurn.MoodReason);
        Check(tiredTurn.Instructions.Any(i => i.Kind == "mini_action" && i.Id == "doze_off"), "tired mood plans mini_action doze_off");

        var angryEngine = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        angryEngine.ApplyDelta(new Dictionary<string, double> { ["anger"] = 0.75, ["shyness"] = -0.1, ["valence"] = -0.5 });
        var angry = new DialogueService(angryEngine, tts: tts);
        TurnResult angryTurn = angry.BuildTurn(new TouchEvent("Head", "Click", Held: 0.05, Travel: 0, Clicks: 1), now: 0.0);
        Check(angryTurn.Mood == "angry", "adjusted anger resolves mood=angry", "mood=" + angryTurn.Mood + " reason=" + angryTurn.MoodReason);
        Check(angryTurn.Expression == "Angry", "angry mood picks Angry expression", "expr=" + angryTurn.Expression);
        Check(angryTurn.Instructions.Any(i => i.Kind == "mini_action" && i.Id == "turn_away"), "angry mood plans mini_action turn_away");

        // empty expression catalog -> no expression instruction, say still present
        var emptyCatalog = new DialogueService(new EmotionEngine(now: 0.0), tts: tts);
        TurnResult noCat = emptyCatalog.BuildTurn(StrongHeadStroke(), now: 0.0);
        Check(!noCat.Instructions.Any(i => i.Kind == "expression"), "empty expression catalog emits no expression instruction");
        Check(string.IsNullOrEmpty(noCat.Expression) && noCat.Instructions.Any(i => i.Kind == "say"), "empty catalog still emits say");
    }

    private static void TestTakeoverAndMutex()
    {
        Console.WriteLine("-- takeover policy / reward_scene action mutex --");
        var policy = new TakeoverPolicy();
        Check(policy.BlockNative && !policy.RunNative, "default policy blocks native dialogue");
        policy.AllowAiDialogue = true;
        Check(!policy.BlockNative, "AllowAiDialogue opens the gate");
        policy.AllowAiDialogue = false;

        bool during = policy.BlockNative;
        policy.WithAiDialogue(() => during = policy.BlockNative);
        bool after = policy.BlockNative;
        Check(!during && after, "WithAiDialogue opens the gate inside the callback and restores it after");
        policy.AiMode = false;
        Check(!policy.BlockNative, "AiMode=false leaves native dialogue running");
        policy.AiMode = true;
        policy.SuppressNative = false;
        Check(!policy.BlockNative, "SuppressNative=false leaves native dialogue running");

        // reward_scene busy -> motion skipped, dialogue/expression continue
        var busyEngine = new EmotionEngine(now: 0.0, availableExpressions: Expressions);
        var busy = new DialogueService(busyEngine, tts: new SilentWavTtsStub()) { RewardSceneBusy = true };
        TurnResult busyTurn = busy.BuildTurn(StrongHeadStroke(), now: 0.0);
        Check(!busyTurn.Instructions.Any(i => MotionKinds.Contains(i.Kind)), "reward_scene busy: motion instructions skipped");
        Check(busyTurn.Skipped.Any(s => s.Kind == "mini_action" && s.Reason.Contains("reward_scene", StringComparison.Ordinal)),
            "skip recorded with reward_scene mutex reason");
        Check(busyTurn.Instructions.Any(i => i.Kind == "say") && busyTurn.Instructions.Any(i => i.Kind == "expression"),
            "dialogue + expression still run while reward_scene is busy");
        TurnResult busyReward = busy.BuildTurn(StrongHeadStroke(), now: 0.5, requestRewardScene: true);
        Check(!busyReward.Instructions.Any(i => i.Kind == "reward_scene") && busyReward.Skipped.Any(s => s.Kind == "reward_scene"),
            "second reward_scene request is skipped while one is busy");

        // fresh service: request reward_scene -> owns the slot this turn and afterwards
        var fresh = new DialogueService(new EmotionEngine(now: 0.0, availableExpressions: Expressions), tts: new SilentWavTtsStub());
        TurnResult requested = fresh.BuildTurn(StrongHeadStroke(), now: 0.0, requestRewardScene: true);
        Check(requested.Instructions.Any(i => i.Kind == "reward_scene"), "requested reward_scene instruction emitted");
        Check(fresh.RewardSceneBusy, "service marks RewardSceneBusy after emitting reward_scene");
        Check(!requested.Instructions.Any(i => MotionKinds.Contains(i.Kind)) && requested.Skipped.Any(s => s.Reason.Contains("reward_scene", StringComparison.Ordinal)),
            "same-turn mood action is skipped behind the new reward_scene");
        fresh.ReleaseRewardScene();
        TurnResult resumed = fresh.BuildTurn(StrongHeadStroke(), now: 4.5);
        Check(resumed.Instructions.Any(i => i.Kind == "mini_action" && i.Id == "fidget"),
            "motion resumes after RewardSceneBusy is released (t=4.5, cooldown elapsed)");

        fresh.Reset();
        Check(!fresh.RewardSceneBusy && fresh.Engine.PendingLlmEvents.Count == 0, "DialogueService.Reset clears slot and engine queue");
    }

    private static void TestTts(string tempRoot)
    {
        Console.WriteLine("-- TTS stub (ITtsSynthesizer + silent WAV) --");
        byte[] wav = SilentWavTtsStub.BuildSilentWav(1600);
        Check(wav.Length == SilentWavTtsStub.HeaderBytes + 1600 * 2, "WAV length = 44-byte header + PCM16 samples", "len=" + wav.Length);
        Check(Encoding.ASCII.GetString(wav, 0, 4) == "RIFF" && Encoding.ASCII.GetString(wav, 8, 4) == "WAVE" &&
              Encoding.ASCII.GetString(wav, 36, 4) == "data", "WAV RIFF/WAVE/data markers present");
        Check(BitConverter.ToInt32(wav, 24) == SilentWavTtsStub.SampleRate && BitConverter.ToInt16(wav, 22) == 1 &&
              BitConverter.ToInt16(wav, 34) == 16, "WAV header is 16 kHz mono PCM16");
        Check(BitConverter.ToInt32(wav, 40) == 3200 && BitConverter.ToInt32(wav, 4) == 36 + 3200, "WAV data/chunk sizes consistent");

        var stub = new SilentWavTtsStub();
        Check(stub.IsStub && stub.Name == SilentWavTtsStub.EngineName, "stub advertises itself as stub");
        TtsResult noPath = stub.SynthesizeAsync(new TtsRequest("こんにちは")).GetAwaiter().GetResult();
        Check(noPath.Ok && noPath.Engine == SilentWavTtsStub.EngineName && noPath.Samples > 0 && noPath.WavPath is null,
            "SynthesizeAsync without path returns computed sample count only");
        TtsResult noPathLong = stub.SynthesizeAsync(new TtsRequest(new string('あ', 500), MaxSeconds: 2.0)).GetAwaiter().GetResult();
        Check(Math.Abs(noPathLong.DurationSeconds - 2.0) < 1e-9, "MaxSeconds clamps stub duration to 2.0s", "dur=" + noPathLong.DurationSeconds);

        string wavPath = Path.Combine(tempRoot, "selftest_tts.wav");
        TtsResult written = stub.SynthesizeAsync(new TtsRequest("テスト", OutputWavPath: wavPath)).GetAwaiter().GetResult();
        Check(written.Ok && written.WavPath == Path.GetFullPath(wavPath) && File.Exists(wavPath) &&
              new FileInfo(wavPath).Length == SilentWavTtsStub.HeaderBytes + written.Samples * 2,
            "stub writes a playable silent wav to the requested path");
        string cancelledPath = Path.Combine(tempRoot, "cancelled.wav");
        bool cancellationThrew = false;
        using (var cts = new CancellationTokenSource())
        {
            cts.Cancel();
            try
            {
                stub.SynthesizeAsync(new TtsRequest("テスト", OutputWavPath: cancelledPath), cts.Token).GetAwaiter().GetResult();
            }
            catch (OperationCanceledException)
            {
                cancellationThrew = true;
            }
        }
        Check(cancellationThrew && !File.Exists(cancelledPath),
            "already-cancelled token throws OperationCanceledException before writing a WAV");
    }

    private static void TestAssetManifest(string tempRoot)
    {
        Console.WriteLine("-- asset manifest (self-contained temp fixture) --");
        string assets = Path.Combine(tempRoot, "assets");
        Directory.CreateDirectory(Path.Combine(assets, "Text"));
        Directory.CreateDirectory(Path.Combine(assets, "Texture"));
        Directory.CreateDirectory(Path.Combine(assets, "Audio"));

        string jsonPath = Path.Combine(assets, "Text", "hello.json");
        string yamlPath = Path.Combine(assets, "Text", "lines.yaml");
        string pngPath = Path.Combine(assets, "Texture", "body.png");
        string oggPath = Path.Combine(assets, "Audio", "voice.ogg");
        File.WriteAllText(jsonPath, "{\"name\":\"heart\",\"version\":7,\"tags\":[\"a\",\"b\"]}", new UTF8Encoding(false));
        File.WriteAllText(yamlPath, "%YAML 1.1\n---\nname: heart\nlines:\n  - one\n  - two\n", new UTF8Encoding(false));
        File.WriteAllBytes(pngPath, new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0 });
        File.WriteAllBytes(oggPath, new byte[44]);
        long expectedTotal = new FileInfo(jsonPath).Length + new FileInfo(yamlPath).Length + 12 + 44;

        AssetSummary m = AssetManifest.Scan(assets);
        Check(m.Exists && m.FileCount == 4, "scanner counts 4 files", "count=" + m.FileCount);
        Check(m.TotalBytes == expectedTotal, "scanner total bytes exact", $"got={m.TotalBytes} expected={expectedTotal}");
        Check(m.ByExtension.TryGetValue(".json", out int jc) && jc == 1 &&
              m.ByExtension.TryGetValue(".yaml", out int yc) && yc == 1 &&
              m.ByExtension.TryGetValue(".png", out int pc) && pc == 1 &&
              m.ByExtension.TryGetValue(".ogg", out int oc) && oc == 1,
            "extension histogram .json/.yaml/.png/.ogg each =1");
        Check(m.ByCategory.TryGetValue("Text", out int tc) && tc == 2 &&
              m.ByCategory.TryGetValue("Texture", out int txc) && txc == 1 &&
              m.ByCategory.TryGetValue("Audio", out int ac) && ac == 1,
            "category histogram Text=2 Texture=1 Audio=1");

        TextAssetProbe? jp = m.TextSamples.FirstOrDefault(p => p.RelativePath.EndsWith("hello.json", StringComparison.Ordinal));
        Check(jp is not null && jp.Parsed && jp.Format == "json" && jp.Detail.Contains("keys=3", StringComparison.Ordinal) &&
              jp.Detail.Contains("name", StringComparison.Ordinal) && jp.Detail.Contains("tags", StringComparison.Ordinal),
            "hello.json probed: json object keys=3 [name,version,tags]", jp?.Detail);
        TextAssetProbe? yp = m.TextSamples.FirstOrDefault(p => p.RelativePath.EndsWith("lines.yaml", StringComparison.Ordinal));
        Check(yp is not null && yp.Parsed && yp.Detail.Contains("yaml header", StringComparison.Ordinal) &&
              yp.Detail.Contains("name: heart", StringComparison.Ordinal),
            "lines.yaml probed: yaml header + first lines", yp?.Detail);
        Check(m.TextSamples.Count == 2 && m.TextSamples.All(p => p.RelativePath.EndsWith(".json", StringComparison.Ordinal) || p.RelativePath.EndsWith(".yaml", StringComparison.Ordinal)),
            "only text-like candidates are probed (png/ogg excluded)");
        Check(AssetManifest.Classify(".PNG") == AssetCategory.Texture && AssetManifest.Classify(".resS") == AssetCategory.UnitySerialized &&
              AssetManifest.Classify(".unknown") == AssetCategory.Other, "extension classification is case-insensitive");

        string summaryJson = HostJson.Serialize(m);
        using (JsonDocument doc = JsonDocument.Parse(summaryJson))
        {
            JsonElement root = doc.RootElement;
            Check(root.GetProperty("exists").GetBoolean() && root.GetProperty("fileCount").GetInt32() == 4, "manifest JSON summary has exists/fileCount");
            Check(root.TryGetProperty("byCategory", out _) && root.TryGetProperty("textSamples", out _), "manifest JSON has byCategory/textSamples");
        }
    }

    private static void TestMissingAssets(string tempRoot)
    {
        Console.WriteLine("-- missing assets directory --");
        string missing = Path.Combine(tempRoot, "does-not-exist");
        AssetSummary e = AssetManifest.Scan(missing);
        Check(!e.Exists && e.FileCount == 0 && e.TotalBytes == 0 && e.TextSamples.Count == 0,
            "missing directory -> empty manifest with exists=false");
        Check(e.Note is not null && e.Note.Contains("not found", StringComparison.Ordinal), "missing directory note explains the skip", e.Note);

        AssetSummary none = AssetManifest.Scan(null);
        Check(!none.Exists && none.TextSamples.Count == 0, "null assets root -> empty manifest with exists=false");
    }
}
