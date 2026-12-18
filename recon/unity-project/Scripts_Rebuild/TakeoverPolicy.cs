using System;
namespace DesktopHeart.Reconstructed
{

/// <summary>
/// Mirrors plugin/NativeSuppressionPatches.cs: block native preset dialogue, voice,
/// and monologue while AI mode and native suppression are both on, unless the
/// plugin itself is showing its own AI dialogue (AllowAiDialogue == true).
/// </summary>
public sealed class TakeoverPolicy
{
    public bool AiMode { get; set; } = true;
    public bool SuppressNative { get; set; } = true;
    public bool AllowAiDialogue { get; set; }

    /// <summary>Same boolean expression as SuppressionGate.BlockNative.</summary>
    public bool BlockNative => AiMode && SuppressNative && !AllowAiDialogue;

    /// <summary>True when a Harmony prefix should let the native method run.</summary>
    public bool RunNative => !BlockNative;

    /// <summary>
    /// Models the plugin's `bool prev = AllowAiDialogue; AllowAiDialogue = true; ... finally AllowAiDialogue = prev;`
    /// window around presentation.ShowDialogue(text) in ExecuteAction("say").
    /// </summary>
    public void WithAiDialogue(Action showDialogue)
    {
        if (showDialogue is null) throw new ArgumentNullException(nameof(showDialogue));
        bool previous = AllowAiDialogue;
        AllowAiDialogue = true;
        try
        {
            showDialogue();
        }
        finally
        {
            AllowAiDialogue = previous;
        }
    }

    public string Describe() =>
        $"AiMode={AiMode}, SuppressNative={SuppressNative}, AllowAiDialogue={AllowAiDialogue} => " +
        (BlockNative ? "block native" : "allow native");
}
}