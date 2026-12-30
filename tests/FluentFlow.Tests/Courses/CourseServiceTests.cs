using FluentAssertions;
using FluentFlow.Core.DTOs;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Tests.Courses;

public class CourseServiceTests : CourseTestBase
{
    private async Task<CourseMapDto> MapAsync()
    {
        var course = (await Courses().GetCoursesAsync(UserId)).Single();
        return (await Courses().GetMapAsync(course.Id, UserId)).Value!;
    }

    [Fact]
    public async Task Map_ShowsUnitsInOrder_AndContinuesAtTheFirstPendingLesson()
    {
        await ImportAsync(Manifest(14));
        await ImportAsync(Manifest(13));

        var map = await MapAsync();

        map.Units.Select(u => u.Number).Should().Equal(13, 14);
        map.TotalLessons.Should().Be(4);
        map.ContinueLessonId.Should().Be(map.Units[0].Lessons[0].Id);
        map.Units[0].Lessons[0].Should().Match<LessonSummaryDto>(l => l.Type == "Dialogue" && l.PhraseCount == 2 && l.PhrasesToReview == 0);
        map.Units[0].Lessons[1].PhrasesToReview.Should().Be(1);
    }

    [Fact]
    public async Task Progress_UpdatesMapAndList()
    {
        await ImportAsync(Manifest(13));
        await ImportAsync(Manifest(14));
        var map = await MapAsync();
        var first = map.Units[0].Lessons[0].Id;
        var opened = map.Units[1].Lessons[0].Id;

        await Courses().UpdateProgressAsync(first, new() { IsCompleted = true }, UserId);
        await Courses().UpdateProgressAsync(opened, new() { PositionMs = 12_000 }, UserId);

        map = await MapAsync();
        map.CompletedLessons.Should().Be(1);
        map.Units[0].CompletedLessons.Should().Be(1);
        map.ContinueLessonId.Should().Be(opened, "é a aula por concluir aberta mais recentemente");
        (await Courses().GetCoursesAsync(UserId)).Single().CompletedLessons.Should().Be(1);
    }

    [Fact]
    public async Task UpdateProgress_ChangesOnlyTheFieldsSent()
    {
        await ImportAsync(Manifest());
        var id = (await MapAsync()).Units[0].Lessons[0].Id;

        await Courses().UpdateProgressAsync(id, new() { PositionMs = 5_000, Notes = "rever can/could" }, UserId);
        var completed = (await Courses().UpdateProgressAsync(id, new() { IsCompleted = true }, UserId)).Value!;
        completed.Should().Match<LessonProgressDto>(p => p.PositionMs == 5_000 && p.IsCompleted && p.Notes == "rever can/could");

        var again = (await Courses().UpdateProgressAsync(id, new() { IsCompleted = true, PositionMs = 999_999 }, UserId)).Value!;
        again.CompletedAt.Should().Be(completed.CompletedAt);
        again.PositionMs.Should().Be(60_000, "a posição não passa do fim");

        (await Courses().UpdateProgressAsync(id, new() { IsCompleted = false }, UserId)).Value!.CompletedAt.Should().BeNull();
        (await Courses().UpdateProgressAsync(id, new() { Notes = new string('a', 4001) }, UserId)).IsSuccess.Should().BeFalse();
    }

    [Fact]
    public async Task Lesson_HasSignedLinks_AndNavigatesAcrossUnits()
    {
        await ImportAsync(Manifest(13));
        await ImportAsync(Manifest(14));
        var map = await MapAsync();

        var lesson = (await Courses().GetLessonAsync(map.Units[0].Lessons[1].Id, UserId)).Value!;
        lesson.PreviousLessonId.Should().Be(map.Units[0].Lessons[0].Id);
        lesson.NextLessonId.Should().Be(map.Units[1].Lessons[0].Id);

        var first = (await Courses().GetLessonAsync(lesson.PreviousLessonId!.Value, UserId)).Value!;
        first.PreviousLessonId.Should().BeNull();
        first.Assets.Single().Url.Should().StartWith($"media/{UserId}/{CourseId}/u13/01/video.mp4?exp=").And.Contain("&sig=");
        first.Phrases.Select(p => p.AudioUrl is not null).Should().Equal(true, false);
    }

    [Fact]
    public async Task OtherUsers_CannotSeeOrChangeAnything()
    {
        await ImportAsync(Manifest());
        var map = await MapAsync();
        var lessonId = map.Units[0].Lessons[0].Id;
        var phraseId = (await Courses().GetLessonAsync(lessonId, UserId)).Value!.Phrases[0].Id;
        var other = Guid.NewGuid();

        (await Courses().GetCoursesAsync(other)).Should().BeEmpty();
        (await Courses().GetMapAsync(map.Id, other)).IsSuccess.Should().BeFalse();
        (await Courses().GetLessonAsync(lessonId, other)).IsSuccess.Should().BeFalse();
        (await Courses().UpdateProgressAsync(lessonId, new() { IsCompleted = true }, other)).IsSuccess.Should().BeFalse();
        (await Courses().UpdatePhraseAsync(phraseId, new() { Text = "x" }, other)).IsSuccess.Should().BeFalse();
        (await Courses().DeleteAsync(map.Id, true, other)).IsSuccess.Should().BeFalse();
        File.Exists(FullPath("u13/01/video.mp4")).Should().BeTrue();
    }

    [Fact]
    public async Task CorrectingAPhrase_ClearsTheReviewFlag_OnlyWithATranslation()
    {
        await ImportAsync(Manifest());
        var drill = (await MapAsync()).Units[0].Lessons[1].Id;
        var id = (await Courses().GetLessonAsync(drill, UserId)).Value!.Phrases.Single().Id;

        (await Courses().UpdatePhraseAsync(id, new() { Text = " " }, UserId)).IsSuccess.Should().BeFalse();
        (await Courses().UpdatePhraseAsync(id, new() { Text = "Could you wait here?" }, UserId)).Value!.NeedsReview.Should().BeTrue();
        var fixedPhrase = (await Courses().UpdatePhraseAsync(
            id, new() { Text = "Could you wait here?", Translation = "Você poderia esperar aqui?" }, UserId)).Value!;
        fixedPhrase.NeedsReview.Should().BeFalse();
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task Delete_RemovesFilesOnlyWhenAsked(bool deleteFiles)
    {
        await ImportAsync(Manifest());
        var map = await MapAsync();

        (await Courses().DeleteAsync(map.Id, deleteFiles, UserId)).IsSuccess.Should().BeTrue();

        await using var db = NewDb();
        (await db.Courses.AnyAsync()).Should().BeFalse();
        File.Exists(FullPath("u13/01/video.mp4")).Should().Be(!deleteFiles);
    }
}
