using System.Net.Http;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Json;

namespace DesktopHeart.Reconstructed;

public sealed class ChatMessage
{
    public string Role { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;

    public ChatMessage() { }

    public ChatMessage(string role, string content)
    {
        Role = role;
        Content = content;
    }
}

/// <summary>Options mirroring sidecar config["openai"].</summary>
public sealed class ChatCompletionsOptions
{
    public string ApiBase { get; set; } = "https://api.openai.com/v1";
    public string ApiKey { get; set; } = string.Empty;
    public string Model { get; set; } = "gpt-4o-mini";
    public double Temperature { get; set; } = 0.9;
    public int? MaxTokens { get; set; } = 220;
    public string MaxTokensField { get; set; } = "max_tokens";
    public double TimeoutSeconds { get; set; } = 30;
    public bool JsonMode { get; set; }
    public Dictionary<string, object?> ExtraBody { get; } = new(StringComparer.Ordinal);
    public Dictionary<string, string> ExtraHeaders { get; } = new(StringComparer.Ordinal);
}

/// <summary>
/// Builds an OpenAI-compatible Chat Completions request without any network I/O.
/// URL normalization and body fields mirror sidecar normalize_chat_url() and
/// chat_completions() in emotion_server.py.
/// </summary>
public static class ChatCompletionsRequest
{
    /// <summary>
    /// Accepts .../chat/completions, .../v1, or a bare origin; always returns a full
    /// chat-completions endpoint. A bare origin gets /v1/chat/completions, a /v1
    /// base gets /chat/completions, any other path gets /chat/completions appended.
    /// </summary>
    public static string NormalizeChatUrl(string? apiBase)
    {
        string b = (apiBase ?? string.Empty).Trim().TrimEnd('/');
        if (b.Length == 0)
            throw new ArgumentException("openai.api_base is empty", nameof(apiBase));
        if (b.EndsWith("/chat/completions", StringComparison.Ordinal))
            return b;

        string path = string.Empty;
        if (Uri.TryCreate(b, UriKind.Absolute, out Uri? uri))
            path = uri.AbsolutePath;
        if (path.Length == 0 || path == "/")
            return b + "/v1/chat/completions";
        if (b.EndsWith("/v1", StringComparison.Ordinal))
            return b + "/chat/completions";
        return b + "/chat/completions";
    }

    public static Dictionary<string, object?> BuildBody(ChatCompletionsOptions options, IEnumerable<ChatMessage> messages)
    {
        if (options is null) throw new ArgumentNullException(nameof(options));
        if (messages is null) throw new ArgumentNullException(nameof(messages));

        var serializedMessages = new List<Dictionary<string, object?>>();
        foreach (ChatMessage message in messages)
        {
            if (message is null) continue;
            serializedMessages.Add(new Dictionary<string, object?>
            {
                ["role"] = message.Role ?? string.Empty,
                ["content"] = message.Content ?? string.Empty,
            });
        }

        var body = new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["model"] = options.Model ?? "gpt-4o-mini",
            ["messages"] = serializedMessages,
            ["temperature"] = options.Temperature,
        };

        // Python: if oai.get("max_tokens"): body[mtf] = int(...). Zero is omitted.
        if (options.MaxTokens.HasValue && options.MaxTokens.Value != 0)
        {
            string field = string.IsNullOrWhiteSpace(options.MaxTokensField) ? "max_tokens" : options.MaxTokensField;
            body[field] = options.MaxTokens.Value;
        }
        if (options.JsonMode)
            body["response_format"] = new Dictionary<string, object?> { ["type"] = "json_object" };

        // Python: body.update(extra) — extra_body can replace any earlier key.
        foreach (KeyValuePair<string, object?> kv in options.ExtraBody)
            body[kv.Key] = kv.Value;

        return body;
    }

    public static string SerializeBody(ChatCompletionsOptions options, IEnumerable<ChatMessage> messages)
    {
        var jsonOptions = new JsonSerializerOptions
        {
            Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
            WriteIndented = false,
        };
        return JsonSerializer.Serialize(BuildBody(options, messages), jsonOptions);
    }

    public static Dictionary<string, string> BuildHeaders(ChatCompletionsOptions options)
    {
        if (options is null) throw new ArgumentNullException(nameof(options));
        var headers = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["Content-Type"] = "application/json",
            ["Accept"] = "application/json",
        };
        string key = (options.ApiKey ?? string.Empty).Trim();
        if (key.Length > 0)
            headers["Authorization"] = "Bearer " + key;
        foreach (KeyValuePair<string, string> kv in options.ExtraHeaders)
            headers[kv.Key] = kv.Value;
        return headers;
    }

    public static HttpRequestMessage CreateHttpRequest(ChatCompletionsOptions options, IEnumerable<ChatMessage> messages)
    {
        string json = SerializeBody(options, messages);
        var request = new HttpRequestMessage(HttpMethod.Post, NormalizeChatUrl(options.ApiBase));
        var content = new ByteArrayContent(Encoding.UTF8.GetBytes(json));
        foreach (KeyValuePair<string, string> kv in BuildHeaders(options))
        {
            if (string.Equals(kv.Key, "Content-Type", StringComparison.OrdinalIgnoreCase))
                content.Headers.TryAddWithoutValidation(kv.Key, kv.Value);
            else
                request.Headers.TryAddWithoutValidation(kv.Key, kv.Value);
        }
        request.Content = content;
        return request;
    }
}
