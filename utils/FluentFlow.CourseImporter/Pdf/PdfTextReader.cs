using System.Text;
using System.Text.RegularExpressions;
using FluentFlow.CourseImporter.Phrases;
using UglyToad.PdfPig;
using UglyToad.PdfPig.Content;

namespace FluentFlow.CourseImporter.Pdf;

/// <summary>Lê o PDF por blocos de estilo: o inglês e o português têm letra diferente (peso, itálico ou tamanho).</summary>
public static partial class PdfTextReader
{
    // Cabeçalhos e números de página
    private const double SmallestSize = 15;

    [GeneratedRegex(@"^(?:(?<e>Examples?|Exemplos?)|(?<t>Translation|Tradução))\s*\d*\s*:\s*", RegexOptions.IgnoreCase)]
    private static partial Regex LabelPattern();

    [GeneratedRegex(@"^\d{1,3}\s*\.\s*(?=\D|$)")]
    private static partial Regex NumberPattern();

    [GeneratedRegex(@"^[A-D]\s*:\s*(?=\p{Lu})")]
    private static partial Regex SpeakerPattern();

    [GeneratedRegex(@"\s+[-–—]\s+")]
    private static partial Regex PairPattern();

    private sealed record Glyph(string Value, double Left, double Right, bool Bold, bool Italic, double Size);

    public static List<TextBlock> Read(string file)
    {
        using var document = PdfDocument.Open(file);
        var blocks = new List<TextBlock>();
        foreach (var page in document.GetPages())
        {
            TextBlock? current = null;
            foreach (var line in Lines(page))
            {
                if (Parse(line.Glyphs, page.Number, line.Top) is not { } block) continue;

                var continues = current is not null && !block.Numbered && block.Label == BlockLabel.None
                    && block.InlineTranslation is null && current.InlineTranslation is null
                    && current.SameStyle(block) && block.Top - current.Bottom < block.Size * 0.95;
                if (continues)
                {
                    current!.Text += " " + block.Text;
                    current.Bottom = block.Bottom;
                }
                else blocks.Add(current = block);
            }
        }
        foreach (var block in blocks) block.Text = PhraseText.Clean(block.Text);
        return blocks;
    }

    private static IEnumerable<(double Top, List<Glyph> Glyphs)> Lines(Page page)
    {
        var lines = new List<(double Y, List<Glyph> Glyphs)>();
        foreach (var letter in page.Letters.Where(l => l.PointSize >= SmallestSize).OrderByDescending(l => l.StartBaseLine.Y))
        {
            var font = letter.FontName ?? "";
            var glyph = new Glyph(letter.Value, letter.StartBaseLine.X, letter.EndBaseLine.X, IsBold(font), IsItalic(font), letter.PointSize);
            // Na mesma linha pode haver letras de tamanhos diferentes, com a base ligeiramente ao lado
            var at = lines.FindIndex(l => Math.Abs(l.Y - letter.StartBaseLine.Y) < letter.PointSize * 0.25);
            if (at < 0) lines.Add((letter.StartBaseLine.Y, [glyph]));
            else lines[at].Glyphs.Add(glyph);
        }

        foreach (var (y, glyphs) in lines)
        {
            glyphs.Sort((a, b) => a.Left.CompareTo(b.Left));
            // Texto desenhado duas vezes (contorno e preenchimento)
            for (var i = glyphs.Count - 1; i > 0; i--)
                if (glyphs[i].Value == glyphs[i - 1].Value && glyphs[i].Value.Trim().Length > 0 && glyphs[i].Left - glyphs[i - 1].Left < 1)
                    glyphs.RemoveAt(i);

            // Colunas
            var start = 0;
            for (var i = 1; i <= glyphs.Count; i++)
            {
                var gap = i < glyphs.Count ? glyphs[i].Left - glyphs[i - 1].Right : double.MaxValue;
                var pair = i < glyphs.Count && glyphs[i].Value is "-" or "–";
                if (gap <= glyphs[i - 1].Size * 2.5 || (pair && i < glyphs.Count)) continue;
                yield return (page.Height - y, glyphs[start..i]);
                start = i;
            }
        }
    }

    private static TextBlock? Parse(List<Glyph> glyphs, int page, double baseline)
    {
        var sb = new StringBuilder();
        var origin = new List<Glyph>();
        for (var i = 0; i < glyphs.Count; i++)
        {
            var g = glyphs[i];
            var needsSpace = i > 0 && g.Value.Trim().Length > 0 && sb.Length > 0 && sb[^1] != ' ' && g.Left - glyphs[i - 1].Right > g.Size * 0.18;
            if (needsSpace) { sb.Append(' '); origin.Add(g); }
            foreach (var c in g.Value) { sb.Append(c == '\u00a0' ? ' ' : c); origin.Add(g); }
        }

        var text = sb.ToString();
        var from = text.Length - text.TrimStart().Length;
        var label = BlockLabel.None;
        var numbered = false;
        if (LabelPattern().Match(text[from..]) is { Success: true } l)
        {
            label = l.Groups["t"].Success ? BlockLabel.Translation : BlockLabel.Example;
            from += l.Length;
        }
        else if (NumberPattern().Match(text[from..]) is { Success: true } n)
        {
            numbered = true;
            from += n.Length;
        }
        if (SpeakerPattern().Match(text[from..]) is { Success: true } s) { from += s.Length; numbered = true; }

        var body = text[from..].TrimEnd();
        if (body.Length == 0) return null;
        var style = Style(origin.GetRange(from, body.Length));

        string? translation = null;
        foreach (Match m in PairPattern().Matches(body))
        {
            if (m.Index == 0) continue;
            var left = Style(origin.GetRange(from, m.Index));
            var right = Style(origin.GetRange(from + m.Index + m.Length, body.Length - m.Index - m.Length));
            if (!left.Bold || right.Bold) continue;
            translation = PhraseText.Clean(body[(m.Index + m.Length)..]);
            body = body[..m.Index];
            style = left;
            break;
        }

        return new TextBlock
        {
            Page = page, Text = body, Bold = style.Bold, Italic = style.Italic, Size = style.Size, Label = label,
            Numbered = numbered, InlineTranslation = translation, Top = baseline - style.Size, Bottom = baseline
        };
    }

    /// <summary>Estilo da maioria das letras: uma palavra a negrito não muda o da linha.</summary>
    private static (bool Bold, bool Italic, double Size) Style(List<Glyph> glyphs)
    {
        var visible = glyphs.Where(g => g.Value.Trim().Length > 0).ToList();
        if (visible.Count == 0) return default;
        return (visible.Count(g => g.Bold) * 2 > visible.Count, visible.Count(g => g.Italic) * 2 > visible.Count,
            Math.Round(visible.GroupBy(g => Math.Round(g.Size)).MaxBy(g => g.Count())!.Key));
    }

    private static bool IsBold(string font) =>
        font.Contains("bold", StringComparison.OrdinalIgnoreCase) || font.Contains("Extrabld", StringComparison.OrdinalIgnoreCase)
        || font.Contains("Black", StringComparison.OrdinalIgnoreCase);

    private static bool IsItalic(string font) =>
        font.Contains("Italic", StringComparison.OrdinalIgnoreCase) || font.Contains("Oblique", StringComparison.OrdinalIgnoreCase)
        || font.EndsWith("It", StringComparison.Ordinal);
}
