using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using FluentFlow.Core.Interfaces;
using FluentFlow.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace FluentFlow.Infrastructure.Services.Courses;

/// <summary>
/// Cursos por utilizador (como os Podcasts). Todas as consultas filtram pelo dono do curso;
/// os links de mídia só são gerados depois disso.
/// </summary>
public class CourseService(
    FluentFlowDbContext db, IMediaUrlSigner signer, IMediaFileResolver files, IPhoneticService phonetic, ILogger<CourseService> logger) : ICourseService
{
    private const int MaxNotes = 4000;
    private const int MaxText = 1000;

    // ── Leitura ─────────────────────────────────────────────────────────────────

    public async Task<IReadOnlyList<CourseListItemDto>> GetCoursesAsync(Guid userId) =>
        await db.Courses.AsNoTracking()
            .Where(c => c.UserId == userId)
            .OrderBy(c => c.Title)
            .Select(c => new CourseListItemDto(
                c.Id, c.Title, c.Language, c.NativeLanguage,
                c.Units.Count,
                c.Units.SelectMany(u => u.Lessons).Count(),
                c.Units.SelectMany(u => u.Lessons).Count(l => l.Progress.Any(p => p.UserId == userId && p.IsCompleted))))
            .ToListAsync();

    public async Task<Result<CourseMapDto>> GetMapAsync(Guid courseId, Guid userId)
    {
        var course = await db.Courses.AsNoTracking()
            .FirstOrDefaultAsync(c => c.Id == courseId && c.UserId == userId);
        if (course is null)
            return Result<CourseMapDto>.Failure(LocalizationHelper.Get("Api.CourseNotFound"));

        var deckId = await db.Decks.Where(d => d.Id == course.DeckId && d.IsActive).Select(d => (Guid?)d.Id).FirstOrDefaultAsync();

        var units = await db.CourseUnits.AsNoTracking()
            .Where(u => u.CourseId == courseId)
            .OrderBy(u => u.Number)
            .Select(u => new
            {
                u.Id, u.Wave, u.Number, u.Title,
                BestQuiz = u.QuizAttempts.Where(a => a.UserId == userId && a.CompletedAt != null).Max(a => (int?)a.Score)
            })
            .ToListAsync();

        var lessons = await db.CourseLessons.AsNoTracking()
            .Where(l => l.Unit.CourseId == courseId)
            .OrderBy(l => l.Unit.Number).ThenBy(l => l.SortOrder)
            .Select(l => new
            {
                l.Id, l.UnitId, l.Type, l.Title, l.Day, l.DurationMs,
                Phrases = l.Phrases.Count,
                ToReview = l.Phrases.Count(p => p.NeedsReview),
                Progress = l.Progress.Where(p => p.UserId == userId)
                    .Select(p => new { p.PositionMs, p.IsCompleted, p.LastAccessedAt })
                    .FirstOrDefault()
            })
            .ToListAsync();

        var pending = lessons.Where(l => l.Progress?.IsCompleted != true).ToList();
        var next = pending.Where(l => l.Progress is not null).MaxBy(l => l.Progress!.LastAccessedAt) ?? pending.FirstOrDefault();

        var byUnit = lessons.ToLookup(
            l => l.UnitId,
            l => new LessonSummaryDto(
                l.Id, l.Type.ToString(), l.Title, l.Day, l.DurationMs, l.Phrases, l.ToReview,
                l.Progress?.PositionMs ?? 0, l.Progress?.IsCompleted == true));

        return Result<CourseMapDto>.Success(new CourseMapDto(
            course.Id, course.Title, course.Language, course.NativeLanguage,
            lessons.Count, lessons.Count - pending.Count, next?.Id, deckId,
            units.Select(u =>
            {
                var items = byUnit[u.Id].ToList();
                return new CourseUnitDto(u.Id, u.Wave, u.Number, u.Title, items.Count, items.Count(l => l.IsCompleted), u.BestQuiz, items);
            }).ToList()));
    }

    public async Task<Result<LessonDetailDto>> GetLessonAsync(Guid lessonId, Guid userId)
    {
        var lesson = await db.CourseLessons.AsNoTracking()
            .Include(l => l.Unit).ThenInclude(u => u.Course)
            .Include(l => l.Assets)
            .Include(l => l.Phrases)
            .AsSplitQuery()
            .FirstOrDefaultAsync(l => l.Id == lessonId && l.Unit.Course.UserId == userId);
        if (lesson is null)
            return Result<LessonDetailDto>.Failure(LocalizationHelper.Get("Api.LessonNotFound"));

        var progress = await db.LessonProgress.AsNoTracking()
            .FirstOrDefaultAsync(p => p.LessonId == lessonId && p.UserId == userId);

        // Anterior e seguinte em todo o curso, para passar de uma unidade à outra
        var order = await db.CourseLessons.AsNoTracking()
            .Where(l => l.Unit.CourseId == lesson.Unit.CourseId)
            .OrderBy(l => l.Unit.Number).ThenBy(l => l.SortOrder)
            .Select(l => new { l.Id, l.Title })
            .ToListAsync();
        var index = order.FindIndex(l => l.Id == lessonId);
        var previous = index > 0 ? order[index - 1] : null;
        var next = index < order.Count - 1 ? order[index + 1] : null;

        var inDeck = await DeckPhrases.LoadAsync(db, lesson.Unit.Course.DeckId, lesson.Phrases);

        return Result<LessonDetailDto>.Success(new LessonDetailDto(
            lesson.Id, lesson.Unit.CourseId, lesson.Unit.Course.Title, lesson.Unit.Number, lesson.Unit.Title,
            lesson.Type.ToString(), lesson.Title, lesson.Day, lesson.DurationMs,
            lesson.Assets.OrderBy(a => a.SortOrder)
                .Select(a => new LessonAssetDto(a.Kind.ToString(), signer.CreateUrl(a.StoragePath), a.SizeBytes, a.DurationMs))
                .ToList(),
            lesson.Phrases.OrderBy(p => p.SortOrder).Select(p => ToDto(p, inDeck.Contains(p.Id))).ToList(),
            ToDto(progress),
            previous?.Id, next?.Id, next?.Title));
    }

    // ── Escrita ─────────────────────────────────────────────────────────────────

    public async Task<Result<LessonProgressDto>> UpdateProgressAsync(Guid lessonId, UpdateLessonProgressDto dto, Guid userId)
    {
        var lesson = await db.CourseLessons.AsNoTracking()
            .Where(l => l.Id == lessonId && l.Unit.Course.UserId == userId)
            .Select(l => new { l.DurationMs })
            .FirstOrDefaultAsync();
        if (lesson is null)
            return Result<LessonProgressDto>.Failure(LocalizationHelper.Get("Api.LessonNotFound"));

        if (dto.Notes?.Length > MaxNotes)
            return Result<LessonProgressDto>.Failure(LocalizationHelper.Get("Api.LessonNotesTooLong", MaxNotes));

        var progress = await db.LessonProgress.FirstOrDefaultAsync(p => p.LessonId == lessonId && p.UserId == userId);
        if (progress is null)
        {
            progress = new LessonProgress { LessonId = lessonId, UserId = userId };
            db.LessonProgress.Add(progress);
        }

        if (dto.PositionMs is { } position)
            progress.PositionMs = Math.Clamp(position, 0, lesson.DurationMs > 0 ? lesson.DurationMs : int.MaxValue);

        // Marcar de novo uma aula já concluída não muda a data
        if (dto.IsCompleted is { } completed && completed != progress.IsCompleted)
        {
            progress.IsCompleted = completed;
            progress.CompletedAt = completed ? DateTime.UtcNow : null;
        }

        if (dto.Notes is not null)
            progress.Notes = string.IsNullOrWhiteSpace(dto.Notes) ? null : dto.Notes;

        progress.LastAccessedAt = DateTime.UtcNow;
        await db.SaveChangesAsync();
        return Result<LessonProgressDto>.Success(ToDto(progress));
    }

    public async Task<Result<LessonPhraseDto>> UpdatePhraseAsync(Guid phraseId, UpdateLessonPhraseDto dto, Guid userId)
    {
        var phrase = await db.LessonPhrases
            .Include(p => p.Lesson).ThenInclude(l => l.Unit).ThenInclude(u => u.Course)
            .FirstOrDefaultAsync(p => p.Id == phraseId && p.Lesson.Unit.Course.UserId == userId);
        if (phrase is null)
            return Result<LessonPhraseDto>.Failure(LocalizationHelper.Get("Api.PhraseNotFound"));

        var text = dto.Text?.Trim();
        var translation = dto.Translation?.Trim();
        if (string.IsNullOrEmpty(text) || text.Length > MaxText || translation?.Length > MaxText)
            return Result<LessonPhraseDto>.Failure(LocalizationHelper.Get("Api.PhraseInvalid", MaxText));

        phrase.Text = text;
        phrase.Translation = string.IsNullOrEmpty(translation) ? null : translation;
        phrase.NeedsReview = phrase.Translation is null;
        phrase.IsEdited = true;

        var course = phrase.Lesson.Unit.Course;
        await CourseCardService.FollowPhrasesAsync(db, phonetic, course.Language);
        await db.SaveChangesAsync();
        var inDeck = await DeckPhrases.LoadAsync(db, course.DeckId, [phrase]);
        return Result<LessonPhraseDto>.Success(ToDto(phrase, inDeck.Contains(phrase.Id)));
    }

    public async Task<Result> DeleteAsync(Guid courseId, bool deleteFiles, Guid userId)
    {
        var course = await db.Courses.FirstOrDefaultAsync(c => c.Id == courseId && c.UserId == userId);
        if (course is null)
            return Result.Failure(LocalizationHelper.Get("Api.CourseNotFound"));

        if (deleteFiles)
        {
            // Os cards ficam no deck, mas sem um áudio que vai deixar de existir
            var audio = CourseCardAudio.FromPhrase($"{userId}/{course.ExternalId}/")!;
            foreach (var card in await db.Cards.Where(c => c.Deck.UserId == userId && c.AudioPath!.StartsWith(audio)).ToListAsync())
                card.AudioPath = null;
        }

        db.Courses.Remove(course); // unidades, aulas, frases e progresso vão em cascade
        await db.SaveChangesAsync();

        if (deleteFiles)
        {
            var folder = $"{userId}/{course.ExternalId}";
            try { files.DeleteFolder(folder); }
            catch (Exception ex) { logger.LogWarning(ex, "Não foi possível apagar a pasta {Folder}", folder); }
        }

        return Result.Success();
    }

    // ── Helpers ─────────────────────────────────────────────────────────────────

    private LessonPhraseDto ToDto(LessonPhrase p, bool inDeck) => new(
        p.Id, p.Text, p.Translation, p.AudioPath is null ? null : signer.CreateUrl(p.AudioPath),
        p.GroupKey, p.Source.ToString(), p.NeedsReview, inDeck);

    private static LessonProgressDto ToDto(LessonProgress? p) =>
        p is null ? new(0, false, null, null) : new(p.PositionMs, p.IsCompleted, p.CompletedAt, p.Notes);
}
