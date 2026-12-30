using FluentFlow.Core.Common;
using FluentFlow.Core.Enums;

namespace FluentFlow.Infrastructure.Services.Courses;

public record QuizPhrase(Guid Id, Guid LessonId, string Text, string Translation, bool HasAudio, string? GroupKey);

public record QuizDraft(QuizQuestionKind Kind, QuizPhrase Phrase, IReadOnlyList<string>? Options);

/// <summary>Escolhe as perguntas de um quiz. Sem base de dados, para se poder testar.</summary>
public static class QuizBuilder
{
    public const int MaxQuestions = 15;
    // Abaixo disto não há opções suficientes nem variedade
    public const int MinPhrases = 6;
    private const int OptionCount = 4;

    // Do mais fácil para o mais difícil; a fala no fim, para só então pedir o microfone
    private static readonly QuizQuestionKind[] Order = [QuizQuestionKind.Listen, QuizQuestionKind.Dictation, QuizQuestionKind.Write, QuizQuestionKind.Speak];

    /// <summary>Uma frase por grupo de variações e por texto.</summary>
    public static List<QuizPhrase> Distinct(IEnumerable<QuizPhrase> phrases) =>
        [.. phrases.GroupBy(p => p.GroupKey is null ? p.Id.ToString() : $"{p.LessonId}/{p.GroupKey}").Select(g => g.First())
            .DistinctBy(p => AnswerGrader.Normalize(p.Text))];

    public static int CountQuestions(IEnumerable<QuizPhrase> phrases)
    {
        var count = Distinct(phrases).Count;
        return count < MinPhrases ? 0 : Math.Min(count, MaxQuestions);
    }

    /// <param name="missed">Frases erradas da última vez: entram primeiro.</param>
    /// <param name="seen">Frases já perguntadas: entram por último.</param>
    public static List<QuizDraft> Build(IReadOnlyCollection<QuizPhrase> phrases, IReadOnlySet<Guid> missed, IReadOnlySet<Guid> seen, bool speaking, Random random)
    {
        // Sorteia antes de Distinct, para a variação ("We're" / "We are") também mudar
        var pool = Distinct(phrases.OrderBy(p => missed.Contains(p.Id) ? 0 : 1).ThenBy(_ => random.Next()));
        if (pool.Count < MinPhrases) return [];

        // Intercala as aulas: sem isto, uma aula com 57 frases ocupava o quiz quase todo
        pool = [.. pool.GroupBy(p => (Tier: missed.Contains(p.Id) ? 0 : seen.Contains(p.Id) ? 2 : 1, p.LessonId))
            .SelectMany(g => g.Select((p, i) => (Phrase: p, g.Key.Tier, Turn: i, Tie: random.Next())))
            .OrderBy(x => x.Tier).ThenBy(x => x.Turn).ThenBy(x => x.Tie).Select(x => x.Phrase)];

        var kinds = speaking ? Order : Order[..^1];
        var total = Math.Min(pool.Count, MaxQuestions);
        var quota = kinds.Select((k, i) => (Kind: k, Count: total / kinds.Length + (i < total % kinds.Length ? 1 : 0))).ToDictionary(x => x.Kind, x => x.Count);

        var chosen = new List<(QuizQuestionKind Kind, QuizPhrase Phrase)>();
        foreach (var phrase in pool)
        {
            if (chosen.Count == total) break;
            // O tipo com mais lugares por preencher, entre os que servem a esta frase
            var kind = kinds.Where(k => quota[k] > 0 && Suits(k, phrase)).OrderByDescending(k => quota[k]).ThenBy(_ => random.Next()).Cast<QuizQuestionKind?>().FirstOrDefault();
            if (kind is null) continue;
            quota[kind.Value]--;
            chosen.Add((kind.Value, phrase));
        }

        // Lugares que nenhuma frase serviu: outro tipo que sirva
        foreach (var phrase in pool.Except(chosen.Select(c => c.Phrase)).ToList())
        {
            if (chosen.Count == total) break;
            var fits = kinds.Where(k => Suits(k, phrase)).ToList();
            if (fits.Count > 0) chosen.Add((fits[random.Next(fits.Count)], phrase));
        }

        return [.. chosen.OrderBy(c => Array.IndexOf(Order, c.Kind))
            .Select(c => new QuizDraft(c.Kind, c.Phrase, c.Kind == QuizQuestionKind.Listen ? Options(c.Phrase, phrases, random) : null))];
    }

    private static bool Suits(QuizQuestionKind kind, QuizPhrase phrase)
    {
        var words = AnswerGrader.WordCount(phrase.Text);
        return kind switch
        {
            QuizQuestionKind.Listen => phrase.HasAudio,
            // Uma palavra solta não é ditado; uma frase enorme é memória, não inglês
            QuizQuestionKind.Dictation => phrase.HasAudio && words is >= 2 and <= 14,
            QuizQuestionKind.Write => words is >= 2 and <= 12,
            _ => words is >= 2 and <= 14
        };
    }

    /// <summary>Traduções de tamanho parecido, para a certa não se notar pelo comprimento.</summary>
    private static List<string> Options(QuizPhrase phrase, IEnumerable<QuizPhrase> all, Random random)
    {
        var others = all.Select(p => p.Translation).Where(t => Key(t) != Key(phrase.Translation)).DistinctBy(Key)
            .OrderBy(t => Math.Abs(t.Length - phrase.Translation.Length)).Take((OptionCount - 1) * 3).ToArray();
        random.Shuffle(others);
        string[] options = [phrase.Translation, .. others.Take(OptionCount - 1)];
        random.Shuffle(options);
        return [.. options];
    }

    /// <summary>Compara traduções sem ligar a maiúsculas nem pontuação.</summary>
    public static string Key(string text) => string.Concat(text.Where(char.IsLetterOrDigit)).ToLowerInvariant();
}
