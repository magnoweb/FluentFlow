using FluentAssertions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Tests.Courses;

public class CourseCardServiceTests : CourseTestBase
{
    private async Task<(Guid Course, List<LessonPhrase> Phrases)> ImportedAsync(params int[] units)
    {
        foreach (var unit in units.DefaultIfEmpty(13)) await ImportAsync(Manifest(unit));
        var db = NewDb();
        return ((await db.Courses.SingleAsync()).Id,
            await db.LessonPhrases.Include(p => p.Lesson).OrderBy(p => p.Lesson.Unit.Number).ThenBy(p => p.Lesson.SortOrder).ThenBy(p => p.SortOrder).ToListAsync());
    }

    private async Task<AddPhrasesResultDto> AddAsync(Guid course, params LessonPhrase[] phrases)
    {
        var result = await CourseCards().AddAsync(course, new() { PhraseIds = [.. phrases.Select(p => p.Id)] }, UserId);
        result.IsSuccess.Should().BeTrue();
        return result.Value!;
    }

    private async Task<List<CardDto>> DeckCardsAsync(Guid deckId) => [.. (await Cards().GetByDeckAsync(deckId, UserId, 1, 50, null)).Items];

    [Fact]
    public async Task First_phrases_create_the_deck_and_keep_the_lesson_order()
    {
        var (course, phrases) = await ImportedAsync();

        var result = await AddAsync(course, phrases[2], phrases[1], phrases[0]);

        result.Should().BeEquivalentTo(new { Added = 2, AlreadyInDeck = 0, NeedReview = 1 });
        var deck = await NewDb().Decks.SingleAsync();
        deck.Should().BeEquivalentTo(new { UserId, Name = "Curso de teste", Language = "en", NativeLanguage = "pt" });
        var cards = await DeckCardsAsync(deck.Id);
        cards.Select(c => c.Front).Should().Equal("Can I borrow a pen?", "Here you go.");
        cards[0].Back.Should().Be("Posso pegar uma caneta?");
        cards[0].Pronunciation.Should().NotBeNull();
        cards[0].CreatedAt.Should().BeBefore(cards[1].CreatedAt);
    }

    [Fact]
    public async Task Course_audio_reaches_the_card_as_a_signed_link()
    {
        var (course, phrases) = await ImportedAsync();
        var deck = (await AddAsync(course, phrases[0], phrases[1])).DeckId!.Value;

        var cards = await DeckCardsAsync(deck);

        OpensMedia(cards[0].AudioPath!).Should().BeTrue();
        cards[1].AudioPath.Should().BeNull();
    }

    [Fact]
    public async Task A_client_cannot_point_a_card_to_a_private_file()
    {
        var (course, phrases) = await ImportedAsync();
        var deck = (await AddAsync(course, phrases[1])).DeckId!.Value;
        var card = (await DeckCardsAsync(deck)).Single();

        foreach (var path in new[] { $"media/{Guid.NewGuid()}/curso/x.mp3", "Media/x.mp3" })
            await Cards().UpdateAsync(card.Id, new UpdateCardDto(card.Front, card.Back, null, path), UserId);

        (await DeckCardsAsync(deck)).Single().AudioPath.Should().BeNull();
    }

    [Fact]
    public async Task Editing_a_card_keeps_the_course_audio()
    {
        var (course, phrases) = await ImportedAsync();
        var deck = (await AddAsync(course, phrases[0])).DeckId!.Value;
        var card = (await DeckCardsAsync(deck)).Single();

        await Cards().UpdateAsync(card.Id, new UpdateCardDto(card.Front, "Outra tradução", null, card.AudioPath), UserId);
        OpensMedia((await DeckCardsAsync(deck)).Single().AudioPath!).Should().BeTrue();

        await Cards().UpdateAsync(card.Id, new UpdateCardDto(card.Front, card.Back, null, ""), UserId);
        (await DeckCardsAsync(deck)).Single().AudioPath.Should().BeNull();
    }

    [Fact]
    public async Task The_same_phrase_enters_only_once()
    {
        var (course, phrases) = await ImportedAsync(13, 14); // as duas unidades têm as mesmas frases
        await AddAsync(course, phrases[0]);

        var result = await AddAsync(course, phrases[0], phrases[3]);

        result.Should().BeEquivalentTo(new { Added = 0, AlreadyInDeck = 2 });
        (await NewDb().Cards.CountAsync()).Should().Be(1);
        var lesson = await Courses().GetLessonAsync(phrases[3].LessonId, UserId);
        lesson.Value!.Phrases.Select(p => p.InDeck).Should().Equal(true, false);
    }

    [Fact]
    public async Task A_deleted_card_comes_back_as_new()
    {
        var (course, phrases) = await ImportedAsync();
        var deck = (await AddAsync(course, phrases[0])).DeckId!.Value;
        await using (var db = NewDb())
        {
            var card = await db.Cards.SingleAsync();
            (card.IsActive, card.ListeningRepetitions, card.ListeningNextReview) = (false, 4, DateTime.UtcNow.AddDays(30));
            await db.SaveChangesAsync();
        }

        (await AddAsync(course, phrases[0])).Added.Should().Be(1);

        var back = (await DeckCardsAsync(deck)).Single();
        (back.ListeningRepetitions, back.ListeningNextReview).Should().Be((0, null));
    }

    [Fact]
    public async Task A_deleted_deck_is_replaced()
    {
        var (course, phrases) = await ImportedAsync();
        var first = (await AddAsync(course, phrases[0])).DeckId!.Value;
        await using (var db = NewDb())
        {
            (await db.Decks.SingleAsync()).IsActive = false;
            await db.SaveChangesAsync();
        }
        (await Courses().GetMapAsync(course, UserId)).Value!.DeckId.Should().BeNull();
        (await Courses().GetLessonAsync(phrases[0].LessonId, UserId)).Value!.Phrases[0].InDeck.Should().BeFalse();

        var second = await AddAsync(course, phrases[0]);

        second.Should().BeEquivalentTo(new { Added = 1 });
        second.DeckId.Should().NotBe(first);
        (await Courses().GetMapAsync(course, UserId)).Value!.DeckId.Should().Be(second.DeckId);
    }

    [Fact]
    public async Task Phrases_waiting_for_review_do_not_create_a_deck()
    {
        var (course, phrases) = await ImportedAsync();

        (await AddAsync(course, phrases[2])).Should().BeEquivalentTo(new { DeckId = (Guid?)null, Added = 0, NeedReview = 1 });

        (await NewDb().Decks.AnyAsync()).Should().BeFalse();
    }

    [Fact]
    public async Task Another_user_gets_nothing()
    {
        var (course, phrases) = await ImportedAsync();
        var other = await ImportAsync(Manifest(userId: Guid.NewGuid()), Guid.NewGuid());

        (await CourseCards().AddAsync(course, new() { PhraseIds = [phrases[0].Id] }, Guid.NewGuid())).IsSuccess.Should().BeFalse();
        (await CourseCards().AddAsync(course, new() { PhraseIds = [Guid.NewGuid()] }, UserId)).IsSuccess.Should().BeFalse();
        (await CourseCards().AddAsync(course, new(), UserId)).IsSuccess.Should().BeFalse();
    }

    [Fact]
    public async Task Correcting_a_phrase_corrects_the_card_but_not_what_was_changed_by_hand()
    {
        var (course, phrases) = await ImportedAsync();
        var deck = (await AddAsync(course, phrases[0], phrases[1])).DeckId!.Value;
        var cards = await DeckCardsAsync(deck);
        await Cards().UpdateAsync(cards[1].Id, new UpdateCardDto("Here you are.", cards[1].Back, null), UserId);

        await Courses().UpdatePhraseAsync(phrases[0].Id, new() { Text = "Can I borrow your pen?", Translation = "Me empresta a caneta?" }, UserId);
        await Courses().UpdatePhraseAsync(phrases[1].Id, new() { Text = "There you go.", Translation = "Aqui tem." }, UserId);

        cards = await DeckCardsAsync(deck);
        cards.Select(c => c.Front).Should().Equal("Can I borrow your pen?", "Here you are.");
        cards.Select(c => c.Back).Should().Equal("Me empresta a caneta?", "Aqui tem.");
        cards[0].Pronunciation.Should().Contain("your");
    }

    [Fact]
    public async Task Reimporting_moves_the_audio_and_deleting_the_files_removes_it()
    {
        var (course, phrases) = await ImportedAsync();
        var deck = (await AddAsync(course, phrases[0])).DeckId!.Value;
        var manifest = Manifest();
        manifest.Lessons[0].Phrases![0].Audio = PutFile<ManifestFileDto>("u13/01/novo.mp3", "novo");

        await ImportAsync(manifest);
        (await DeckCardsAsync(deck)).Single().AudioPath.Should().Contain("novo.mp3");

        (await Courses().DeleteAsync(course, deleteFiles: true, UserId)).IsSuccess.Should().BeTrue();
        (await DeckCardsAsync(deck)).Single().AudioPath.Should().BeNull();
        Directory.CreateDirectory(MediaRoot);
    }

    [Fact]
    public async Task Quiz_tells_which_phrases_are_in_the_deck()
    {
        var manifest = Manifest();
        manifest.Lessons[0].Phrases!.AddRange(Enumerable.Range(1, 8).Select(n => new ManifestPhraseDto { Id = $"x{n}", Text = $"The blue house number {n}.", Translation = $"A casa azul número {n}." }));
        await ImportAsync(manifest);
        await using var db = NewDb();
        var unit = await db.CourseUnits.SingleAsync();
        var quiz = (await Quiz().StartAsync(unit.Id, new() { IncludeSpeaking = false }, UserId)).Value!;
        var phrase = quiz.Questions[0].PhraseId;

        await CourseCards().AddAsync(unit.CourseId, new() { PhraseIds = [phrase] }, UserId);

        (await Quiz().GetAttemptAsync(quiz.Id, UserId)).Value!.Questions.Should().OnlyContain(q => q.InDeck == (q.PhraseId == phrase));
    }
}
