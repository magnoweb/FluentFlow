using System.Text.Json;
using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using FluentFlow.Core.Enums;
using FluentFlow.Core.Interfaces;
using FluentFlow.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace FluentFlow.Infrastructure.Services.Courses;

public class QuizService(
    FluentFlowDbContext db, IMediaUrlSigner signer, ISpeechToTextService whisper, IAudioConverterService converter, ILogger<QuizService> logger) : IQuizService
{
    private const int HistorySize = 10;
    private const int MaxAnswer = 1000;
    private const int MaxAudioBase64 = 14_000_000; // ~10 MB
    private static readonly TimeSpan ResumeFor = TimeSpan.FromHours(24);
    private static readonly string[] AudioExtensions = [".webm", ".ogg", ".wav", ".mp3", ".mp4", ".m4a"];

    // ── Leitura ─────────────────────────────────────────────────────────────────

    public async Task<Result<QuizOverviewDto>> GetOverviewAsync(Guid unitId, Guid userId)
    {
        var unit = await db.CourseUnits.AsNoTracking()
            .FirstOrDefaultAsync(u => u.Id == unitId && u.Course.UserId == userId);
        if (unit is null) return Result<QuizOverviewDto>.Failure(LocalizationHelper.Get("Api.UnitNotFound"));

        var phrases = await LoadPhrasesAsync(unitId);
        var toReview = await db.LessonPhrases.CountAsync(p => p.Lesson.UnitId == unitId && p.NeedsReview);
        var open = await FindOpen(unitId, userId).AsNoTracking()
            .Select(a => new { Answered = a.Questions.Count(q => q.Answer != null), Total = a.Questions.Count })
            .FirstOrDefaultAsync();

        var completed = db.QuizAttempts.AsNoTracking().Where(a => a.UnitId == unitId && a.UserId == userId && a.CompletedAt != null);
        var best = await completed.MaxAsync(a => (int?)a.Score);
        var history = await completed.Include(a => a.Questions).OrderByDescending(a => a.CompletedAt).Take(HistorySize).ToListAsync();

        return Result<QuizOverviewDto>.Success(new(
            unit.Id, unit.Number, unit.Title, QuizBuilder.CountQuestions(phrases), toReview,
            open?.Answered, open?.Total, best,
            [.. history.Select(a => new QuizHistoryDto(a.Id, a.CompletedAt!.Value, a.Score, Skills(a)))]));
    }

    public async Task<Result<QuizAttemptDto>> GetAttemptAsync(Guid attemptId, Guid userId)
    {
        var attempt = await LoadAttemptAsync(attemptId, userId);
        return attempt is null
            ? Result<QuizAttemptDto>.Failure(LocalizationHelper.Get("Api.QuizNotFound"))
            : Result<QuizAttemptDto>.Success(await ToDtoAsync(attempt));
    }

    // ── Começar e acabar ────────────────────────────────────────────────────────

    public async Task<Result<QuizAttemptDto>> StartAsync(Guid unitId, StartQuizDto dto, Guid userId)
    {
        if (!await db.CourseUnits.AnyAsync(u => u.Id == unitId && u.Course.UserId == userId))
            return Result<QuizAttemptDto>.Failure(LocalizationHelper.Get("Api.UnitNotFound"));

        if (await FindOpen(unitId, userId).Select(a => (Guid?)a.Id).FirstOrDefaultAsync() is { } openId)
            return Result<QuizAttemptDto>.Success(await ToDtoAsync((await LoadAttemptAsync(openId, userId))!));

        var phrases = await LoadPhrasesAsync(unitId);
        var (missed, seen) = await LoadPastAsync(unitId, userId);
        var drafts = QuizBuilder.Build(phrases, missed, seen, dto.IncludeSpeaking, Random.Shared);
        if (drafts.Count == 0)
            return Result<QuizAttemptDto>.Failure(LocalizationHelper.Get("Api.QuizNotEnoughPhrases", QuizBuilder.MinPhrases));

        // Os que ficaram a meio há mais de um dia não servem para nada
        var abandoned = await db.QuizAttempts.Include(a => a.Questions)
            .Where(a => a.UnitId == unitId && a.UserId == userId && a.CompletedAt == null).ToListAsync();
        db.QuizAttempts.RemoveRange(abandoned);

        var attempt = new QuizAttempt { UserId = userId, UnitId = unitId };
        for (var i = 0; i < drafts.Count; i++)
        {
            var draft = drafts[i];
            attempt.Questions.Add(new QuizQuestion
            {
                AttemptId = attempt.Id, SortOrder = i, Kind = draft.Kind, PhraseId = draft.Phrase.Id,
                Text = draft.Phrase.Text, Translation = draft.Phrase.Translation,
                Options = draft.Options is null ? null : JsonSerializer.Serialize(draft.Options)
            });
        }
        db.QuizAttempts.Add(attempt);
        await db.SaveChangesAsync();
        return Result<QuizAttemptDto>.Success(await ToDtoAsync((await LoadAttemptAsync(attempt.Id, userId))!));
    }

    public async Task<Result<QuizAttemptDto>> FinishAsync(Guid attemptId, Guid userId)
    {
        var attempt = await LoadAttemptAsync(attemptId, userId);
        if (attempt is null) return Result<QuizAttemptDto>.Failure(LocalizationHelper.Get("Api.QuizNotFound"));
        if (attempt.Questions.Any(q => q.Answer is null)) return Result<QuizAttemptDto>.Failure(LocalizationHelper.Get("Api.QuizUnfinished"));

        if (attempt.CompletedAt is null)
        {
            attempt.CompletedAt = DateTime.UtcNow;
            UpdateScore(attempt);
            await db.SaveChangesAsync();
        }
        return Result<QuizAttemptDto>.Success(await ToDtoAsync(attempt));
    }

    // ── Responder ───────────────────────────────────────────────────────────────

    public async Task<Result<QuizResultDto>> AnswerAsync(Guid questionId, string? answer, Guid userId)
    {
        var question = await LoadQuestionAsync(questionId, userId);
        if (question is null) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.QuizNotFound"));

        answer = answer?.Trim() ?? "";
        if (answer.Length > MaxAnswer) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.QuizAnswerTooLong", MaxAnswer));
        // Uma resposta com texto a uma pergunta de fala não prova nada; saltar é permitido
        if (question.Kind == QuizQuestionKind.Speak && answer.Length > 0) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.AudioNotProvided"));

        // Já respondida (duplo clique, ou outro separador): vale a primeira
        if (question.Answer is null)
        {
            question.Answer = answer;
            if (question.Kind == QuizQuestionKind.Listen)
            {
                question.IsCorrect = QuizBuilder.Key(answer) == QuizBuilder.Key(question.Translation);
                question.Accuracy = question.IsCorrect ? 100 : 0;
            }
            else if (question.Kind == QuizQuestionKind.Write) await GradeWritingAsync(question);
            else Apply(question, AnswerGrader.GradeText(question.Text, answer));
            await db.SaveChangesAsync();
        }
        return Result<QuizResultDto>.Success(await ToResultAsync(question));
    }

    public async Task<Result<QuizResultDto>> AnswerSpeechAsync(Guid questionId, AnswerQuizSpeechDto dto, Guid userId)
    {
        var question = await LoadQuestionAsync(questionId, userId);
        if (question is null || question.Kind != QuizQuestionKind.Speak) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.QuizNotFound"));
        if (question.Attempt.CompletedAt is not null) return Result<QuizResultDto>.Success(await ToResultAsync(question));
        if (string.IsNullOrEmpty(dto.AudioBase64) || dto.AudioBase64.Length > MaxAudioBase64) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.AudioNotProvided"));

        var language = await db.CourseUnits.Where(u => u.Id == question.Attempt.UnitId).Select(u => u.Course.Language).FirstAsync();
        if (await TranscribeAsync(dto, language, userId) is not { } transcript) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.TranscriptionError"));

        // Silêncio: o Whisper devolve "[BLANK_AUDIO]" ou nada. Não gasta a pergunta.
        if (AnswerGrader.WordCount(transcript) == 0) return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.QuizNothingHeard"));
        if (transcript.Length > MaxAnswer) transcript = transcript[..MaxAnswer];

        var grade = AnswerGrader.GradeSpeech(question.Text, transcript);
        if (string.IsNullOrEmpty(question.Answer) || (!question.IsCorrect && grade.Accuracy >= question.Accuracy))
        {
            question.Answer = transcript;
            Apply(question, grade);
            await db.SaveChangesAsync();
        }
        return Result<QuizResultDto>.Success(await ToResultAsync(question));
    }

    public async Task<Result<QuizResultDto>> AcceptAsync(Guid questionId, Guid userId)
    {
        var question = await LoadQuestionAsync(questionId, userId);
        // Uma pergunta saltada ou de escolha não tem resposta a defender
        if (question is null || string.IsNullOrEmpty(question.Answer) || question.Kind == QuizQuestionKind.Listen)
            return Result<QuizResultDto>.Failure(LocalizationHelper.Get("Api.QuizNotFound"));

        if (!question.IsCorrect)
        {
            question.IsCorrect = question.IsAccepted = true;
            if (question.Attempt.CompletedAt is not null)
            {
                await db.Entry(question.Attempt).Collection(a => a.Questions).LoadAsync();
                UpdateScore(question.Attempt);
            }
            await db.SaveChangesAsync();
        }
        return Result<QuizResultDto>.Success(await ToResultAsync(question));
    }

    /// <summary>Outras frases da unidade com a mesma tradução também são respostas certas.</summary>
    private async Task GradeWritingAsync(QuizQuestion question)
    {
        var grade = AnswerGrader.GradeText(question.Text, question.Answer!);
        if (!grade.IsCorrect && question.Answer!.Length > 0)
        {
            var key = QuizBuilder.Key(question.Translation);
            var same = (await LoadPhrasesAsync(question.Attempt.UnitId)).Where(p => QuizBuilder.Key(p.Translation) == key);
            grade = same.Select(p => AnswerGrader.GradeText(p.Text, question.Answer)).FirstOrDefault(g => g.IsCorrect) ?? grade;
        }
        Apply(question, grade);
    }

    private static void Apply(QuizQuestion question, Grade grade)
    {
        question.IsCorrect = grade.IsCorrect;
        question.Accuracy = grade.Accuracy;
    }

    private async Task<string?> TranscribeAsync(AnswerQuizSpeechDto dto, string language, Guid userId)
    {
        // A extensão vem do cliente e entra no nome do ficheiro
        var extension = AudioExtensions.Contains(dto.Extension) ? dto.Extension : ".webm";
        var source = Path.Combine(Path.GetTempPath(), $"quiz_{Guid.NewGuid():N}{extension}");
        var wav = "";
        try
        {
            await File.WriteAllBytesAsync(source, Convert.FromBase64String(dto.AudioBase64));
            wav = await converter.ConvertToWavAsync(source);
            return await whisper.TranscribeAsync(wav, language);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Falha ao transcrever a resposta do utilizador {UserId}", userId);
            return null;
        }
        finally
        {
            File.Delete(source);
            if (wav.Length > 0 && wav != source) File.Delete(wav);
        }
    }

    // ── Consultas ───────────────────────────────────────────────────────────────

    private async Task<List<QuizPhrase>> LoadPhrasesAsync(Guid unitId) =>
        await db.LessonPhrases.AsNoTracking()
            .Where(p => p.Lesson.UnitId == unitId && !p.NeedsReview && p.Translation != null)
            .OrderBy(p => p.Lesson.SortOrder).ThenBy(p => p.SortOrder)
            .Select(p => new QuizPhrase(p.Id, p.LessonId, p.Text, p.Translation!, p.AudioPath != null, p.GroupKey))
            .ToListAsync();

    private IQueryable<QuizAttempt> FindOpen(Guid unitId, Guid userId)
    {
        var since = DateTime.UtcNow - ResumeFor;
        return db.QuizAttempts.Where(a => a.UnitId == unitId && a.UserId == userId && a.CompletedAt == null && a.CreatedAt > since)
            .OrderByDescending(a => a.CreatedAt);
    }

    private async Task<(HashSet<Guid> Missed, HashSet<Guid> Seen)> LoadPastAsync(Guid unitId, Guid userId)
    {
        var past = await db.QuizQuestions.AsNoTracking()
            .Where(q => q.Attempt.UnitId == unitId && q.Attempt.UserId == userId && q.Attempt.CompletedAt != null)
            .OrderByDescending(q => q.Attempt.CompletedAt)
            .Select(q => new { q.PhraseId, q.IsCorrect })
            .ToListAsync();
        // Conta a resposta mais recente a cada frase
        var latest = past.DistinctBy(q => q.PhraseId).ToList();
        return ([.. latest.Where(q => !q.IsCorrect).Select(q => q.PhraseId)], [.. latest.Select(q => q.PhraseId)]);
    }

    private Task<QuizAttempt?> LoadAttemptAsync(Guid attemptId, Guid userId) =>
        db.QuizAttempts.Include(a => a.Questions).Include(a => a.Unit).ThenInclude(u => u.Course)
            .FirstOrDefaultAsync(a => a.Id == attemptId && a.UserId == userId);

    private Task<QuizQuestion?> LoadQuestionAsync(Guid questionId, Guid userId) =>
        db.QuizQuestions.Include(q => q.Attempt).FirstOrDefaultAsync(q => q.Id == questionId && q.Attempt.UserId == userId);

    // ── DTOs ────────────────────────────────────────────────────────────────────

    private static void UpdateScore(QuizAttempt attempt) =>
        attempt.Score = (int)Math.Round(100.0 * attempt.Questions.Count(q => q.IsCorrect) / attempt.Questions.Count);

    private static List<QuizSkillDto> Skills(QuizAttempt attempt) =>
        [.. attempt.Questions.GroupBy(q => q.Kind).OrderBy(g => g.Key).Select(g => new QuizSkillDto(g.Key.ToString(), g.Count(q => q.IsCorrect), g.Count()))];

    private async Task<QuizAttemptDto> ToDtoAsync(QuizAttempt attempt)
    {
        var questions = attempt.Questions.OrderBy(q => q.SortOrder).ToList();
        var ids = questions.Select(q => q.PhraseId).ToList();
        var phrases = await db.LessonPhrases.AsNoTracking().Where(p => ids.Contains(p.Id)).ToDictionaryAsync(p => p.Id);
        var inDeck = await DeckPhrases.LoadAsync(db, attempt.Unit.Course.DeckId, phrases.Values);
        return new(
            attempt.Id, attempt.Unit.Number, attempt.Unit.Title, attempt.Unit.Course.Language, attempt.CompletedAt is not null, attempt.Score, Skills(attempt),
            [.. questions.Select(q =>
            {
                var url = phrases.GetValueOrDefault(q.PhraseId)?.AudioPath is { } path ? signer.CreateUrl(path) : null;
                var listens = q.Kind is QuizQuestionKind.Listen or QuizQuestionKind.Dictation;
                return new QuizQuestionDto(
                    q.Id, q.PhraseId, q.Kind.ToString(), listens ? null : q.Translation, listens ? url : null,
                    q.Options is null ? null : JsonSerializer.Deserialize<List<string>>(q.Options),
                    q.Answer is null ? null : ToResult(q, url), inDeck.Contains(q.PhraseId));
            })]);
    }

    private async Task<QuizResultDto> ToResultAsync(QuizQuestion question)
    {
        var path = await db.LessonPhrases.Where(p => p.Id == question.PhraseId).Select(p => p.AudioPath).FirstOrDefaultAsync();
        return ToResult(question, path is null ? null : signer.CreateUrl(path));
    }

    private static QuizResultDto ToResult(QuizQuestion q, string? audioUrl)
    {
        var grade = q.Kind == QuizQuestionKind.Listen ? null : AnswerGrader.GradeText(q.Text, q.Answer!);
        return new(q.IsCorrect, q.IsAccepted, q.Accuracy, q.Answer!, q.Text, q.Translation, audioUrl, Words(grade?.Answer), Words(grade?.Expected));

        static List<GradedWordDto> Words(IReadOnlyList<GradedWord>? words) => [.. (words ?? []).Select(w => new GradedWordDto(w.Text, w.Status.ToString()))];
    }
}
