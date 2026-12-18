namespace System.Runtime.CompilerServices
{
    internal static class IsExternalInit { }
}

namespace DesktopHeart.Reconstructed
{
    public sealed class ChatMessage
    {
        public string Role { get; set; } = string.Empty;
        public string Content { get; set; } = string.Empty;
        public ChatMessage() { }
        public ChatMessage(string role, string content) { Role = role; Content = content; }
    }
}
