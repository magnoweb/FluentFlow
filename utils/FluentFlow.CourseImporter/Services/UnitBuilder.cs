using System.IO.Compression;
using System.Security.Cryptography;
using System.Text.Json;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Enums;
using FluentFlow.Core.Interfaces;
using FluentFlow.CourseImporter.Models;
using FluentFlow.CourseImporter.Pdf;
using FluentFlow.CourseImporter.Phrases;
using FluentFlow.Infrastructure.Services.Courses;

namespace FluentFlow.CourseImporter.Services;

public record BuildOptions(bool WithLessonAudio, bool Transcribe, bool Translate);

public class BuildReport
{
    public int WithPdf { get; set; }
    public int Matched { get; set; }
    public int Transcribed { get; set; }
    public int MachineTranslated { get; set; }
    public int WithoutTranslation { get; set; }
    public int NeedsReview { get; set; }
    public int Phrases { get; set; }
    public long Bytes { get; set; }
}

/// <summary>Monta o pacote de uma unidade: a pasta u13 pronta para FTP e o course.json (u13.json) ao lado.</summary>
public class UnitBuilder(
    CourseConfig course, MediaTools media, Corrections corrections, ISpeechToTextService? whisper,
    JsonCache transcriptions, JsonCache indexed, PhraseTranslator translator, string outputDirectory, string tempDirectory, Action<string> log)
{
    // Fora disto (letras por segundo), o texto dificilmente é o do áudio
    private const double SlowestSpeech = 2.5, FastestSpeech = 30;

    private readonly string _courseFolder = Path.Combine(outputDirectory, course.Id);

    private sealed record PhraseAudio(string Source, string Folder, AudioName Name, byte[] Bytes);

    public static string ManifestFile(string outputDirectory, string courseId, int unit) =>
        Path.Combine(outputDirectory, courseId, $"u{unit:00}.json");

    public async Task<(CourseManifestDto Manifest, BuildReport Report)> BuildAsync(UnitConfig unit, BuildOptions options, CancellationToken ct)
    {
        var report = new BuildReport();
        var prefix = $"u{unit.Number:00}";
        var written = new Dictionary<string, ManifestFileDto>(StringComparer.Ordinal); // sha256 do original → ficheiro já no pacote
        var zipsDone = new Dictionary<string, int>(StringComparer.Ordinal);
        var manifest = new CourseManifestDto
        {
            FormatVersion = CourseManifestDto.CurrentFormatVersion,
            Course = new() { Id = course.Id, Title = course.Title, Language = course.Language, NativeLanguage = course.NativeLanguage },
            Unit = new() { Wave = unit.Wave, Number = unit.Number, Title = unit.Title }
        };

        foreach (var files in CourseScanner.Scan(course, unit))
        {
            var config = files.Config;
            log($"{config.Number:00} {config.Title}");
            foreach (var note in files.Notes) log($"   · {note}");
            if (files.Folder is null) throw new ImporterException($"Falta a pasta da aula {config.Number} da unidade {unit.Number}.");

            var lesson = new ManifestLessonDto { Id = $"{prefix}-{config.Number:00}", Type = config.Type, Title = config.Title, Day = config.Day };
            var folder = $"{prefix}/{config.Number:00}";
            await AddAssetsAsync(lesson, folder, files, options, written, ct);
            await AddPhrasesAsync(lesson, folder, files, options, written, zipsDone, report, ct);
            lesson.DurationMs = lesson.Assets.FirstOrDefault(a => a.Kind == nameof(LessonAssetKind.Video))?.DurationMs ?? 0;
            manifest.Lessons.Add(lesson);
        }

        // Sobras de gerações anteriores iriam por FTP sem ninguém as usar
        var used = written.Values.Select(f => f.Path).ToHashSet(StringComparer.OrdinalIgnoreCase);
        var unitFolder = Path.Combine(_courseFolder, prefix);
        if (Directory.Exists(unitFolder))
            foreach (var file in Directory.GetFiles(unitFolder, "*", SearchOption.AllDirectories))
                if (!used.Contains(Path.GetRelativePath(_courseFolder, file).Replace('\\', '/'))) File.Delete(file);

        // A mesma validação que a API faz: melhor saber já do que depois do FTP
        var errors = CourseManifestValidator.Validate(manifest);
        if (errors.Count > 0) throw new ImporterException("O course.json não é válido:\n  " + string.Join("\n  ", errors));

        var phrases = manifest.Lessons.SelectMany(l => l.Phrases).ToList();
        report.Phrases = phrases.Count;
        report.NeedsReview = phrases.Count(p => p.NeedsReview);
        report.WithoutTranslation = phrases.Count(p => string.IsNullOrEmpty(p.Translation));
        report.Bytes = written.Values.Sum(f => f.SizeBytes);
        AtomicFile.Write(ManifestFile(outputDirectory, course.Id, unit.Number), JsonSerializer.Serialize(manifest, CourseConfig.Json));
        return (manifest, report);
    }

    private async Task AddAssetsAsync(ManifestLessonDto lesson, string folder, LessonFiles files, BuildOptions options,
        Dictionary<string, ManifestFileDto> written, CancellationToken ct)
    {
        var counters = new Dictionary<LessonAssetKind, int>();
        foreach (var (kind, source) in files.Assets)
        {
            if (kind == LessonAssetKind.LessonAudio && !options.WithLessonAudio) continue;

            var sha = await media.Sha256Async(source, ct);
            if (written.TryGetValue(sha, out var existing))
            {
                // O mesmo PDF em três aulas ocupa espaço uma vez
                if (lesson.Assets.Any(a => a.Path == existing.Path)) continue;
            }
            else
            {
                var count = counters[kind] = counters.GetValueOrDefault(kind) + 1;
                var name = kind switch
                {
                    LessonAssetKind.Video => "video",
                    LessonAssetKind.LessonAudio => "aula",
                    LessonAssetKind.DialogueOnce => "dialogo-1x",
                    LessonAssetKind.DialogueThreeTimes => "dialogo-3x",
                    LessonAssetKind.WalkAndTalk => "walk-n-talk",
                    _ => "material"
                };
                var path = $"{folder}/{name}{(count > 1 ? $"-{count}" : "")}{Path.GetExtension(source).ToLowerInvariant()}";
                var target = Target(path);
                var targetSha = sha;
                if (kind == LessonAssetKind.Video && MediaTools.NeedsIndex(source)) targetSha = await IndexVideoAsync(source, sha, target, ct);
                else CopyIfChanged(source, target);
                existing = written[sha] = new ManifestFileDto { Path = path, SizeBytes = new FileInfo(target).Length, Sha256 = targetSha };
            }

            lesson.Assets.Add(new ManifestAssetDto
            {
                Kind = kind.ToString(), Path = existing.Path, SizeBytes = existing.SizeBytes, Sha256 = existing.Sha256,
                DurationMs = kind == LessonAssetKind.Pdf ? 0 : await media.DurationMsAsync(source, sha, ct)
            });
        }
    }

    private async Task AddPhrasesAsync(ManifestLessonDto lesson, string folder, LessonFiles files, BuildOptions options,
        Dictionary<string, ManifestFileDto> written, Dictionary<string, int> zipsDone, BuildReport report, CancellationToken ct)
    {
        var audios = await ReadAudiosAsync(files, zipsDone, ct);
        if (audios.Count == 0) return;

        var blocks = files.Assets.Where(a => a.Kind == LessonAssetKind.Pdf).SelectMany(a => PdfTextReader.Read(a.File)).ToList();
        var hasPdf = blocks.Count > 0;
        var matches = hasPdf ? PhraseMatcher.Match([.. audios.Select(a => a.Name)], blocks) : new PhraseMatch?[audios.Count];
        if (hasPdf)
        {
            var matched = matches.Count(m => m is not null);
            report.WithPdf += audios.Count;
            report.Matched += matched;
            log($"   {matched} de {audios.Count} frases encontradas no PDF");
        }

        var ids = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        for (var i = 0; i < audios.Count; i++)
        {
            ct.ThrowIfCancellationRequested();
            var audio = audios[i];
            var id = UniqueId(audio.Name.Id, ids);
            var sha = Convert.ToHexStringLower(SHA256.HashData(audio.Bytes));
            if (!written.TryGetValue(sha, out var file))
            {
                var path = $"{folder}/frases/{id}.mp3";
                WriteIfChanged(audio.Bytes, Target(path));
                file = written[sha] = new ManifestFileDto { Path = path, SizeBytes = audio.Bytes.Length, Sha256 = sha };
            }

            var phrase = new ManifestPhraseDto { Id = id, Audio = file };
            if (corrections.Find(lesson.Id, id) is { } correction)
            {
                phrase.Text = correction.Text;
                phrase.Translation = correction.Translation;
                phrase.Source = (matches[i] is null ? PhraseSource.Transcription : PhraseSource.Pdf).ToString();
            }
            else if (matches[i] is { } match)
            {
                phrase.Text = match.Text;
                phrase.Translation = match.Translation;
                phrase.Source = nameof(PhraseSource.Pdf);
                phrase.NeedsReview = match.Doubtful || match.Translation is null || !await SoundsRightAsync(match.Text, file, sha, ct);
            }
            else
            {
                if (options.Transcribe && whisper is not null && i % 25 == 0) log($"   a transcrever {i + 1}/{audios.Count}…");
                var siblings = audios.Where(a => a != audio && a.Name.Number == audio.Name.Number && a.Folder == audio.Folder).Select(a => a.Name.Text);
                phrase.Text = await TranscribeAsync(TranscriptReconciler.RestoreApostrophes(audio.Name.Text, siblings), file, sha, options, ct);
                phrase.Source = nameof(PhraseSource.Transcription);
                phrase.NeedsReview = true;
                report.Transcribed++;
            }
            lesson.Phrases.Add(phrase);
        }

        if (lesson.Type == nameof(LessonType.Drill)) GroupVariations(lesson, audios);
        if (options.Translate) await TranslateAsync(lesson, report, ct);
    }

    /// <summary>"We're busy" e "We are busy" ficam no mesmo grupo e seguidas.</summary>
    private static void GroupVariations(ManifestLessonDto lesson, List<PhraseAudio> audios)
    {
        var keys = lesson.Phrases.Select((p, i) => (Phrase: p, Key: $"{audios[i].Name.Number}-{TranscriptReconciler.VariationKey(p.Text)}")).ToList();
        foreach (var group in keys.GroupBy(k => k.Key).Where(g => g.Count() > 1))
            foreach (var (phrase, key) in group)
                phrase.Group = key.Length > 100 ? key[..100] : key;

        var first = keys.Select((k, i) => (k.Key, i)).GroupBy(k => k.Key).ToDictionary(g => g.Key, g => g.Min(x => x.i));
        lesson.Phrases = [.. keys.Select((k, i) => (k, i)).OrderBy(x => first[x.k.Key]).ThenBy(x => x.i).Select(x => x.k.Phrase)];
    }

    private async Task TranslateAsync(ManifestLessonDto lesson, BuildReport report, CancellationToken ct)
    {
        // As variações dizem o mesmo: uma tradução por grupo, de preferência a que já foi revista
        var shared = lesson.Phrases.Where(p => p.Group is not null && !string.IsNullOrEmpty(p.Translation))
            .GroupBy(p => p.Group!).ToDictionary(g => g.Key, g => g.First().Translation!);
        foreach (var phrase in lesson.Phrases.Where(p => p.NeedsReview && string.IsNullOrEmpty(p.Translation)))
        {
            if (phrase.Group is not null && shared.TryGetValue(phrase.Group, out var same)) phrase.Translation = same;
            else phrase.Translation = await translator.TranslateAsync(phrase.Text, ct);
            if (phrase.Translation is null) continue;
            report.MachineTranslated++;
            if (phrase.Group is not null) shared.TryAdd(phrase.Group, phrase.Translation);
        }
    }

    private async Task<string> TranscribeAsync(string nameText, ManifestFileDto file, string sha, BuildOptions options, CancellationToken ct)
    {
        if (!transcriptions.TryGet(sha, out var transcript))
        {
            if (!options.Transcribe || whisper is null) return nameText.Length > 0 ? nameText : file.Path;
            var wav = Path.Combine(tempDirectory, $"{sha}.wav");
            Directory.CreateDirectory(tempDirectory);
            try
            {
                await media.ToWavAsync(Target(file.Path), wav, ct);
                transcript = await whisper.TranscribeAsync(wav, course.Language);
            }
            finally
            {
                File.Delete(wav);
            }
            transcriptions.Set(sha, transcript);
        }
        var text = TranscriptReconciler.Reconcile(nameText, transcript).Text;
        return text.Length > 0 ? text : file.Path;
    }

    private async Task<bool> SoundsRightAsync(string text, ManifestFileDto file, string sha, CancellationToken ct)
    {
        var letters = PhraseText.Compact(text).Length;
        if (letters < 12) return true; // muito curta para comparar com a duração
        var seconds = await media.DurationMsAsync(Target(file.Path), sha, ct) / 1000.0;
        return seconds > 0 && letters / seconds is >= SlowestSpeech and <= FastestSpeech;
    }

    private async Task<List<PhraseAudio>> ReadAudiosAsync(LessonFiles files, Dictionary<string, int> zipsDone, CancellationToken ct)
    {
        var audios = new List<PhraseAudio>();
        foreach (var zip in files.PhraseZips)
        {
            var sha = await media.Sha256Async(zip, ct);
            if (zipsDone.TryGetValue(sha, out var lesson))
            {
                log($"   · {Path.GetFileName(zip)} é igual ao da aula {lesson:00}: as frases ficam só lá");
                continue;
            }
            zipsDone[sha] = files.Config.Number;

            using var archive = ZipFile.OpenRead(zip);
            foreach (var entry in archive.Entries)
            {
                var path = entry.FullName.Replace('\\', '/');
                if (!path.EndsWith(".mp3", StringComparison.OrdinalIgnoreCase) || path.Contains("__MACOSX/") || entry.Length == 0) continue;
                await using var stream = entry.Open();
                using var memory = new MemoryStream();
                await stream.CopyToAsync(memory, ct);
                audios.Add(new(zip, Path.GetDirectoryName(path) ?? "", AudioName.Parse(path), memory.ToArray()));
            }
        }
        foreach (var file in files.LooseAudios)
            audios.Add(new("", "", AudioName.Parse(file), await File.ReadAllBytesAsync(file, ct)));

        return [.. audios.OrderBy(a => a.Source, StringComparer.Ordinal).ThenBy(a => a.Folder, StringComparer.Ordinal)
            .ThenBy(a => a.Name.Number).ThenBy(a => a.Name.Sub).ThenBy(a => a.Name.Stem, StringComparer.Ordinal)];
    }

    private static string UniqueId(string id, HashSet<string> ids)
    {
        if (id.Length == 0) id = "frase";
        var unique = id;
        for (var n = 2; !ids.Add(unique); n++) unique = $"{id}-{n}";
        return unique;
    }

    /// <returns>O hash do ficheiro gerado, que já não é o do original.</returns>
    private async Task<string> IndexVideoAsync(string source, string sha, string target, CancellationToken ct)
    {
        if (indexed.TryGet(sha, out var known) && File.Exists(target) && await media.Sha256Async(target, ct) == known) return known;
        log("   a refazer o índice do vídeo (sem recomprimir)…");
        Directory.CreateDirectory(Path.GetDirectoryName(target)!);
        await media.WriteIndexAsync(source, target + ".tmp", ct);
        File.Move(target + ".tmp", target, overwrite: true);
        var result = await media.Sha256Async(target, ct);
        indexed.Set(sha, result);
        return result;
    }

    private string Target(string path) => Path.Combine(_courseFolder, Path.Combine(path.Split('/')));

    private static void CopyIfChanged(string source, string target)
    {
        var from = new FileInfo(source);
        var to = new FileInfo(target);
        if (to.Exists && to.Length == from.Length && to.LastWriteTimeUtc == from.LastWriteTimeUtc) return;
        to.Directory!.Create();
        // Uma cópia interrompida nunca fica com o nome definitivo
        File.Copy(source, target + ".tmp", overwrite: true);
        File.SetAttributes(target + ".tmp", FileAttributes.Normal);
        File.SetLastWriteTimeUtc(target + ".tmp", from.LastWriteTimeUtc);
        File.Move(target + ".tmp", target, overwrite: true);
    }

    private static void WriteIfChanged(byte[] bytes, string target)
    {
        if (File.Exists(target) && new FileInfo(target).Length == bytes.Length && File.ReadAllBytes(target).AsSpan().SequenceEqual(bytes)) return;
        Directory.CreateDirectory(Path.GetDirectoryName(target)!);
        File.WriteAllBytes(target, bytes);
    }
}
