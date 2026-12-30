using FluentAssertions;
using FluentFlow.Core.DTOs;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Tests.Courses;

public class DrillServiceTests : CourseTestBase
{
    /// <summary>A unidade de base (2 frases boas, 1 por rever) mais <paramref name="extra"/> frases na primeira aula.</summary>
    private async Task<Guid> ImportedAsync(int extra = 0, params ManifestPhraseDto[] more)
    {
        var manifest = Manifest();
        manifest.Lessons[0].Phrases!.AddRange(Enumerable.Range(1, extra).Select(n => new ManifestPhraseDto { Id = $"x{n}", Text = $"The blue house number {n}.", Translation = $"A casa azul número {n}." }));
        manifest.Lessons[0].Phrases!.AddRange(more);
        await ImportAsync(manifest);
        return (await NewDb().CourseUnits.SingleAsync()).Id;
    }

    private async Task<DrillRoundDto> RoundAsync(Guid unit, Guid? lesson = null) => (await Drill().GetRoundAsync(unit, lesson, UserId)).Value!;

    private async Task RecordAsync(DrillPhraseDto phrase, bool onTime) =>
        (await Drill().RecordAsync(phrase.Id, new() { WasOnTime = onTime }, UserId)).IsSuccess.Should().BeTrue();

    [Fact]
    public async Task Round_has_ten_phrases_and_skips_what_needs_review()
    {
        var round = await RoundAsync(await ImportedAsync(extra: 15));

        round.Phrases.Should().HaveCount(10).And.OnlyHaveUniqueItems();
        round.Should().BeEquivalentTo(new { Total = 17, OnTime = 0, PhrasesToReview = 1, Language = "en", NativeLanguage = "pt" });
    }

    [Fact]
    public async Task Missed_come_first_then_new_then_the_oldest_known()
    {
        var unit = await ImportedAsync(extra: 13); // 15 frases
        var first = await RoundAsync(unit);
        foreach (var phrase in first.Phrases.Take(8)) await RecordAsync(phrase, true);
        foreach (var phrase in first.Phrases.Skip(8)) await RecordAsync(phrase, false);

        var second = await RoundAsync(unit);

        second.OnTime.Should().Be(8);
        var ids = second.Phrases.Select(p => p.Id).ToList();
        ids.Should().Contain(first.Phrases.Skip(8).Select(p => p.Id), "falharam");
        ids.Except(first.Phrases.Select(p => p.Id)).Should().HaveCount(5, "são todas as que nunca saíram");
        ids.Should().Contain(first.Phrases.Take(3).Select(p => p.Id), "das sabidas, voltam as mais antigas");
    }

    [Fact]
    public async Task Only_the_latest_attempt_counts()
    {
        var unit = await ImportedAsync();
        var phrase = (await RoundAsync(unit)).Phrases[0];
        await RecordAsync(phrase, true);
        await RecordAsync(phrase, false);
        (await RoundAsync(unit)).OnTime.Should().Be(0);

        await RecordAsync(phrase, true);
        (await RoundAsync(unit)).OnTime.Should().Be(1);
    }

    [Fact]
    public async Task Variations_count_once_and_long_texts_stay_out()
    {
        var unit = await ImportedAsync(0,
            new() { Id = "a", Text = "We're busy.", Translation = "Estamos ocupados.", Group = "g" },
            new() { Id = "b", Text = "We are busy.", Translation = "Estamos ocupados.", Group = "g" },
            new() { Id = "c", Text = string.Join(' ', Enumerable.Repeat("word", 13)), Translation = "Longo." });

        (await RoundAsync(unit)).Total.Should().Be(3);
    }

    [Fact]
    public async Task A_lesson_can_be_practised_alone()
    {
        var unit = await ImportedAsync();
        var lessons = await NewDb().CourseLessons.OrderBy(l => l.SortOrder).ToListAsync();

        (await RoundAsync(unit, lessons[0].Id)).Should().BeEquivalentTo(new { LessonTitle = "Na loja de bicicletas", Total = 2, PhrasesToReview = 0 });
        (await RoundAsync(unit, lessons[1].Id)).Should().BeEquivalentTo(new { Total = 0, PhrasesToReview = 1 });
        (await Drill().GetRoundAsync(unit, Guid.NewGuid(), UserId)).IsSuccess.Should().BeFalse();
    }

    [Fact]
    public async Task Another_user_gets_nothing()
    {
        var unit = await ImportedAsync();
        var phrase = (await RoundAsync(unit)).Phrases[0];

        (await Drill().GetRoundAsync(unit, null, Guid.NewGuid())).IsSuccess.Should().BeFalse();
        (await Drill().RecordAsync(phrase.Id, new() { WasOnTime = true }, Guid.NewGuid())).IsSuccess.Should().BeFalse();
        (await NewDb().DrillAttempts.AnyAsync()).Should().BeFalse();
    }
}
