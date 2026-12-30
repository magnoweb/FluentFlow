using System.Text.RegularExpressions;

namespace FluentFlow.Core.Common;

public enum WordStatus { Ok, Typo, Wrong }

/// <param name="Text">A palavra com a pontuação e o espaço que a seguem.</param>
public record GradedWord(string Text, WordStatus Status);

public record Grade(bool IsCorrect, int Accuracy, IReadOnlyList<GradedWord> Answer, IReadOnlyList<GradedWord> Expected);

/// <summary>
/// Compara uma resposta em inglês com a frase esperada, palavra a palavra. Maiúsculas, pontuação, contrações
/// ("I'm" / "I am") e números ("3" / "three") não contam; gralhas pequenas são assinaladas mas aceites.
/// </summary>
public static partial class AnswerGrader
{
    /// <summary>Na fala basta ser entendido: a transcrição também se engana.</summary>
    private const int SpeechPass = 80;

    // Alts: formas aceites. "he's" tanto é "he is" como "he has".
    private readonly record struct Token(string[] Alts, int Word)
    {
        public string Main => Alts[0];
    }

    private static readonly Dictionary<string, string[]> Expansions = new()
    {
        ["can't"] = ["can", "not"], ["cannot"] = ["can", "not"], ["won't"] = ["will", "not"], ["shan't"] = ["shall", "not"],
        ["ain't"] = ["ain't"], ["let's"] = ["let", "us"], ["gonna"] = ["going", "to"], ["wanna"] = ["want", "to"],
        ["gotta"] = ["got", "to"], ["ok"] = ["okay"],
        // Sem apóstrofo, como se escreve à pressa. Fora ficam as que são outras palavras: its, were, well, ill.
        ["im"] = ["i", "am"], ["ive"] = ["i", "have"], ["youre"] = ["you", "are"], ["youve"] = ["you", "have"],
        ["theyre"] = ["they", "are"], ["thats"] = ["that", "is"], ["dont"] = ["do", "not"], ["doesnt"] = ["does", "not"],
        ["didnt"] = ["did", "not"], ["cant"] = ["can", "not"], ["wont"] = ["will", "not"], ["isnt"] = ["is", "not"],
        ["arent"] = ["are", "not"], ["wasnt"] = ["was", "not"], ["werent"] = ["were", "not"], ["couldnt"] = ["could", "not"],
        ["wouldnt"] = ["would", "not"], ["shouldnt"] = ["should", "not"], ["havent"] = ["have", "not"], ["hasnt"] = ["has", "not"],
        // Grafia britânica
        ["favour"] = ["favor"], ["favourite"] = ["favorite"], ["colour"] = ["color"], ["neighbour"] = ["neighbor"],
        ["grey"] = ["gray"], ["theatre"] = ["theater"], ["centre"] = ["center"], ["travelling"] = ["traveling"], ["practise"] = ["practice"]
    };

    private static readonly (string Suffix, string[] Alts)[] Suffixes =
    [
        ("n't", ["not"]), ("'m", ["am"]), ("'re", ["are"]), ("'ll", ["will"]), ("'ve", ["have"]), ("'s", ["is", "has"]), ("'d", ["would", "had"])
    ];

    private static readonly Dictionary<string, int> Numbers = new()
    {
        ["zero"] = 0, ["one"] = 1, ["two"] = 2, ["three"] = 3, ["four"] = 4, ["five"] = 5, ["six"] = 6, ["seven"] = 7, ["eight"] = 8,
        ["nine"] = 9, ["ten"] = 10, ["eleven"] = 11, ["twelve"] = 12, ["thirteen"] = 13, ["fourteen"] = 14, ["fifteen"] = 15,
        ["sixteen"] = 16, ["seventeen"] = 17, ["eighteen"] = 18, ["nineteen"] = 19, ["twenty"] = 20, ["thirty"] = 30, ["forty"] = 40,
        ["fifty"] = 50, ["sixty"] = 60, ["seventy"] = 70, ["eighty"] = 80, ["ninety"] = 90, ["hundred"] = 100
    };

    // Trocar uma destas por outra parecida é um erro, não uma gralha: then/than, were/where, want/went
    private static readonly HashSet<string> CommonWords =
    [
        "than", "then", "that", "them", "they", "this", "these", "those", "there", "their", "where", "were", "when", "what", "want", "went",
        "will", "well", "with", "have", "hive", "here", "hear", "live", "leave", "love", "like", "look", "took", "take", "make", "made",
        "your", "you", "our", "hour", "his", "her", "him", "has", "had", "was", "are", "can", "could", "would", "should", "does", "done",
        "from", "form", "for", "four", "come", "came", "some", "same", "know", "now", "new", "knew", "thing", "think", "thank", "bring",
        "buy", "bye", "week", "weak", "walk", "work", "word", "world", "won", "one", "right", "write", "read", "ready", "road", "ride",
        "see", "sea", "say", "says", "said", "sit", "set", "seat", "meet", "meat", "eat", "ate", "late", "later", "letter", "better",
        "good", "food", "feel", "fell", "fill", "full", "find", "fine", "found", "first", "last", "least", "best", "beach", "back",
        "give", "gave", "get", "got", "going", "doing", "being", "been", "tell", "told", "talk", "time", "times", "who", "how", "why",
        "house", "horse", "must", "most", "much", "many", "more", "move", "need", "next", "not", "note", "off", "often", "only", "open",
        "over", "never", "ever", "every", "very", "just", "quite", "quiet", "lose", "loose", "loss", "lost", "cost", "call", "tall"
    ];

    [GeneratedRegex(@"\([^)]*\)|\[[^\]]*\]")]
    private static partial Regex Asides();

    [GeneratedRegex(@"[\p{L}\p{N}]+(?:['.][\p{L}\p{N}]+)*")]
    private static partial Regex Words();

    public static Grade GradeText(string expected, string answer) => Evaluate(expected, answer, spoken: false);

    public static Grade GradeSpeech(string expected, string transcript) => Evaluate(expected, transcript, spoken: true);

    /// <summary>Forma comum a todas as variações aceites. Serve para saber se duas frases são a mesma.</summary>
    public static string Normalize(string text) => string.Join(' ', Split(text).Tokens.Select(t => t.Main));

    public static int WordCount(string text) => Words().Count(Clean(text));

    private static Grade Evaluate(string expected, string answer, bool spoken)
    {
        var (want, wantWords) = Split(expected);
        var (got, gotWords) = Split(answer);
        var wantStatus = new WordStatus[wantWords.Count];
        var gotStatus = new WordStatus[gotWords.Count];
        if (want.Count == 0 || got.Count == 0)
        {
            Array.Fill(wantStatus, WordStatus.Wrong);
            Array.Fill(gotStatus, WordStatus.Wrong);
            return new(false, 0, Words(gotWords, gotStatus), Words(wantWords, wantStatus));
        }

        // "know it all" / "know-it-all", "it self" / "itself": só mudam os espaços
        if (string.Concat(want.Select(t => t.Main)) == string.Concat(got.Select(t => t.Main)))
            return new(true, 100, Words(gotWords, gotStatus), Words(wantWords, wantStatus));

        int matched = 0, typos = 0;
        var negation = true;
        foreach (var (i, j) in Align(want, got))
        {
            var status = i < 0 || j < 0 ? WordStatus.Wrong : Compare(want[i], got[j]);
            if (status != WordStatus.Wrong) matched++;
            if (status == WordStatus.Typo) typos++;
            if (status == WordStatus.Wrong && ((i >= 0 && want[i].Main == "not") || (j >= 0 && got[j].Main == "not"))) negation = false;
            // Uma contração vale pelo pior dos seus pedaços
            if (i >= 0) wantStatus[want[i].Word] = Worst(wantStatus[want[i].Word], status);
            if (j >= 0) gotStatus[got[j].Word] = Worst(gotStatus[got[j].Word], status);
        }

        var accuracy = (int)Math.Round(100.0 * matched / Math.Max(want.Count, got.Count));
        var correct = spoken
            ? accuracy >= SpeechPass && negation // "can" por "can't" diz o contrário
            : matched == want.Count && matched == got.Count && typos <= Math.Max(1, want.Count / 6);
        // 99,6% arredondado não pode parecer perfeito
        if (!correct && accuracy == 100) accuracy = 99;
        return new(correct, accuracy, Words(gotWords, gotStatus), Words(wantWords, wantStatus));
    }

    /// <summary>Alinhamento com menos diferenças. -1 = falta desse lado.</summary>
    private static List<(int Want, int Got)> Align(List<Token> want, List<Token> got)
    {
        var cost = new double[want.Count + 1, got.Count + 1];
        for (var i = 1; i <= want.Count; i++) cost[i, 0] = i;
        for (var j = 1; j <= got.Count; j++) cost[0, j] = j;
        for (var i = 1; i <= want.Count; i++)
            for (var j = 1; j <= got.Count; j++)
                cost[i, j] = Math.Min(cost[i - 1, j - 1] + Difference(want[i - 1], got[j - 1]), Math.Min(cost[i - 1, j], cost[i, j - 1]) + 1);

        var pairs = new List<(int, int)>();
        for (int i = want.Count, j = got.Count; i > 0 || j > 0;)
        {
            if (i > 0 && j > 0 && Same(cost[i, j], cost[i - 1, j - 1] + Difference(want[i - 1], got[j - 1]))) pairs.Add((--i, --j));
            else if (i > 0 && Same(cost[i, j], cost[i - 1, j] + 1)) pairs.Add((--i, -1));
            else pairs.Add((-1, --j));
        }
        return pairs;

        static bool Same(double a, double b) => Math.Abs(a - b) < 1e-9;
    }

    private static double Difference(Token a, Token b) => Compare(a, b) switch { WordStatus.Ok => 0, WordStatus.Typo => 0.5, _ => 1 };

    private static WordStatus Compare(Token want, Token got)
    {
        if (want.Alts.Any(a => got.Alts.Contains(a))) return WordStatus.Ok;
        string a = want.Main, b = got.Main;
        if (a.Length < 4 || !a.All(char.IsLetter) || !b.All(char.IsLetter) || CommonWords.Contains(b)) return WordStatus.Wrong;
        return Edits(a, b) <= (a.Length >= 8 ? 2 : 1) ? WordStatus.Typo : WordStatus.Wrong;
    }

    // Trocar duas letras seguidas conta como uma só gralha
    private static int Edits(string a, string b)
    {
        var d = new int[a.Length + 1, b.Length + 1];
        for (var i = 0; i <= a.Length; i++) d[i, 0] = i;
        for (var j = 0; j <= b.Length; j++) d[0, j] = j;
        for (var i = 1; i <= a.Length; i++)
            for (var j = 1; j <= b.Length; j++)
            {
                d[i, j] = Math.Min(Math.Min(d[i - 1, j], d[i, j - 1]) + 1, d[i - 1, j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1));
                if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) d[i, j] = Math.Min(d[i, j], d[i - 2, j - 2] + 1);
            }
        return d[a.Length, b.Length];
    }

    private static string Clean(string text) =>
        Asides().Replace(text.Replace('’', '\'').Replace('‘', '\'').Replace('`', '\'').Replace('´', '\''), " ").Trim();

    private static (List<Token> Tokens, List<string> Words) Split(string text)
    {
        text = Clean(text);
        var tokens = new List<Token>();
        var words = new List<string>();
        var matches = Words().Matches(text);
        for (var i = 0; i < matches.Count; i++)
        {
            var from = i == 0 ? 0 : matches[i].Index;
            words.Add(text[from..(i + 1 < matches.Count ? matches[i + 1].Index : text.Length)]);
            foreach (var alts in Expand(matches[i].Value.ToLowerInvariant().Replace(".", ""))) tokens.Add(new(alts, i));
        }
        return (tokens, words);
    }

    private static IEnumerable<string[]> Expand(string word)
    {
        if (Expansions.TryGetValue(word, out var full)) return full.Select(w => new[] { w });
        foreach (var (suffix, alts) in Suffixes)
            if (word.Length > suffix.Length && word.EndsWith(suffix, StringComparison.Ordinal)) return [[word[..^suffix.Length]], alts];
        if (Numbers.TryGetValue(word, out var n)) return [[n.ToString()]];
        // 45 → 40 5, como em "forty-five"
        if (int.TryParse(word, out n) && n is > 20 and < 100 && n % 10 != 0) return [[(n - n % 10).ToString()], [(n % 10).ToString()]];
        return n == 100 ? [["1"], ["100"]] : [[word]];
    }

    private static WordStatus Worst(WordStatus a, WordStatus b) => (WordStatus)Math.Max((int)a, (int)b);

    private static List<GradedWord> Words(List<string> words, WordStatus[] status) => [.. words.Select((w, i) => new GradedWord(w, status[i]))];
}
