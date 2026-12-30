using System.Text.RegularExpressions;

namespace FluentFlow.CourseImporter.Phrases;

/// <summary>
/// Nome de um áudio de frase. Os formatos são vários ("GH3 - 1. text", "Dialog10 - 01. text", "02_1_text", "1. text")
/// e o texto vem sem apóstrofos nem pontuação e, muitas vezes, cortado.
/// </summary>
public partial record AudioName(string Stem, int Number, int Sub, string Text)
{
    [GeneratedRegex(@"^(?:[\p{L}]+\s*\d*\s*-\s*)?(?:Audio\s*)?(?<n>\d{1,3})(?:_(?<s>\d{1,2})(?=_))?(?:\s*[._-]\s*|\s+|$)(?<t>.*)$", RegexOptions.IgnoreCase)]
    private static partial Regex Pattern();

    public static AudioName Parse(string fileName)
    {
        var stem = Path.GetFileNameWithoutExtension(fileName.Replace('\\', '/').Split('/')[^1]).Trim();
        var m = Pattern().Match(stem);
        return m.Success
            ? new AudioName(stem, int.Parse(m.Groups["n"].Value), m.Groups["s"].Success ? int.Parse(m.Groups["s"].Value) : 0, Words(m.Groups["t"].Value))
            : new AudioName(stem, int.MaxValue, 0, Words(stem));
    }

    /// <summary>Id estável: depende só do nome do ficheiro, para as revisões e os cartões sobreviverem a uma nova importação.</summary>
    public string Id => PhraseText.Slug(Stem);

    // Restos do nome original: "Which way is security_UNIT"
    [GeneratedRegex(@"\s+UNIT\s*\d*$")]
    private static partial Regex Leftover();

    private static string Words(string text) => Leftover().Replace(PhraseText.Clean(text.Replace('_', ' ')), "");
}
