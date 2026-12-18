using System.Globalization;
using System.Text;
using DesktopHeart.Reconstructed;

namespace DesktopHeartRebuild.Host;

internal static class Program
{
    private static readonly string Usage = string.Join(Environment.NewLine, new[]
    {
        "DesktopHeartRebuild.Host — 独立主机雏形（不依赖 Unity / BepInEx，直接读导出资源 + 本地规则重实现对话）",
        "用法:",
        "  DesktopHeartRebuild.Host --selftest",
        "      自包含自检: 触摸→情绪→决策→指令→JSON→TTS stub→资源清单扫描(临时夹具)，不依赖游戏文件。",
        "  DesktopHeartRebuild.Host --assets <dir> --list [--json]",
        "      扫描资源根目录(AssetRipper 导出的 Assets 目录或 recon\\export\\raw)，按扩展名/类别统计，",
        "      并尝试解析前几个 json/yaml/asset 文本资源；目录缺失时打印 ASSETS SKIP 并以 0 退出。",
        "  DesktopHeartRebuild.Host --demo",
        "      用本地规则跑三轮对话并输出 TurnResult JSON(不需要资源文件)。",
        "  DesktopHeartRebuild.Host --help",
    });

    private static int Main(string[] args)
    {
        try
        {
            Console.OutputEncoding = new UTF8Encoding(false);
        }
        catch
        {
            // console may be redirected; UTF-8 output still works with default encoding
        }

        try
        {
            if (args.Length == 0 || args.Contains("--help") || args.Contains("-h"))
            {
                Console.WriteLine(Usage);
                return 0;
            }

            if (args.Contains("--selftest"))
                return SelfTest.Run();

            if (args.Contains("--demo"))
            {
                RunDemo();
                return 0;
            }

            bool list = args.Contains("--list");
            bool json = args.Contains("--json");
            string? assets = GetOptionValue(args, "--assets");
            if (list || assets is not null)
            {
                AssetSummary summary = AssetManifest.Scan(assets);
                if (json)
                    Console.WriteLine(HostJson.Serialize(summary));
                else
                    PrintSummary(summary);
                return 0;
            }

            Console.Error.WriteLine("unknown arguments: " + string.Join(" ", args));
            Console.WriteLine(Usage);
            return 2;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine("HOST ERROR: " + ex.GetType().Name + ": " + ex.Message);
            Console.Error.WriteLine(ex.StackTrace);
            return 1;
        }
    }

    private static string? GetOptionValue(string[] args, string name)
    {
        for (int i = 0; i < args.Length - 1; i++)
        {
            if (string.Equals(args[i], name, StringComparison.Ordinal))
                return args[i + 1];
        }
        return null;
    }

    private static void RunDemo()
    {
        var engine = new EmotionEngine(now: 0.0, availableExpressions: new[] { "Normal", "Smile", "Shy", "Angry", "Tired", "Aroused", "Happy" });
        var service = new DialogueService(engine, policy: new TakeoverPolicy(), tts: new SilentWavTtsStub());
        var turns = new List<TurnResult>
        {
            service.BuildTurn(new TouchEvent("Head", "Stroke", Held: 1.5, Travel: 300, Clicks: 8), now: 0.0),
            service.BuildTurn(new TouchEvent("Crotch", "Stroke", Held: 1.5, Travel: 300, Clicks: 8), now: 1.0),
            service.BuildTurn(new TouchEvent("Head", "Stroke", Held: 1.5, Travel: 300, Clicks: 8), now: 2.0, requestRewardScene: true),
        };
        Console.WriteLine(HostJson.Serialize(new
        {
            engine = EmotionEngine.Version,
            dialogue = DialogueService.Version,
            tts = SilentWavTtsStub.EngineName,
            turns,
        }));
    }

    private static void PrintSummary(AssetSummary m)
    {
        Console.WriteLine("assets root : " + (string.IsNullOrEmpty(m.Root) ? "(not given)" : m.Root));
        Console.WriteLine("exists      : " + (m.Exists ? "true" : "false"));
        if (!m.Exists)
        {
            Console.WriteLine("ASSETS SKIP : " + (m.Note ?? "assets directory unavailable; empty manifest"));
            return;
        }

        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"files       : {m.FileCount}"));
        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"bytes       : {m.TotalBytes} ({FormatBytes(m.TotalBytes)})"));

        Console.WriteLine("by category :");
        foreach (KeyValuePair<string, int> kv in m.ByCategory.OrderByDescending(k => k.Value).ThenBy(k => k.Key, StringComparer.Ordinal))
        {
            long bytes = m.BytesByCategory.TryGetValue(kv.Key, out long b) ? b : 0L;
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"  {kv.Key,-16} {kv.Value,8} files  {FormatBytes(bytes),12}"));
        }

        Console.WriteLine("by extension (top 30):");
        foreach (KeyValuePair<string, int> kv in m.ByExtension.OrderByDescending(k => k.Value).ThenBy(k => k.Key, StringComparer.Ordinal).Take(30))
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"  {kv.Key,-12} {kv.Value,8}"));

        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"text probes : {m.TextSamples.Count}"));
        foreach (TextAssetProbe probe in m.TextSamples)
        {
            string flag = probe.Parsed ? "ok" : "--";
            Console.WriteLine($"  [{flag}] {probe.RelativePath} ({probe.Bytes} B, {probe.Format}) :: {probe.Detail}");
        }

        if (m.Note is not null)
            Console.WriteLine("note        : " + m.Note);
    }

    private static string FormatBytes(long bytes)
    {
        string[] units = { "B", "KB", "MB", "GB", "TB" };
        double value = bytes;
        int unit = 0;
        while (value >= 1024.0 && unit < units.Length - 1)
        {
            value /= 1024.0;
            unit++;
        }
        return unit == 0
            ? string.Create(CultureInfo.InvariantCulture, $"{bytes} B")
            : string.Create(CultureInfo.InvariantCulture, $"{value:0.00} {units[unit]}");
    }
}
