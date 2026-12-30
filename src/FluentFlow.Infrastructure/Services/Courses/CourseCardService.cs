using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using FluentFlow.Core.Interfaces;
using FluentFlow.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Infrastructure.Services.Courses;

public class CourseCardService(FluentFlowDbContext db, IPhoneticService phonetic) : ICourseCardService
{
    private const int MaxPhrases = 500;
    private const int MaxPronunciation = 500; // tamanho da coluna

    public async Task<Result<AddPhrasesResultDto>> AddAsync(Guid courseId, AddPhrasesDto dto, Guid userId)
    {
        var course = await db.Courses.Include(c => c.Deck).FirstOrDefaultAsync(c => c.Id == courseId && c.UserId == userId);
        if (course is null) return Result<AddPhrasesResultDto>.Failure(LocalizationHelper.Get("Api.CourseNotFound"));

        var ids = (dto.PhraseIds ?? []).Distinct().ToList();
        if (ids.Count is 0 or > MaxPhrases) return Result<AddPhrasesResultDto>.Failure(LocalizationHelper.Get("Api.PhrasesInvalid", MaxPhrases));

        var phrases = await db.LessonPhrases.AsNoTracking()
            .Where(p => ids.Contains(p.Id) && p.Lesson.Unit.CourseId == courseId)
            .OrderBy(p => p.Lesson.Unit.Number).ThenBy(p => p.Lesson.SortOrder).ThenBy(p => p.SortOrder)
            .ToListAsync();
        if (phrases.Count == 0) return Result<AddPhrasesResultDto>.Failure(LocalizationHelper.Get("Api.PhraseNotFound"));

        var ready = phrases.Where(p => !p.NeedsReview && p.Translation is not null).ToList();
        var deck = course.Deck is { IsActive: true } current ? current : null;
        if (deck is null && ready.Count > 0)
        {
            // Primeira vez, ou o deck anterior foi eliminado
            deck = new Deck { UserId = userId, Name = course.Title, Language = course.Language, NativeLanguage = course.NativeLanguage };
            db.Decks.Add(deck);
            course.DeckId = deck.Id;
        }

        var added = deck is null ? 0 : await AddCardsAsync(deck, ready);
        await db.SaveChangesAsync();
        return Result<AddPhrasesResultDto>.Success(new(deck?.Id, added, ready.Count - added, phrases.Count - ready.Count));
    }

    private async Task<int> AddCardsAsync(Deck deck, List<LessonPhrase> phrases)
    {
        // Inclui os eliminados: a base de dados só aceita um card por frase em cada deck
        var ids = phrases.Select(p => (Guid?)p.Id).ToList();
        var own = await db.Cards.Where(c => c.DeckId == deck.Id && ids.Contains(c.LessonPhraseId)).ToDictionaryAsync(c => c.LessonPhraseId!.Value);
        var texts = (await db.Cards.Where(c => c.DeckId == deck.Id && c.IsActive).Select(c => c.Front).ToListAsync())
            .ToHashSet(StringComparer.OrdinalIgnoreCase);

        var now = DateTime.UtcNow;
        var added = 0;
        foreach (var phrase in phrases)
        {
            own.TryGetValue(phrase.Id, out var card);
            // A mesma frase pode aparecer em duas aulas
            if (card is { IsActive: true } || !texts.Add(phrase.Text)) continue;

            if (card is null)
            {
                card = new Card { DeckId = deck.Id, LessonPhraseId = phrase.Id };
                db.Cards.Add(card);
            }
            else Restart(card);

            SetFront(card, phrase.Text, deck.Language, phonetic);
            card.Back = phrase.Translation!;
            card.AudioPath = CourseCardAudio.FromPhrase(phrase.AudioPath);
            card.CreatedAt = now.AddMilliseconds(added++); // os cards novos saem por data de criação
        }
        return added;
    }

    /// <summary>Card eliminado que volta: recomeça como novo.</summary>
    private static void Restart(Card card)
    {
        card.IsActive = true;
        card.ListeningRepetitions = card.SpeakingRepetitions = 0;
        card.ListeningEaseFactor = card.SpeakingEaseFactor = 2.5;
        card.ListeningInterval = card.SpeakingInterval = 0;
        card.ListeningNextReview = card.SpeakingNextReview = null;
    }

    private static void SetFront(Card card, string text, string language, IPhoneticService phonetic)
    {
        card.Front = text;
        card.CefrLevel = CefrCalculator.Calculate(text);
        card.Pronunciation = phonetic.Convert(text, language) is { Length: <= MaxPronunciation } converted ? converted : null;
    }

    /// <summary>
    /// Leva para os cards as frases alteradas neste contexto e ainda não gravadas (correcção na Web, ou reimportação).
    /// O que foi mudado à mão no card fica como está. Chamar antes de SaveChanges.
    /// </summary>
    internal static async Task FollowPhrasesAsync(FluentFlowDbContext db, IPhoneticService phonetic, string language, CancellationToken ct = default)
    {
        var changed = db.ChangeTracker.Entries<LessonPhrase>().Where(e => e.State == EntityState.Modified).ToDictionary(e => e.Entity.Id);
        if (changed.Count == 0) return;

        var ids = changed.Keys.Select(id => (Guid?)id).ToList();
        foreach (var card in await db.Cards.Where(c => ids.Contains(c.LessonPhraseId)).ToListAsync(ct))
        {
            var entry = changed[card.LessonPhraseId!.Value];
            var (before, after) = (entry.OriginalValues, entry.Entity);

            if (card.Front != after.Text && card.Front == before.GetValue<string>(nameof(LessonPhrase.Text)))
                SetFront(card, after.Text, language, phonetic);
            if (after.Translation is not null && card.Back == before.GetValue<string?>(nameof(LessonPhrase.Translation)))
                card.Back = after.Translation;
            if (card.AudioPath is not null && card.AudioPath == CourseCardAudio.FromPhrase(before.GetValue<string?>(nameof(LessonPhrase.AudioPath))))
                card.AudioPath = CourseCardAudio.FromPhrase(after.AudioPath);
        }
    }
}
