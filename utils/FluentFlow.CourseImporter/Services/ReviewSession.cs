using System.Diagnostics;
using FluentFlow.Core.DTOs;

namespace FluentFlow.CourseImporter.Services;

/// <summary>Percorre na consola as frases marcadas para revisão. Cada resposta é gravada logo.</summary>
public class ReviewSession(Corrections corrections, string courseFolder, TextReader input, TextWriter output)
{
    private readonly record struct Item(ManifestLessonDto Lesson, List<ManifestPhraseDto> Phrases);

    public int Run(CourseManifestDto manifest)
    {
        // As variações do mesmo grupo revêem-se juntas: a tradução é a mesma
        var pending = manifest.Lessons.SelectMany(l => l.Phrases
            .Where(p => p.NeedsReview && corrections.Find(l.Id, p.Id) is null)
            .GroupBy(p => p.Group ?? p.Id).Select(g => new Item(l, [.. g]))).ToList();
        if (pending.Count == 0)
        {
            output.WriteLine("Não há frases por rever.");
            return 0;
        }

        output.WriteLine("Enter aceita · t corrige a tradução · e corrige o inglês · o ouve · s salta · q sai");
        var done = 0;
        for (var i = 0; i < pending.Count; i++)
        {
            var (lesson, phrases) = pending[i];
            var reviewed = false;
            while (!reviewed)
            {
                output.WriteLine();
                output.WriteLine($"[{i + 1}/{pending.Count}] {lesson.Title}");
                foreach (var phrase in phrases) output.WriteLine($"  EN  {phrase.Text}");
                output.WriteLine($"  PT  {phrases[0].Translation ?? "(sem tradução)"}");
                output.Write("> ");
                switch (input.ReadLine()?.Trim().ToLowerInvariant())
                {
                    case null or "q": return done;
                    case "s": reviewed = true; break;
                    case "o": foreach (var phrase in phrases) Play(phrase); break;
                    case "t":
                        if (Ask("  PT: ") is { } translation) foreach (var phrase in phrases) phrase.Translation = translation;
                        break;
                    case "e":
                        foreach (var phrase in phrases)
                            if (Ask($"  EN ({phrase.Text}): ") is { } text) phrase.Text = text;
                        break;
                    case "":
                        foreach (var phrase in phrases)
                            corrections.Save(lesson.Id, phrase.Id, new() { Text = phrase.Text, Translation = phrases[0].Translation });
                        done += phrases.Count;
                        reviewed = true;
                        break;
                    default: output.WriteLine("  Opção desconhecida."); break;
                }
            }
        }
        return done;
    }

    // Vazio mantém o que está
    private string? Ask(string prompt)
    {
        output.Write(prompt);
        var answer = input.ReadLine()?.Trim();
        return string.IsNullOrEmpty(answer) ? null : answer;
    }

    private void Play(ManifestPhraseDto phrase)
    {
        if (phrase.Audio is null) return;
        try
        {
            using var _ = Process.Start(new ProcessStartInfo(Path.Combine(courseFolder, Path.Combine(phrase.Audio.Path.Split('/')))) { UseShellExecute = true });
        }
        catch (Exception ex) when (ex is System.ComponentModel.Win32Exception or IOException)
        {
            output.WriteLine($"  Não foi possível abrir o áudio: {ex.Message}");
        }
    }
}
