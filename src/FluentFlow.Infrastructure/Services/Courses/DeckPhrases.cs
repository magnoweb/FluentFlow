using FluentFlow.Core.Entities;
using FluentFlow.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Infrastructure.Services.Courses;

/// <summary>Quais das frases dadas já têm card no deck do curso, pela própria frase ou por outra com o mesmo texto.</summary>
internal static class DeckPhrases
{
    public static async Task<HashSet<Guid>> LoadAsync(FluentFlowDbContext db, Guid? deckId, IEnumerable<LessonPhrase> phrases)
    {
        if (deckId is null) return [];

        var cards = await db.Cards.AsNoTracking()
            .Where(c => c.DeckId == deckId && c.IsActive && c.Deck.IsActive)
            .Select(c => new { c.LessonPhraseId, c.Front })
            .ToListAsync();
        var ids = cards.Select(c => c.LessonPhraseId).ToHashSet();
        var texts = cards.Select(c => c.Front).ToHashSet(StringComparer.OrdinalIgnoreCase);
        return [.. phrases.Where(p => ids.Contains(p.Id) || texts.Contains(p.Text)).Select(p => p.Id)];
    }
}
