using System.Text.RegularExpressions;

namespace FluentFlow.CourseImporter.Phrases;

/// <summary>
/// Junta a transcrição automática ao nome do ficheiro. O nome diz as palavras certas (mas sem apóstrofos e cortado);
/// a transcrição dá a pontuação, os apóstrofos e o que falta no fim.
/// </summary>
public static partial class TranscriptReconciler
{
    private static readonly Dictionary<string, string[]> Contractions = new(StringComparer.OrdinalIgnoreCase)
    {
        ["can't"] = ["cannot"], ["won't"] = ["will", "not"], ["shan't"] = ["shall", "not"], ["let's"] = ["let", "us"],
        ["ain't"] = ["ain't"], ["gonna"] = ["going", "to"], ["wanna"] = ["want", "to"]
    };

    private static readonly Dictionary<string, string> Suffixes = new()
    {
        ["'m"] = "am", ["'re"] = "are", ["'s"] = "is", ["'ll"] = "will", ["'ve"] = "have", ["'d"] = "would"
    };

    [GeneratedRegex(@"^(?<p>[^\p{L}\p{N}]*)(?<w>.*?)(?<s>[^\p{L}\p{N}]*)$")]
    private static partial Regex Parts();

    [GeneratedRegex(@"\[[^\]]*\]|\([^)]*\)|♪")]
    private static partial Regex Noise();

    public static string[] Expand(string word)
    {
        var w = word.ToLowerInvariant().Replace('’', '\'');
        if (Contractions.TryGetValue(w, out var known)) return known;
        if (w.EndsWith("n't") && w.Length > 3) return [w[..^3], "not"];
        foreach (var (suffix, full) in Suffixes)
            if (w.EndsWith(suffix) && w.Length > suffix.Length) return [w[..^suffix.Length], full];
        return [w];
    }

    /// <summary>Chave comum às variações da mesma frase: "We're busy." e "We are busy." dão a mesma.</summary>
    public static string VariationKey(string text) =>
        string.Concat(PhraseText.Tokens(text).SelectMany(Expand).Select(PhraseText.Compact));

    /// <summary>
    /// "The boats slow" tanto pode ser "boats" como "boat's". Se outro áudio do conjunto disser "The boat is slow", é "boat's".
    /// </summary>
    public static string RestoreApostrophes(string nameText, IEnumerable<string> siblings)
    {
        var others = siblings.Select(PhraseText.Compact).Where(o => o.Length > 5).ToList();
        var words = nameText.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        for (var i = 0; i < words.Length; i++)
            foreach (var (suffix, full) in Suffixes.Append(new("n't", "not")))
            {
                var ending = suffix.Replace("'", "");
                if (words[i].Length <= ending.Length || !words[i].EndsWith(ending, StringComparison.OrdinalIgnoreCase)) continue;
                var stem = words[i][..^ending.Length];
                var expanded = PhraseText.Compact(string.Concat(words[..i]) + stem + full + string.Concat(words[(i + 1)..]));
                // Os nomes podem estar cortados em sítios diferentes
                if (!others.Any(o => o.StartsWith(expanded, StringComparison.Ordinal) ||
                    (o.Length > PhraseText.Compact(string.Concat(words[..i]) + stem + full).Length && expanded.StartsWith(o, StringComparison.Ordinal)))) continue;
                words[i] = stem + suffix;
                break;
            }
        return string.Join(' ', words);
    }

    /// <returns>O texto final e se o nome e a transcrição concordam.</returns>
    public static (string Text, bool Agrees) Reconcile(string nameText, string transcript)
    {
        transcript = PhraseText.Clean(Noise().Replace(transcript, " "));
        // Aspas à volta da frase toda são invenção da transcrição
        if (transcript.Length > 2 && (transcript[0] is '"' or '“') && (transcript[^1] is '"' or '”')) transcript = transcript[1..^1].Trim();
        if (transcript.Length == 0) return (Sentence(nameText), false);
        if (nameText.Length == 0) return (transcript, true);

        var words = transcript.Split(' ').Select(w => Parts().Match(w)).Where(m => m.Groups["w"].Length > 0).ToList();
        var name = nameText.Split(' ', StringSplitOptions.RemoveEmptyEntries).ToList();
        var output = new List<string>();
        int i = 0, j = 0;
        var misheard = 0;
        while (i < name.Count && j < words.Count)
        {
            var heard = words[j].Groups["w"].Value;
            var written = PhraseText.Compact(name[i]);
            var compact = PhraseText.Compact(heard);
            string pre = words[j].Groups["p"].Value, post = words[j].Groups["s"].Value;

            // Iguais, ou a última palavra do nome está cortada
            if (compact == written || (i == name.Count - 1 && written.Length > 0 && compact.StartsWith(written, StringComparison.Ordinal)))
            {
                output.Add(pre + (name[i].Contains('\'') ? name[i] : heard) + post);
                i++; j++;
                continue;
            }

            // Nome "Were" (We're), transcrição "We are"
            if (j + 1 < words.Count && Contract(heard, words[j + 1].Groups["w"].Value, written) is { } contracted)
            {
                output.Add(pre + contracted + words[j + 1].Groups["s"].Value);
                i++; j += 2;
                continue;
            }

            // Nome "We are", transcrição "We're"
            var full = Expand(heard);
            if (full.Length == 2 && PhraseText.Compact(full[0]) == written && i + 1 < name.Count &&
                (PhraseText.Compact(name[i + 1]) == full[1] || (i + 2 == name.Count && full[1].StartsWith(PhraseText.Compact(name[i + 1]), StringComparison.Ordinal))))
            {
                output.Add(pre + heard[..full[0].Length]);
                output.Add(full[1] + post);
                i += 2; j++;
                continue;
            }

            // Uma só palavra mal ouvida, com a seguinte a bater certo: vale a do nome
            var follows = i + 1 == name.Count ? j + 1 == words.Count
                : j + 1 < words.Count && PhraseText.Compact(words[j + 1].Groups["w"].Value) is var following
                  && (following == PhraseText.Compact(name[i + 1]) || (i + 2 == name.Count && following.StartsWith(PhraseText.Compact(name[i + 1]), StringComparison.Ordinal)));
            if (name.Count > 1 && misheard++ == 0 && follows)
            {
                output.Add(pre + name[i] + post);
                i++; j++;
                continue;
            }

            return (transcript, false);
        }

        if (i < name.Count) return (transcript, false);
        output.AddRange(words.Skip(j).Select(w => w.Value));
        return (Sentence(string.Join(' ', output)), misheard == 0);
    }

    private static string? Contract(string first, string second, string written)
    {
        var s = second.ToLowerInvariant();
        var suffix = s == "not" ? "n't" : Suffixes.FirstOrDefault(x => x.Value == s).Key;
        if (suffix is null) return null;
        var candidate = first + suffix;
        return PhraseText.Compact(candidate) == written ? candidate : null;
    }

    private static string Sentence(string text) =>
        text.Length > 0 && char.IsLower(text[0]) ? char.ToUpperInvariant(text[0]) + text[1..] : text;
}
