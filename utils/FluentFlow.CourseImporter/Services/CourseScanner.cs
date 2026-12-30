using System.IO.Enumeration;
using System.Text.RegularExpressions;
using FluentFlow.Core.Enums;
using FluentFlow.CourseImporter.Models;

namespace FluentFlow.CourseImporter.Services;

public record SourceAsset(LessonAssetKind Kind, string File);

/// <summary>Ficheiros de uma aula, já classificados, e o que merece atenção.</summary>
public class LessonFiles
{
    public required LessonConfig Config { get; init; }
    public string? Folder { get; init; }
    public List<SourceAsset> Assets { get; } = [];
    public List<string> PhraseZips { get; } = [];
    // Áudios de frases fora de um zip (aulas de revisão)
    public List<string> LooseAudios { get; } = [];
    public List<string> Notes { get; } = [];
}

/// <summary>Só lê: diz o que há em cada pasta do curso, sem copiar nem alterar nada.</summary>
public static partial class CourseScanner
{
    [GeneratedRegex(@"^\s*0*(\d+)\s*-")]
    private static partial Regex FolderNumber();

    [GeneratedRegex(@"^Audio\s*\d+", RegexOptions.IgnoreCase)]
    private static partial Regex LooseAudio();

    public static List<LessonFiles> Scan(CourseConfig course, UnitConfig unit)
    {
        var folder = Path.Combine(course.SourceDirectory, Path.Combine(unit.Folder.Split('/', '\\')));
        if (!Directory.Exists(folder)) throw new ImporterException($"Pasta da unidade {unit.Number} não encontrada: {folder}");

        var folders = Directory.GetDirectories(folder)
            .Select(d => (Path: d, Match: FolderNumber().Match(Path.GetFileName(d))))
            .Where(d => d.Match.Success)
            .ToLookup(d => int.Parse(d.Match.Groups[1].Value), d => d.Path);

        return [.. unit.Lessons.OrderBy(l => l.Number).Select(l => Lesson(course, l, folders[l.Number].FirstOrDefault()))];
    }

    private static LessonFiles Lesson(CourseConfig course, LessonConfig config, string? folder)
    {
        var lesson = new LessonFiles { Config = config, Folder = folder };
        if (folder is null)
        {
            lesson.Notes.Add("pasta da aula não encontrada");
            return lesson;
        }

        // Só a pasta da aula: as subpastas são zips extraídos à mão
        var ignore = course.Ignore.Concat(config.Ignore).ToList();
        List<string> videos = [], pdfs = [], extras = [], schedules = [];
        foreach (var file in Directory.GetFiles(folder).Order(StringComparer.OrdinalIgnoreCase))
        {
            var name = Path.GetFileName(file);
            if (ignore.Any(p => FileSystemName.MatchesSimpleExpression(p, name))) { lesson.Notes.Add($"ignorado: {name}"); continue; }
            var lower = name.ToLowerInvariant();
            switch (Path.GetExtension(lower))
            {
                case ".mp4": videos.Add(file); break;
                case ".zip": lesson.PhraseZips.Add(file); break;
                case ".pdf" when lower.Contains("cronograma"): schedules.Add(file); break;
                case ".pdf" when lower.Contains("tabela") || lower.Contains("complementar"): extras.Add(file); break;
                case ".pdf": pdfs.Add(file); break;
                case ".mp3" when lower.Contains("walk"): lesson.Assets.Add(new(LessonAssetKind.WalkAndTalk, file)); break;
                case ".mp3" when lower.Contains("audio_1x"): lesson.Assets.Add(new(LessonAssetKind.DialogueOnce, file)); break;
                case ".mp3" when lower.Contains("audio_3x"): lesson.Assets.Add(new(LessonAssetKind.DialogueThreeTimes, file)); break;
                case ".mp3" when lower.Contains("audio_aula"): lesson.Assets.Add(new(LessonAssetKind.LessonAudio, file)); break;
                case ".mp3" when LooseAudio().IsMatch(name): lesson.LooseAudios.Add(file); break;
                default: lesson.Notes.Add($"não reconhecido, fica de fora: {name}"); break;
            }
        }

        // Em duas aulas, o PDF da aula vem com o nome do cronograma
        if (pdfs.Count == 0 && schedules.Count > 0)
        {
            pdfs.AddRange(schedules);
            lesson.Notes.Add($"PDF da aula com nome de cronograma: {Path.GetFileName(schedules[0])}");
        }
        pdfs.AddRange(extras);

        lesson.Assets.InsertRange(0, videos.Select(v => new SourceAsset(LessonAssetKind.Video, v)));
        lesson.Assets.AddRange(pdfs.Select(p => new SourceAsset(LessonAssetKind.Pdf, p)));

        if (videos.Count == 0) lesson.Notes.Add("sem vídeo");
        if (videos.Count > 1) lesson.Notes.Add($"{videos.Count} vídeos: se algum não for desta aula, junta-o a \"ignore\"");
        if (pdfs.Count == 0) lesson.Notes.Add("sem PDF: as frases serão transcritas");
        if (lesson.PhraseZips.Count == 0 && lesson.LooseAudios.Count == 0) lesson.Notes.Add("sem áudios de frases");
        return lesson;
    }
}
