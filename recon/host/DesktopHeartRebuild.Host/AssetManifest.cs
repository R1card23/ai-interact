using System.Globalization;
using System.Text;
using System.Text.Json;

namespace DesktopHeartRebuild.Host;

public enum AssetCategory
{
    Texture,
    Audio,
    Video,
    Model,
    Text,
    Shader,
    Script,
    Scene,
    UnitySerialized,
    Other,
}

public sealed record AssetEntry(string RelativePath, string Extension, long Bytes, AssetCategory Category);

/// <summary>Result of peeking at one text-like asset. Parsed=true means the format was understood (JSON parsed / YAML or text header read).</summary>
public sealed record TextAssetProbe(
    string RelativePath,
    long Bytes,
    string Format,
    bool Parsed,
    string Detail);

public sealed class AssetSummary
{
    public string Root { get; init; } = string.Empty;
    public bool Exists { get; init; }
    public string? Note { get; init; }
    public int FileCount { get; init; }
    public long TotalBytes { get; init; }
    public IReadOnlyDictionary<string, int> ByCategory { get; init; } = new SortedDictionary<string, int>(StringComparer.Ordinal);
    public IReadOnlyDictionary<string, int> ByExtension { get; init; } = new SortedDictionary<string, int>(StringComparer.Ordinal);
    public IReadOnlyDictionary<string, long> BytesByCategory { get; init; } = new SortedDictionary<string, long>(StringComparer.Ordinal);
    public IReadOnlyList<TextAssetProbe> TextSamples { get; init; } = Array.Empty<TextAssetProbe>();
}

/// <summary>
/// Scans a resource root (e.g. an AssetRipper "Assets" export directory or recon\export\raw).
/// Read-only, bounded: only counts + first N text-like files are read (at most 256 KiB each).
/// A missing directory yields an empty manifest (Exists=false) so the host can still run standalone.
/// </summary>
public static class AssetManifest
{
    public const int DefaultMaxTextSamples = 12;
    public const int DefaultMaxProbedBytes = 256 * 1024;

    private static readonly Dictionary<string, AssetCategory> s_extCategory = new(StringComparer.OrdinalIgnoreCase)
    {
        [".png"] = AssetCategory.Texture,
        [".jpg"] = AssetCategory.Texture,
        [".jpeg"] = AssetCategory.Texture,
        [".tga"] = AssetCategory.Texture,
        [".psd"] = AssetCategory.Texture,
        [".bmp"] = AssetCategory.Texture,
        [".gif"] = AssetCategory.Texture,
        [".webp"] = AssetCategory.Texture,
        [".exr"] = AssetCategory.Texture,
        [".dds"] = AssetCategory.Texture,
        [".wav"] = AssetCategory.Audio,
        [".ogg"] = AssetCategory.Audio,
        [".mp3"] = AssetCategory.Audio,
        [".fsb"] = AssetCategory.Audio,
        [".bank"] = AssetCategory.Audio,
        [".flac"] = AssetCategory.Audio,
        [".mp4"] = AssetCategory.Video,
        [".webm"] = AssetCategory.Video,
        [".mov"] = AssetCategory.Video,
        [".fbx"] = AssetCategory.Model,
        [".obj"] = AssetCategory.Model,
        [".mesh"] = AssetCategory.Model,
        [".prefab"] = AssetCategory.Model,
        [".gltf"] = AssetCategory.Model,
        [".glb"] = AssetCategory.Model,
        [".json"] = AssetCategory.Text,
        [".yaml"] = AssetCategory.Text,
        [".yml"] = AssetCategory.Text,
        [".txt"] = AssetCategory.Text,
        [".csv"] = AssetCategory.Text,
        [".tsv"] = AssetCategory.Text,
        [".xml"] = AssetCategory.Text,
        [".md"] = AssetCategory.Text,
        [".ini"] = AssetCategory.Text,
        [".asset"] = AssetCategory.Text,
        [".bytes"] = AssetCategory.Text,
        [".shader"] = AssetCategory.Shader,
        [".cginc"] = AssetCategory.Shader,
        [".hlsl"] = AssetCategory.Shader,
        [".dll"] = AssetCategory.Script,
        [".cs"] = AssetCategory.Script,
        [".js"] = AssetCategory.Script,
        [".mjs"] = AssetCategory.Script,
        [".unity"] = AssetCategory.Scene,
        [".level"] = AssetCategory.Scene,
        [".unity3d"] = AssetCategory.UnitySerialized,
        [".bundle"] = AssetCategory.UnitySerialized,
        [".assets"] = AssetCategory.UnitySerialized,
        [".ress"] = AssetCategory.UnitySerialized,
        [".resource"] = AssetCategory.UnitySerialized,
    };

    private static readonly HashSet<string> s_textCandidates = new(StringComparer.OrdinalIgnoreCase)
    {
        ".json", ".yaml", ".yml", ".txt", ".asset", ".bytes", ".csv", ".tsv", ".xml", ".md", ".ini", ".cfg",
    };

    public static AssetSummary Scan(string? root, int maxTextSamples = DefaultMaxTextSamples)
    {
        if (maxTextSamples < 0) throw new ArgumentOutOfRangeException(nameof(maxTextSamples));

        if (string.IsNullOrWhiteSpace(root))
        {
            return new AssetSummary
            {
                Root = root ?? string.Empty,
                Exists = false,
                Note = "no assets directory given; empty manifest (skip)",
            };
        }

        if (!Directory.Exists(root))
        {
            return new AssetSummary
            {
                Root = root,
                Exists = false,
                Note = "assets directory not found: " + root + "; empty manifest (skip)",
            };
        }

        var extCounts = new Dictionary<string, int>(StringComparer.Ordinal);
        var catCounts = new Dictionary<string, int>(StringComparer.Ordinal);
        var catBytes = new Dictionary<string, long>(StringComparer.Ordinal);
        var textCandidates = new List<(string Full, string Rel, string Ext, long Bytes)>();
        int fileCount = 0;
        long totalBytes = 0;
        string? warning = null;

        var options = new EnumerationOptions
        {
            RecurseSubdirectories = true,
            IgnoreInaccessible = true,
            AttributesToSkip = FileAttributes.ReparsePoint,
            ReturnSpecialDirectories = false,
        };

        try
        {
            foreach (FileInfo file in new DirectoryInfo(root).EnumerateFiles("*", options))
            {
                fileCount++;
                long length = file.Length;
                totalBytes += length;

                string ext = string.IsNullOrEmpty(file.Extension) ? "(none)" : file.Extension.ToLowerInvariant();
                extCounts[ext] = extCounts.TryGetValue(ext, out int ec) ? ec + 1 : 1;

                AssetCategory category = Classify(ext);
                string cat = category.ToString();
                catCounts[cat] = catCounts.TryGetValue(cat, out int cc) ? cc + 1 : 1;
                catBytes[cat] = (catBytes.TryGetValue(cat, out long cb) ? cb : 0L) + length;

                if (s_textCandidates.Contains(ext) && maxTextSamples > 0)
                {
                    string rel = Path.GetRelativePath(root, file.FullName);
                    textCandidates.Add((file.FullName, rel, ext, length));
                }
            }
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
        {
            warning = "scan interrupted: " + ex.GetType().Name + ": " + ex.Message;
        }

        List<TextAssetProbe> probes = textCandidates
            .OrderBy(c => ProbePriority(c.Ext))
            .ThenBy(c => c.Rel, StringComparer.OrdinalIgnoreCase)
            .Take(maxTextSamples)
            .Select(c => ProbeTextAsset(c.Full, c.Rel, c.Ext, c.Bytes))
            .ToList();

        return new AssetSummary
        {
            Root = root,
            Exists = true,
            Note = warning,
            FileCount = fileCount,
            TotalBytes = totalBytes,
            ByCategory = new SortedDictionary<string, int>(catCounts, StringComparer.Ordinal),
            ByExtension = new SortedDictionary<string, int>(extCounts, StringComparer.Ordinal),
            BytesByCategory = new SortedDictionary<string, long>(catBytes, StringComparer.Ordinal),
            TextSamples = probes,
        };
    }

    public static AssetCategory Classify(string extension)
    {
        if (string.IsNullOrEmpty(extension)) return AssetCategory.Other;
        string key = extension.StartsWith(".", StringComparison.Ordinal) ? extension : "." + extension;
        return s_extCategory.TryGetValue(key, out AssetCategory category) ? category : AssetCategory.Other;
    }

    public static bool IsTextCandidate(string extension) => s_textCandidates.Contains(extension);

    private static int ProbePriority(string ext) => ext switch
    {
        ".json" => 0,
        ".yaml" or ".yml" => 1,
        ".asset" => 2,
        ".txt" => 3,
        _ => 4,
    };

    private static TextAssetProbe ProbeTextAsset(string fullPath, string relativePath, string ext, long bytes)
    {
        string format = ext.TrimStart('.');
        byte[] buffer;
        try
        {
            using var stream = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
            int toRead = (int)Math.Min(Math.Max(bytes, 0L), DefaultMaxProbedBytes);
            buffer = new byte[toRead];
            int read = 0;
            while (read < toRead)
            {
                int n = stream.Read(buffer, read, toRead - read);
                if (n <= 0) break;
                read += n;
            }
            if (read != toRead) Array.Resize(ref buffer, read);
        }
        catch (Exception ex)
        {
            return new TextAssetProbe(relativePath, bytes, format, false, "read error: " + ex.GetType().Name + ": " + ex.Message);
        }

        bool truncated = bytes > DefaultMaxProbedBytes;
        if (LooksBinary(buffer))
            return new TextAssetProbe(relativePath, bytes, format, false, "binary content (NUL/control bytes); skipped as text");

        string text = Encoding.UTF8.GetString(buffer).TrimStart('\uFEFF');

        if (ext is ".json")
        {
            try
            {
                using JsonDocument doc = JsonDocument.Parse(text, new JsonDocumentOptions
                {
                    AllowTrailingCommas = true,
                    CommentHandling = JsonCommentHandling.Skip,
                });
                JsonElement rootElement = doc.RootElement;
                string detail = rootElement.ValueKind switch
                {
                    JsonValueKind.Object => string.Create(CultureInfo.InvariantCulture,
                        $"json object keys={rootElement.EnumerateObject().Count()} [{string.Join(",", rootElement.EnumerateObject().Take(8).Select(p => p.Name))}]{(truncated ? " (probe truncated)" : string.Empty)}"),
                    JsonValueKind.Array => string.Create(CultureInfo.InvariantCulture,
                        $"json array items={rootElement.GetArrayLength()}{(truncated ? " (probe truncated)" : string.Empty)}"),
                    _ => "json " + rootElement.ValueKind,
                };
                return new TextAssetProbe(relativePath, bytes, "json", true, detail);
            }
            catch (JsonException ex)
            {
                return new TextAssetProbe(relativePath, bytes, "json", false,
                    truncated ? "file larger than probe cap; prefix is not a complete JSON document" : "json parse failed: " + ex.Message);
            }
        }

        bool yamlHeader = text.StartsWith("%YAML", StringComparison.Ordinal) || text.StartsWith("---", StringComparison.Ordinal);
        string[] lines = text
            .Split('\n')
            .Select(l => l.TrimEnd('\r'))
            .Where(l => l.Trim().Length > 0)
            .Take(ext is ".yaml" or ".yml" or ".asset" ? 4 : 3)
            .Select(l => Truncate(l.Trim(), 120))
            .ToArray();

        if (ext is ".yaml" or ".yml")
            return new TextAssetProbe(relativePath, bytes, format, lines.Length > 0,
                (yamlHeader ? "yaml header; " : string.Empty) + "lines: " + string.Join(" | ", lines));
        if (ext is ".asset")
            return new TextAssetProbe(relativePath, bytes, format, lines.Length > 0,
                (yamlHeader ? "unity yaml header; " : "non-yaml asset prefix; ") + "lines: " + string.Join(" | ", lines));

        return new TextAssetProbe(relativePath, bytes, format, lines.Length > 0, "lines: " + string.Join(" | ", lines));
    }

    private static bool LooksBinary(byte[] buffer)
    {
        int limit = Math.Min(buffer.Length, 512);
        int control = 0;
        for (int i = 0; i < limit; i++)
        {
            byte b = buffer[i];
            if (b == 0) return true;
            if (b < 0x09 || (b > 0x0D && b < 0x20)) control++;
        }
        return control > 4;
    }

    private static string Truncate(string value, int max)
    {
        if (value.Length <= max) return value;
        return value.Substring(0, max) + "…";
    }
}
