using FluentAssertions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using FluentFlow.Core.Enums;
using FluentFlow.Infrastructure.Data;
using FluentFlow.Infrastructure.Services;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Tests.Services;

public class StudySchedulerServiceTests
{
    // Só os cards vindos de cursos têm áudio assinado
    private sealed class NoSigner : FluentFlow.Core.Interfaces.IMediaUrlSigner
    {
        public string CreateUrl(string path) => throw new NotSupportedException();
        public bool IsValid(string path, long expiresAtUnix, string? signature) => false;
    }

    [Theory]
    [InlineData(StudyMode.Listening)]
    [InlineData(StudyMode.Speaking)]
    public void NewCards_ComeOutInCreationOrder(StudyMode mode)
    {
        var start = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var today = new DateTime(2026, 1, 10, 0, 0, 0, DateTimeKind.Utc);
        var deck = new Deck { Name = "Curso", Language = "en", NativeLanguage = "pt", MaxNewCardsPerDay = 3 };

        // A base de dados não garante a ordem: os cards chegam baralhados
        var cards = new[] { 4, 1, 5, 2, 3 }
            .Select(n => new Card { Front = $"Phrase {n}", Back = $"Frase {n}", CreatedAt = start.AddMinutes(n) })
            .ToList();

        var (_, _, newCards) = StudySchedulerService.GetAvailableCards(
            cards, new StudySchedulerService.StudiedToday(new HashSet<Guid>(), 0), deck, mode, today, today.AddDays(1));

        newCards.Select(c => c.Front).Should().Equal("Phrase 1", "Phrase 2", "Phrase 3");
    }

    [Theory]
    [InlineData(StudyMode.Listening)]
    [InlineData(StudyMode.Speaking)]
    public async Task NewCardLimit_IsPerDay_NotPerSession(StudyMode mode)
    {
        var options = new DbContextOptionsBuilder<FluentFlowDbContext>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options;
        await using var db = new FluentFlowDbContext(options);
        var userId = Guid.NewGuid();
        var deck = new Deck { UserId = userId, Name = "Curso", Language = "en", NativeLanguage = "pt", MaxNewCardsPerDay = 3 };
        db.Decks.Add(deck);
        db.Cards.AddRange(Enumerable.Range(1, 10).Select(n => new Card { DeckId = deck.Id, Front = $"Phrase {n}", Back = "Frase" }));
        await db.SaveChangesAsync();
        var scheduler = new StudySchedulerService(db, new NoSigner());
        var sessions = new StudySessionService(db, new ReviewService());

        async Task<int> NewCardsAsync() => (await scheduler.GetPlanAsync(deck.Id, userId, mode)).Value!.NewCards;
        async Task StudyAsync(int count)
        {
            var cards = (await scheduler.GetPlanAsync(deck.Id, userId, mode)).Value!.Cards.Take(count).ToList();
            var session = (await sessions.StartAsync(new StartSessionDto(deck.Id, mode), userId)).Value;
            foreach (var card in cards)
                (await sessions.SubmitReviewAsync(new SubmitReviewDto(session, card.Id, 4, null, null), userId)).IsSuccess.Should().BeTrue();
            await sessions.EndAsync(session, userId);
        }

        (await NewCardsAsync()).Should().Be(3);
        await StudyAsync(2);
        (await NewCardsAsync()).Should().Be(1, "dois dos três novos de hoje já foram vistos");
        await StudyAsync(1);
        (await NewCardsAsync()).Should().Be(0, "outra sessão no mesmo dia não dá mais cards novos");

        // O outro modo tem o seu próprio limite
        var other = mode == StudyMode.Listening ? StudyMode.Speaking : StudyMode.Listening;
        (await scheduler.GetPlanAsync(deck.Id, userId, other)).Value!.NewCards.Should().Be(3);
    }
}
