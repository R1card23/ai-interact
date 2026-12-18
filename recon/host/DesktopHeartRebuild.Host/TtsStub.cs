using System.Buffers.Binary;
using System.Text;

namespace DesktopHeartRebuild.Host;

public sealed record TtsRequest(
    string Text,
    string VoiceId = "default",
    double Rate = 1.0,
    string? OutputWavPath = null,
    double MaxSeconds = 8.0);

public sealed record TtsResult(
    bool Ok,
    string Engine,
    string? WavPath,
    int SampleRate,
    int Samples,
    double DurationSeconds,
    string? Detail = null);

/// <summary>
/// TTS seam for the standalone host. Implement this with edge-tts / Windows SAPI / any local
/// engine; return a 16-bit PCM WAV (or any file the player can open) in WavPath.
/// The Unity host or an external player can then play it from the file path.
/// </summary>
public interface ITtsSynthesizer
{
    string Name { get; }
    bool IsStub { get; }
    Task<TtsResult> SynthesizeAsync(TtsRequest request, CancellationToken cancellationToken = default);
}

/// <summary>
/// 空实现：不合成真人语音，只按文本长度生成一段等长静音 WAV（PCM16 / 16 kHz / mono）。
/// 用途是先把 "say 文本 → wav 文件 → 播放器" 的管线跑通；接 edge-tts/SAPI 时新增一个
/// ITtsSynthesizer 实现并替换 DialogueService 构造参数即可，其余代码不变。
/// </summary>
public sealed class SilentWavTtsStub : ITtsSynthesizer
{
    public const string EngineName = "stub:silent-wav-pcm16";
    public const int SampleRate = 16000;
    public const int Channels = 1;
    public const int BitsPerSample = 16;
    public const int HeaderBytes = 44;

    public string Name => EngineName;

    public bool IsStub => true;

    /// <summary>~75 ms per character at rate 1.0, clamped to [0.15s, maxSeconds].</summary>
    public static int ComputeSamples(string? text, double rate = 1.0, double maxSeconds = 8.0)
    {
        double r = double.IsNaN(rate) || rate <= 0.0 ? 1.0 : Math.Clamp(rate, 0.5, 2.0);
        double cap = double.IsNaN(maxSeconds) || maxSeconds < 0.15 ? 0.15 : Math.Min(maxSeconds, 600.0);
        int chars = string.IsNullOrEmpty(text) ? 0 : text.Length;
        double seconds = Math.Clamp(0.15 + 0.075 * chars / r, 0.15, cap);
        return (int)Math.Round(seconds * SampleRate, MidpointRounding.AwayFromZero);
    }

    public static byte[] BuildSilentWav(int samples)
    {
        if (samples < 0) throw new ArgumentOutOfRangeException(nameof(samples));
        int dataBytes = checked(samples * Channels * (BitsPerSample / 8));
        byte[] wav = new byte[HeaderBytes + dataBytes];
        Span<byte> h = wav.AsSpan(0, HeaderBytes);

        Encoding.ASCII.GetBytes("RIFF", h.Slice(0, 4));
        BinaryPrimitives.WriteInt32LittleEndian(h.Slice(4, 4), 36 + dataBytes);
        Encoding.ASCII.GetBytes("WAVE", h.Slice(8, 4));
        Encoding.ASCII.GetBytes("fmt ", h.Slice(12, 4));
        BinaryPrimitives.WriteInt32LittleEndian(h.Slice(16, 4), 16);
        BinaryPrimitives.WriteInt16LittleEndian(h.Slice(20, 2), 1);
        BinaryPrimitives.WriteInt16LittleEndian(h.Slice(22, 2), (short)Channels);
        BinaryPrimitives.WriteInt32LittleEndian(h.Slice(24, 4), SampleRate);
        BinaryPrimitives.WriteInt32LittleEndian(h.Slice(28, 4), SampleRate * Channels * (BitsPerSample / 8));
        BinaryPrimitives.WriteInt16LittleEndian(h.Slice(32, 2), (short)(Channels * (BitsPerSample / 8)));
        BinaryPrimitives.WriteInt16LittleEndian(h.Slice(34, 2), (short)BitsPerSample);
        Encoding.ASCII.GetBytes("data", h.Slice(36, 4));
        BinaryPrimitives.WriteInt32LittleEndian(h.Slice(40, 4), dataBytes);
        return wav;
    }

    public async Task<TtsResult> SynthesizeAsync(TtsRequest request, CancellationToken cancellationToken = default)
    {
        if (request is null) throw new ArgumentNullException(nameof(request));
        cancellationToken.ThrowIfCancellationRequested();
        int samples = ComputeSamples(request.Text, request.Rate, request.MaxSeconds);
        byte[] wav = BuildSilentWav(samples);
        string? path = string.IsNullOrWhiteSpace(request.OutputWavPath) ? null : request.OutputWavPath;
        string? detail = "stub generated silence; implement ITtsSynthesizer with edge-tts/SAPI for real speech";

        if (path is not null)
        {
            string fullPath = Path.GetFullPath(path);
            string? directory = Path.GetDirectoryName(fullPath);
            if (!string.IsNullOrEmpty(directory)) Directory.CreateDirectory(directory);
            await File.WriteAllBytesAsync(fullPath, wav, cancellationToken).ConfigureAwait(false);
            path = fullPath;
        }
        else
        {
            detail += "; no output path, bytes not persisted";
        }

        return new TtsResult(true, EngineName, path, SampleRate, samples, samples / (double)SampleRate, detail);
    }
}
