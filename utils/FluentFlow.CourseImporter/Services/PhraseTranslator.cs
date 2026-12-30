using System.Net;
using System.Text.Json;

namespace FluentFlow.CourseImporter.Services;

/// <summary>Tradução automática (MyMemory) para as frases sem PDF. Se o serviço falhar, a frase segue sem tradução.</summary>
public class PhraseTranslator(HttpClient http, JsonCache cache, string email, string from, string to)
{
    public bool Stopped { get; private set; }
    public string? StopReason { get; private set; }

    public async Task<string?> TranslateAsync(string text, CancellationToken ct)
    {
        var key = $"{from}|{to}|{text}";
        if (cache.TryGet(key, out var known)) return known;
        if (Stopped) return null;

        var url = $"https://api.mymemory.translated.net/get?q={Uri.EscapeDataString(text)}&langpair={from}|{to}";
        if (email.Length > 0) url += $"&de={Uri.EscapeDataString(email)}";
        try
        {
            using var response = await http.GetAsync(url, ct);
            if (response.StatusCode == HttpStatusCode.TooManyRequests) return Stop("quota diária do MyMemory esgotada");
            if (!response.IsSuccessStatusCode) return Stop($"o MyMemory respondeu {(int)response.StatusCode}");

            using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync(ct));
            var root = json.RootElement;
            // O estado vem ora como número, ora como texto; os avisos de quota vêm no lugar da tradução
            var status = root.TryGetProperty("responseStatus", out var s) ? s.ToString() : "";
            var translated = root.TryGetProperty("responseData", out var d) && d.ValueKind == JsonValueKind.Object
                && d.TryGetProperty("translatedText", out var t) ? t.GetString() : null;
            if (status == "429" || translated?.StartsWith("MYMEMORY WARNING", StringComparison.OrdinalIgnoreCase) == true)
                return Stop("quota diária do MyMemory esgotada");
            if (status != "200" || string.IsNullOrWhiteSpace(translated)) return null;

            translated = WebUtility.HtmlDecode(translated).Trim();
            cache.Set(key, translated);
            return translated;
        }
        catch (Exception ex) when (ex is HttpRequestException or JsonException || (ex is TaskCanceledException && !ct.IsCancellationRequested))
        {
            return Stop($"sem resposta do MyMemory ({ex.Message})");
        }
    }

    private string? Stop(string reason)
    {
        Stopped = true;
        StopReason = reason;
        return null;
    }
}
