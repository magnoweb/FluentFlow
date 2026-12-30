using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;

namespace FluentFlow.CourseImporter.Phrases;

/// <summary>Comparação e limpeza de frases.</summary>
public static partial class PhraseText
{
    private static readonly HashSet<string> Portuguese =
    [
        "a", "o", "as", "os", "um", "uma", "de", "da", "do", "das", "dos", "em", "no", "na", "nos", "nas", "por", "para", "pra", "com",
        "que", "não", "nao", "eu", "você", "voce", "vocês", "ele", "ela", "eles", "elas", "nós", "gente", "meu", "minha", "seu", "sua",
        "está", "estou", "estão", "são", "sou", "é", "foi", "ser", "ter", "tem", "tenho", "vou", "vai", "mas", "se", "muito", "mais",
        "isso", "esse", "essa", "este", "esta", "aqui", "quando", "como", "onde", "porque", "quem", "qual", "ou", "e", "ao", "à"
    ];

    private static readonly HashSet<string> English =
    [
        "the", "an", "i", "you", "he", "she", "it", "we", "they", "my", "your", "his", "her", "our", "their", "is", "are", "am", "was",
        "were", "be", "been", "have", "has", "had", "do", "does", "did", "don't", "can", "can't", "could", "will", "would", "should",
        "to", "of", "in", "on", "at", "for", "with", "and", "or", "but", "not", "this", "that", "what", "when", "where", "who", "why",
        "how", "there", "some", "any", "if", "i'm", "it's", "you're", "he's", "she's", "me", "him", "them", "us", "from", "up", "out"
    ];

    [GeneratedRegex(@"[\p{L}\p{N}]+(?:['’][\p{L}]+)*")]
    private static partial Regex Words();

    // Pontuação final seguida de maiúscula, aspas ou parêntesis; as abreviaturas (menos a.m./p.m.) filtram-se à parte
    [GeneratedRegex(@"[.!?…]+[""”’')\]]*\s+(?=[""“‘'(\[]?[\p{Lu}\p{N}])")]
    private static partial Regex SentenceEnds();

    [GeneratedRegex(@"(?:\b(?:Mr|Mrs|Ms|Dr|St|vs|Sr|Sra)|\b(?![ap]\.m)\p{L}\.\p{L})\.$", RegexOptions.IgnoreCase)]
    private static partial Regex Abbreviation();

    [GeneratedRegex(@"\s+")]
    private static partial Regex Spaces();

    /// <summary>Só letras e dígitos, minúsculas e sem acentos: é o que sobrevive nos nomes dos ficheiros.</summary>
    public static string Compact(string text) => new Compacted(text).Text;

    public static string Clean(string text) => Spaces().Replace(text, " ").Trim();

    public static IEnumerable<string> Tokens(string text) =>
        Words().Matches(text).Select(m => m.Value.Replace('’', '\''));

    /// <summary>Positivo = parece português, negativo = parece inglês, zero = não dá para saber.</summary>
    public static int PortugueseScore(string text)
    {
        var score = 0;
        foreach (var token in Tokens(text.ToLowerInvariant()))
        {
            if (Portuguese.Contains(token)) score++;
            else if (English.Contains(token)) score--;
            else if (token.Any(c => "ãõçáéíóúâêô".Contains(c))) score += 2;
        }
        return score;
    }

    /// <summary>Posições onde começa cada frase do texto (a primeira é sempre 0).</summary>
    public static List<int> SentenceStarts(string text)
    {
        var starts = new List<int> { 0 };
        foreach (Match m in SentenceEnds().Matches(text))
        {
            var before = text[starts[^1]..(m.Index + m.Value.TrimEnd().Length)];
            if (!Abbreviation().IsMatch(before)) starts.Add(m.Index + m.Length);
        }
        return starts;
    }

    [GeneratedRegex(@"\s*\((?:express[ãa]o|literalmente|afirmativo|negativo|interrogativo|formal|informal)\)", RegexOptions.IgnoreCase)]
    private static partial Regex Notes();

    /// <summary>Frase pronta a mostrar: sem notas, sem reticências no início, com apóstrofo de teclado.</summary>
    public static string Tidy(string text) =>
        FixCapitals(Clean(Notes().Replace(text, "")).TrimStart('.', '…', ' ').Replace('’', '\''));

    /// <summary>"GOLD DIGGER" → "Gold digger". Deixa o resto como está.</summary>
    public static string FixCapitals(string text)
    {
        var letters = text.Where(char.IsLetter).ToList();
        if (letters.Count < 4 || letters.Any(char.IsLower)) return text;
        var lower = LoneI().Replace(text.ToLowerInvariant(), "I");
        var first = lower.ToList().FindIndex(char.IsLetter);
        return lower[..first] + char.ToUpperInvariant(lower[first]) + lower[(first + 1)..];
    }

    [GeneratedRegex(@"\bi\b")]
    private static partial Regex LoneI();

    /// <summary>Nome seguro e estável para ids e ficheiros: "It_can_t stop." → "it-can-t-stop".</summary>
    public static string Slug(string text, int max = 80)
    {
        var sb = new StringBuilder();
        foreach (var c in Fold(text))
        {
            if (char.IsAsciiLetterOrDigit(c)) sb.Append(char.ToLowerInvariant(c));
            else if (c is not ('\'' or '’') && sb.Length > 0 && sb[^1] != '-') sb.Append('-');
        }
        var slug = sb.ToString();
        return (slug.Length > max ? slug[..max] : slug).Trim('-');
    }

    public static string Fold(string text)
    {
        var sb = new StringBuilder(text.Length);
        foreach (var c in text.Normalize(NormalizationForm.FormD))
            if (CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark) sb.Append(c);
        return sb.ToString();
    }

    public static int Distance(string a, string b)
    {
        var row = Enumerable.Range(0, b.Length + 1).ToArray();
        for (var i = 1; i <= a.Length; i++)
        {
            var diagonal = row[0];
            row[0] = i;
            for (var j = 1; j <= b.Length; j++)
            {
                var above = row[j];
                row[j] = Math.Min(Math.Min(row[j] + 1, row[j - 1] + 1), diagonal + (a[i - 1] == b[j - 1] ? 0 : 1));
                diagonal = above;
            }
        }
        return row[b.Length];
    }
}

/// <summary>Texto compactado que sabe de que posição do original veio cada carácter.</summary>
public class Compacted
{
    public string Text { get; }
    public int[] Origin { get; }

    /// <param name="skip">Intervalos do original a saltar (ex.: o conteúdo de parêntesis).</param>
    public Compacted(string text, IReadOnlyList<(int Start, int End)>? skip = null)
    {
        var sb = new StringBuilder(text.Length);
        var origin = new List<int>(text.Length);
        for (var i = 0; i < text.Length; i++)
        {
            if (skip?.Any(s => i >= s.Start && i < s.End) == true || !char.IsLetterOrDigit(text[i])) continue;
            foreach (var c in PhraseText.Fold(text[i].ToString()).Where(char.IsLetterOrDigit))
            {
                sb.Append(char.ToLowerInvariant(c));
                origin.Add(i);
            }
        }
        Text = sb.ToString();
        Origin = [.. origin];
    }
}
