using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using FluentFlow.Core.Interfaces;
using FluentFlow.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Infrastructure.Services.Courses;

public class DrillService(FluentFlowDbContext db, IMediaUrlSigner signer) : IDrillService
{
    public const int RoundSize = 10;
    // Mais do que isto é decorar um texto, não responder depressa
    private const int MaxWords = 12;

    public async Task<Result<DrillRoundDto>> GetRoundAsync(Guid unitId, Guid? lessonId, Guid userId)
    {
        var unit = await db.CourseUnits.AsNoTracking().Include(u => u.Course)
            .FirstOrDefaultAsync(u => u.Id == unitId && u.Course.UserId == userId);
        if (unit is null) return Result<DrillRoundDto>.Failure(LocalizationHelper.Get("Api.UnitNotFound"));

        string? lessonTitle = null;
        if (lessonId is not null)
        {
            lessonTitle = await db.CourseLessons.Where(l => l.Id == lessonId && l.UnitId == unitId).Select(l => l.Title).FirstOrDefaultAsync();
            if (lessonTitle is null) return Result<DrillRoundDto>.Failure(LocalizationHelper.Get("Api.LessonNotFound"));
        }

        var phrases = await db.LessonPhrases.AsNoTracking()
            .Where(p => p.Lesson.UnitId == unitId && (lessonId == null || p.LessonId == lessonId))
            .ToListAsync();
        // A tentativa mais recente a cada frase
        var last = (await db.DrillAttempts.AsNoTracking()
                .Where(a => a.UserId == userId && a.Phrase.Lesson.UnitId == unitId)
                .Select(a => new { a.PhraseId, a.WasOnTime, a.CreatedAt })
                .ToListAsync())
            .GroupBy(a => a.PhraseId)
            .ToDictionary(g => g.Key, g => g.MaxBy(a => a.CreatedAt)!);

        // Das variações da mesma frase ("We're" / "We are") treina-se uma: a que já tem tentativas
        var pool = phrases.Where(p => !p.NeedsReview && p.Translation is not null && AnswerGrader.WordCount(p.Text) is > 0 and <= MaxWords)
            .OrderByDescending(p => last.ContainsKey(p.Id)).ThenBy(p => p.SortOrder)
            .GroupBy(p => p.GroupKey is null ? p.Id.ToString() : $"{p.LessonId}/{p.GroupKey}").Select(g => g.First())
            .DistinctBy(p => AnswerGrader.Normalize(p.Text))
            .ToList();

        var round = pool
            .OrderBy(p => !last.TryGetValue(p.Id, out var a) ? 1 : a.WasOnTime ? 2 : 0) // falhadas, novas, sabidas
            .ThenBy(p => last.TryGetValue(p.Id, out var a) && a.WasOnTime ? a.CreatedAt : DateTime.MinValue) // das sabidas, a mais antiga
            .ThenBy(_ => Random.Shared.Next())
            .Take(RoundSize)
            .ToArray();
        Random.Shared.Shuffle(round);
        var inDeck = await DeckPhrases.LoadAsync(db, unit.Course.DeckId, round);

        return Result<DrillRoundDto>.Success(new(
            unit.Title, lessonTitle, unit.Course.Language, unit.Course.NativeLanguage,
            pool.Count, pool.Count(p => last.TryGetValue(p.Id, out var a) && a.WasOnTime), phrases.Count(p => p.NeedsReview),
            [.. round.Select(p => new DrillPhraseDto(p.Id, p.Text, p.Translation!, p.AudioPath is null ? null : signer.CreateUrl(p.AudioPath), inDeck.Contains(p.Id)))]));
    }

    public async Task<Result> RecordAsync(Guid phraseId, RecordDrillDto dto, Guid userId)
    {
        if (!await db.LessonPhrases.AnyAsync(p => p.Id == phraseId && p.Lesson.Unit.Course.UserId == userId))
            return Result.Failure(LocalizationHelper.Get("Api.PhraseNotFound"));

        db.DrillAttempts.Add(new DrillAttempt { UserId = userId, PhraseId = phraseId, WasOnTime = dto.WasOnTime });
        await db.SaveChangesAsync();
        return Result.Success();
    }
}
