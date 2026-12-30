using System.Text.RegularExpressions;
using FluentFlow.CourseImporter.Pdf;

namespace FluentFlow.CourseImporter.Phrases;

/// <param name="Doubtful">O texto foi encontrado, mas não com certeza.</param>
public record PhraseMatch(string Text, string? Translation, bool Doubtful);

/// <summary>
/// Junta cada áudio à frase do PDF e à tradução que vem logo a seguir.
/// O nome do áudio é só o começo da frase, por isso o fim decide-se pelo texto do PDF.
/// </summary>
public static partial class PhraseMatcher
{
    [GeneratedRegex(@"\s*\([^)]*\)")]
    private static partial Regex Parentheses();

    // "want to (wanna)": o áudio pode dizer só a forma reduzida
    [GeneratedRegex(@"\S+\s+\S+\s*\((?=[^)]*\))|\)")]
    private static partial Regex ReducedForm();

    [GeneratedRegex(@"\S+\s*\((?=[^)]*\))|\)")]
    private static partial Regex ReducedWord();

    private sealed record View(int Block, Compacted Compact, List<int> Sentences);

    private sealed record Hit(int Block, int Start, int End, bool Complete, bool Fuzzy, double Score);

    public static IReadOnlyList<PhraseMatch?> Match(IReadOnlyList<AudioName> names, IReadOnlyList<TextBlock> blocks)
    {
        var views = Views(blocks);
        var hits = new Hit?[names.Count];
        var last = -1;
        for (var i = 0; i < names.Count; i++)
        {
            hits[i] = Find(PhraseText.Compact(names[i].Text), blocks, views, last);
            if (hits[i] is { } hit) last = hit.Block;
        }

        return [.. hits.Select(h => h is null ? null : Build(h, hits, blocks))];
    }

    private static List<View> Views(IReadOnlyList<TextBlock> blocks)
    {
        var views = new List<View>();
        for (var i = 0; i < blocks.Count; i++)
        {
            var text = blocks[i].Text;
            // Explicações e traduções não são frases do áudio
            if (PhraseText.PortugueseScore(text) > 1) continue;
            var sentences = PhraseText.SentenceStarts(text);
            views.Add(new View(i, new Compacted(text), sentences));
            if (!text.Contains('(')) continue;
            foreach (var pattern in new[] { Parentheses(), ReducedForm(), ReducedWord() })
                views.Add(new View(i, new Compacted(text, [.. pattern.Matches(text).Select(m => (m.Index, m.Index + m.Length))]), sentences));
        }
        return views;
    }

    private static Hit? Find(string name, IReadOnlyList<TextBlock> blocks, List<View> views, int last)
    {
        if (name.Length < 2) return null;
        Hit? best = null;
        foreach (var view in views)
        {
            var compact = view.Compact;
            for (var at = compact.Text.IndexOf(name, StringComparison.Ordinal); at >= 0; at = compact.Text.IndexOf(name, at + 1, StringComparison.Ordinal))
                Keep(Evaluate(view, at, name.Length, false));
        }
        if (best is not null || name.Length < 6) return best;

        // Gralhas no nome do ficheiro ou no PDF: aceita poucas diferenças, só a partir do início de uma frase
        var allowed = Math.Max(1, name.Length * 15 / 100);
        foreach (var view in views)
            foreach (var start in view.Sentences)
            {
                var at = Array.FindIndex(view.Compact.Origin, o => o >= start);
                if (at < 0) continue;
                var (length, distance) = Enumerable.Range(name.Length - allowed, allowed * 2 + 1)
                    .Select(n => Math.Min(n, view.Compact.Text.Length - at)).Where(n => n > 0).Distinct()
                    .Select(n => (n, PhraseText.Distance(name, view.Compact.Text.Substring(at, n))))
                    .MinBy(x => x.Item2);
                if (distance <= allowed && Evaluate(view, at, length, true) is { } hit)
                    Keep(hit with { Score = hit.Score - distance * 10 });
            }
        return best;

        void Keep(Hit? hit)
        {
            if (hit is not null && (best is null || hit.Score > best.Score)) best = hit;
        }

        Hit? Evaluate(View view, int at, int length, bool fuzzy)
        {
            var block = blocks[view.Block];
            var origin = view.Compact.Origin;
            var from = origin[at];
            if (from > 0 && char.IsLetterOrDigit(block.Text[from - 1])) return null; // começa a meio de uma palavra

            double score = 100;
            var sentence = view.Sentences.Last(s => s <= from);
            var startsSentence = at == 0 || origin[at - 1] < sentence;
            if (!startsSentence) score -= 40;
            else if (sentence > 0) score -= 5;

            // Acaba onde acaba uma frase? Então o nome não está cortado.
            var next = at + length;
            var complete = next == origin.Length || view.Sentences.Any(s => s > origin[next - 1] && s <= origin[next]);
            if (complete) score += 5;
            if (at == 0 && next == origin.Length) score += 10;
            // Uma expressão curta a meio de um texto quase nunca é a frase certa
            if (!complete && length < 12) score -= 40;
            if (!startsSentence && length < 12) return null;

            if (TranslationOf(view.Block, blocks) is not null) score += 6;
            // "It's my treat - É por minha conta" é uma nota de vocabulário: a frase do diálogo é melhor
            if (block.InlineTranslation is not null) score -= 20;
            if (view.Block >= last) score += 3 - Math.Min(2, (view.Block - last) * 0.01);
            return new Hit(view.Block, startsSentence ? sentence : from, origin[next - 1] + 1, complete, fuzzy, score);
        }
    }

    private static PhraseMatch Build(Hit hit, Hit?[] all, IReadOnlyList<TextBlock> blocks)
    {
        var block = blocks[hit.Block];
        var starts = PhraseText.SentenceStarts(block.Text);
        var end = starts.Where(s => s >= hit.End).DefaultIfEmpty(block.Text.Length).First();
        if (!hit.Complete)
        {
            // Nome cortado: a frase vai até ao fim do bloco ou até onde começa o áudio seguinte
            end = all.OfType<Hit>().Where(h => h.Block == hit.Block && h.Start > hit.Start && h.Start >= hit.End)
                .Select(h => h.Start).DefaultIfEmpty(block.Text.Length).Min();
        }

        var text = PhraseText.Tidy(block.Text[hit.Start..end]);
        var translation = TranslationOf(hit.Block, blocks);
        var doubtful = hit.Fuzzy || !starts.Contains(hit.Start);

        if (translation is not null && (hit.Start > 0 || end < block.Text.Length))
        {
            // Só parte do bloco: a tradução correspondente só é segura se tiver o mesmo número de frases
            var parts = PhraseText.SentenceStarts(translation);
            var first = starts.IndexOf(hit.Start);
            var after = end == block.Text.Length ? starts.Count : starts.IndexOf(end);
            translation = parts.Count == starts.Count && first >= 0 && after > first
                ? translation[parts[first]..(after == parts.Count ? translation.Length : parts[after])]
                : null;
        }

        translation = translation is null ? null : PhraseText.Clean(translation);
        return new PhraseMatch(text, translation, doubtful);
    }

    private static string? TranslationOf(int index, IReadOnlyList<TextBlock> blocks)
    {
        var block = blocks[index];
        if (block.InlineTranslation is not null) return block.InlineTranslation;
        if (index + 1 >= blocks.Count) return null;
        var next = blocks[index + 1];
        if (next.Page != block.Page || next.InlineTranslation is not null) return null;
        if (next.Text.Count(char.IsLetter) < 2) return null; // "#13", "2/6"
        if (next.Label == BlockLabel.Translation) return next.Text;
        if (next.Label != BlockLabel.None || next.Numbered || next.SameStyle(block)) return null;
        // Longe demais ou claramente inglês: não é a tradução
        if (next.Top - block.Bottom > block.Size * 2.5 || PhraseText.PortugueseScore(next.Text) < 0) return null;
        return next.Text;
    }
}
