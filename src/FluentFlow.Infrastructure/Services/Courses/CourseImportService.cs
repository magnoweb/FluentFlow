using System.Security.Cryptography;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using FluentFlow.Core.Enums;
using FluentFlow.Core.Interfaces;
using FluentFlow.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace FluentFlow.Infrastructure.Services.Courses;

/// <summary>
/// Importa uma unidade de curso. Os ficheiros chegam antes, por FTP, a App_Data/Courses/{userId}/{curso}/…;
/// aqui confirma-se que estão completos e grava-se a estrutura.
/// Reimportar actualiza pelo ExternalId, por isso o progresso, as correcções e os cards mantêm-se.
/// </summary>
public class CourseImportService(
    FluentFlowDbContext db, IMediaFileResolver files, IPhoneticService phonetic, ILogger<CourseImportService> logger) : ICourseImportService
{
    public string GetUploadFolder(Guid userId) => userId.ToString();

    public async Task<CourseImportResultDto> ImportUnitAsync(CourseManifestDto manifest, Guid userId, CancellationToken ct = default)
    {
        var errors = CourseManifestValidator.Validate(manifest);
        if (errors.Count > 0)
            return Failed(errors, []);

        var source = manifest.Course!;
        var folder = $"{GetUploadFolder(userId)}/{source.Id}";

        var course = await db.Courses.FirstOrDefaultAsync(c => c.UserId == userId && c.ExternalId == source.Id, ct);
        var unit = course is null ? null : await LoadUnitAsync(course.Id, manifest.Unit!.Number, ct);

        var problems = await CheckFilesAsync(manifest, folder, unit, ct);
        if (problems.Count > 0)
            return Failed([], problems);

        if (course is null)
        {
            course = new Course { UserId = userId, ExternalId = source.Id };
            db.Courses.Add(course);
        }
        course.Title = source.Title;
        course.Language = source.Language;
        course.NativeLanguage = source.NativeLanguage;

        if (unit is null)
        {
            unit = new CourseUnit { CourseId = course.Id, Number = manifest.Unit!.Number };
            db.CourseUnits.Add(unit);
        }
        unit.Wave = manifest.Unit!.Wave;
        unit.Title = manifest.Unit.Title;

        MergeLessons(unit, manifest.Lessons, folder);

        await CourseCardService.FollowPhrasesAsync(db, phonetic, course.Language, ct);
        await db.SaveChangesAsync(ct); // uma só transacção

        var phrases = unit.Lessons.SelectMany(l => l.Phrases).ToList();
        logger.LogInformation("Curso {Course}: unidade {Unit} importada ({Lessons} aulas, {Phrases} frases)",
            course.ExternalId, unit.Number, unit.Lessons.Count, phrases.Count);

        return new CourseImportResultDto(
            course.Id, unit.Id, unit.Lessons.Count, phrases.Count, phrases.Count(p => p.NeedsReview), [], []);
    }

    private Task<CourseUnit?> LoadUnitAsync(Guid courseId, int number, CancellationToken ct) =>
        db.CourseUnits
            .Include(u => u.Lessons).ThenInclude(l => l.Assets)
            .Include(u => u.Lessons).ThenInclude(l => l.Phrases)
            .AsSplitQuery()
            .FirstOrDefaultAsync(u => u.CourseId == courseId && u.Number == number, ct);

    // ── Estrutura ───────────────────────────────────────────────────────────────

    private void MergeLessons(CourseUnit unit, List<ManifestLessonDto> source, string folder)
    {
        var existing = unit.Lessons.ToDictionary(l => l.ExternalId, StringComparer.OrdinalIgnoreCase);

        for (var i = 0; i < source.Count; i++)
        {
            var item = source[i];
            if (!existing.Remove(item.Id, out var lesson))
            {
                lesson = new CourseLesson { UnitId = unit.Id, ExternalId = item.Id };
                db.CourseLessons.Add(lesson); // o EF liga-a a unit.Lessons
            }

            lesson.Type = Enum.Parse<LessonType>(item.Type);
            lesson.Title = item.Title;
            lesson.Day = item.Day;
            lesson.DurationMs = item.DurationMs;
            lesson.SortOrder = i;

            MergeAssets(lesson, item.Assets ?? [], folder);
            MergePhrases(lesson, item.Phrases ?? [], folder);
        }

        // Aulas que saíram do course.json
        foreach (var removed in existing.Values)
        {
            unit.Lessons.Remove(removed);
            db.CourseLessons.Remove(removed);
        }
    }

    private void MergeAssets(CourseLesson lesson, List<ManifestAssetDto> source, string folder)
    {
        var existing = lesson.Assets.ToDictionary(a => a.StoragePath, StringComparer.OrdinalIgnoreCase);

        for (var i = 0; i < source.Count; i++)
        {
            var item = source[i];
            var path = $"{folder}/{item.Path}";
            if (!existing.Remove(path, out var asset))
            {
                asset = new LessonAsset { LessonId = lesson.Id };
                db.LessonAssets.Add(asset);
            }

            asset.StoragePath = path;
            asset.Kind = Enum.Parse<LessonAssetKind>(item.Kind);
            asset.Sha256 = item.Sha256.ToLowerInvariant();
            asset.SizeBytes = item.SizeBytes;
            asset.DurationMs = item.DurationMs;
            asset.SortOrder = i;
        }

        foreach (var removed in existing.Values)
        {
            lesson.Assets.Remove(removed);
            db.LessonAssets.Remove(removed);
        }
    }

    private void MergePhrases(CourseLesson lesson, List<ManifestPhraseDto> source, string folder)
    {
        var existing = lesson.Phrases.ToDictionary(p => p.ExternalId, StringComparer.OrdinalIgnoreCase);

        for (var i = 0; i < source.Count; i++)
        {
            var item = source[i];
            if (!existing.Remove(item.Id, out var phrase))
            {
                phrase = new LessonPhrase { LessonId = lesson.Id, ExternalId = item.Id };
                db.LessonPhrases.Add(phrase);
            }

            // As correcções feitas à mão ganham ao importador
            if (!phrase.IsEdited)
            {
                phrase.Text = item.Text.Trim();
                phrase.Translation = string.IsNullOrWhiteSpace(item.Translation) ? null : item.Translation.Trim();
                phrase.NeedsReview = item.NeedsReview || phrase.Translation is null;
            }

            phrase.Source = Enum.Parse<PhraseSource>(item.Source);
            phrase.GroupKey = string.IsNullOrWhiteSpace(item.Group) ? null : item.Group.Trim();
            phrase.AudioPath = item.Audio is null ? null : $"{folder}/{item.Audio.Path}";
            phrase.SortOrder = i;
        }

        foreach (var removed in existing.Values)
        {
            lesson.Phrases.Remove(removed);
            db.LessonPhrases.Remove(removed);
        }
    }

    // ── Ficheiros ───────────────────────────────────────────────────────────────

    private async Task<List<CourseFileProblemDto>> CheckFilesAsync(
        CourseManifestDto manifest, string folder, CourseUnit? unit, CancellationToken ct)
    {
        // Hashes já confirmados numa importação anterior: não se relê um vídeo que não mudou
        var verified = (unit?.Lessons.SelectMany(l => l.Assets) ?? [])
            .Select(a => (a.StoragePath, a.SizeBytes, a.Sha256))
            .ToHashSet();

        var expected = manifest.Lessons
            .SelectMany(l => (l.Assets ?? []).Cast<ManifestFileDto>()
                .Concat((l.Phrases ?? []).Select(p => p.Audio).OfType<ManifestFileDto>()))
            .DistinctBy(f => (f.Path, f.SizeBytes, f.Sha256.ToLowerInvariant())); // a mesma cópia pode servir várias aulas

        var problems = new List<CourseFileProblemDto>();
        foreach (var file in expected)
        {
            var path = $"{folder}/{file.Path}";
            if (files.Resolve(path) is not { } found)
            {
                problems.Add(new CourseFileProblemDto(path, "Missing"));
                continue;
            }

            if (new FileInfo(found.FullPath).Length != file.SizeBytes)
            {
                problems.Add(new CourseFileProblemDto(path, "SizeMismatch"));
                continue;
            }

            var sha256 = file.Sha256.ToLowerInvariant();
            if (!verified.Contains((path, file.SizeBytes, sha256)) && await HashAsync(found.FullPath, ct) != sha256)
                problems.Add(new CourseFileProblemDto(path, "HashMismatch"));
        }

        return problems;
    }

    private static async Task<string> HashAsync(string fullPath, CancellationToken ct)
    {
        await using var stream = new FileStream(
            fullPath, FileMode.Open, FileAccess.Read, FileShare.Read, bufferSize: 1 << 20, useAsync: true);
        return Convert.ToHexStringLower(await SHA256.HashDataAsync(stream, ct));
    }

    private static CourseImportResultDto Failed(IReadOnlyList<string> errors, IReadOnlyList<CourseFileProblemDto> problems) =>
        new(null, null, 0, 0, 0, errors, problems);
}
