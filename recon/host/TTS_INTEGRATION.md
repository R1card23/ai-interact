# TTS 接线说明（ITtsSynthesizer）

主机目前只带一个空实现 `SilentWavTtsStub`：不合成真人语音，按文本长度（约 75 ms/字符，
rate 1.0，夹在 0.15s–MaxSeconds）生成一段静音 WAV（PCM16 / 16 kHz / mono，标准 44 字节头），
用于先把「`say` 文本 → wav 文件 → 播放器」的管线跑通。

## 接口（TtsStub.cs）

```csharp
public sealed record TtsRequest(
    string Text,
    string VoiceId = "default",
    double Rate = 1.0,
    string? OutputWavPath = null,
    double MaxSeconds = 8.0);

public sealed record TtsResult(
    bool Ok, string Engine, string? WavPath,
    int SampleRate, int Samples, double DurationSeconds, string? Detail = null);

public interface ITtsSynthesizer
{
    string Name { get; }
    bool IsStub { get; }
    Task<TtsResult> SynthesizeAsync(TtsRequest request, CancellationToken cancellationToken = default);
}
```

约定：
- 取消令牌已触发时应在写任何文件之前抛 `OperationCanceledException`（stub 已满足并有自检断言）。
- 成功时 `WavPath` 返回绝对路径；`Samples` 为解码后的采样帧数（stub 等于文件长度-44 再除以 2）。
- 失败时返回 `Ok=false` 并在 `Detail` 写原因，或直接抛异常，由宿主捕获后回退为纯文本 `say`。

## 接入 edge-tts（示例思路）

```csharp
public sealed class EdgeTtsSynthesizer : ITtsSynthesizer
{
    public string Name => "edge-tts";
    public bool IsStub => false;

    public async Task<TtsResult> SynthesizeAsync(TtsRequest request, CancellationToken ct = default)
    {
        string outPath = Path.GetFullPath(request.OutputWavPath
            ?? Path.Combine(Path.GetTempPath(), $"dh_{Guid.NewGuid():N}.mp3"));
        // edge-tts --voice <VoiceId> --rate=+0% --text <Text> --write-media <outPath>
        // 用 ProcessStartInfo 调 Python 的 edge-tts CLI，等待退出码 0，再探测时长/采样率；
        // 若播放器只吃 wav，再用 ffmpeg 转 16k mono PCM16。
        ...
        return new TtsResult(true, Name, outPath, 0, 0, 0, "edge-tts mp3");
    }
}
```

## 接入 Windows SAPI（示例思路）

```csharp
// System.Speech.Synthesis.SpeechSynthesizer（.NET Framework 程序集，或在 net6.0-windows 下引用 System.Speech）
var synth = new System.Speech.Synthesis.SpeechSynthesizer();
synth.SetOutputToWaveFile(fullWavPath);
synth.Speak(request.Text);
synth.SetOutputToNull();
// 读取 wav 头得到 SampleRate / Samples / Duration，返回 TtsResult(Ok:true, ...)
```

## 宿主侧使用

```csharp
var tts = new EdgeTtsSynthesizer();            // 或 SilentWavTtsStub / SapiTtsSynthesizer
var service = new DialogueService(engine, tts: tts);
TurnResult turn = service.BuildTurn(touch, now);
HostInstruction say = turn.Instructions.First(i => i.Kind == "say");
TtsResult r = await tts.SynthesizeAsync(new TtsRequest(say.Text!, OutputWavPath: @"C:\temp\dh\line.wav"));
// r.Ok → 交给 Unity AudioSource / NAudio / 系统播放器播放 r.WavPath
```

- Unity 侧播放已生成的 wav：`UnityWebRequestMultimedia.GetAudioClip("file:///" + wavPath, AudioType.WAV)`
  或外部播放器按路径播放；两者都不需要改动本主机的决策代码。
- 若将来接入 LLM 台词：`say.Text` 由模型生成，TTS 输入与本地台词库路径完全一致。
- 语种：当前台词库是日语短句，选择支持 `ja-JP` 的 voice（如 `ja-JP-NanamiNeural`）。
