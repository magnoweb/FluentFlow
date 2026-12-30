using FluentAssertions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Tests.Courses;

public class CourseImportServiceTests : CourseTestBase
{
    [Fact]
    public async Task Import_CreatesCourseUnitLessonsAndPhrases()
    {
        var result = await ImportAsync(Manifest());

        result.Imported.Should().BeTrue();
        result.Lessons.Should().Be(2);
        result.Phrases.Should().Be(3);
        result.PhrasesToReview.Should().Be(1, "a frase do treino não tem tradução");

        await using var db = NewDb();
        (await db.LessonAssets.SingleAsync()).StoragePath.Should().Be($"{UserId}/{CourseId}/u13/01/video.mp4");
    }

    [Fact]
    public async Task ImportingTwice_DoesNotDuplicateAnything()
    {
        await ImportAsync(Manifest());
        Guid[] Ids() { using var db = NewDb(); return db.LessonPhrases.Select(p => p.Id).OrderBy(i => i).ToArray(); }
        var before = Ids();

        (await ImportAsync(Manifest())).Imported.Should().BeTrue();

        await using var db = NewDb();
        (await db.Courses.CountAsync()).Should().Be(1);
        (await db.CourseUnits.CountAsync()).Should().Be(1);
        (await db.CourseLessons.CountAsync()).Should().Be(2);
        (await db.LessonAssets.CountAsync()).Should().Be(1);
        Ids().Should().Equal(before, "os ids mantêm a ligação aos cards");
    }

    [Fact]
    public async Task SecondUnit_JoinsTheSameCourse()
    {
        var first = await ImportAsync(Manifest(13));
        var second = await ImportAsync(Manifest(14));

        second.CourseId.Should().Be(first.CourseId);
        await using var db = NewDb();
        (await db.CourseUnits.CountAsync()).Should().Be(2);
        (await db.CourseLessons.CountAsync()).Should().Be(4);
    }

    [Fact]
    public async Task Reimport_UpdatesAndRemoves_ButKeepsProgressAndCorrections()
    {
        await ImportAsync(Manifest());
        await using (var db = NewDb())
        {
            var lesson = await db.CourseLessons.SingleAsync(l => l.ExternalId == "01");
            db.LessonProgress.Add(new LessonProgress { UserId = UserId, LessonId = lesson.Id, IsCompleted = true });
            var phrase = await db.LessonPhrases.SingleAsync(p => p.LessonId == lesson.Id && p.ExternalId == "p1");
            phrase.Translation = "Me empresta uma caneta?";
            phrase.IsEdited = true;
            await db.SaveChangesAsync();
        }

        var manifest = Manifest();
        manifest.Lessons[0].Title = "Título novo";
        manifest.Lessons[0].Phrases[1].Translation = "Tome.";
        manifest.Lessons.RemoveAt(1);
        await ImportAsync(manifest);

        await using var check = NewDb();
        var kept = await check.CourseLessons.Include(l => l.Phrases).Include(l => l.Progress).SingleAsync();
        kept.Title.Should().Be("Título novo");
        kept.Progress.Should().ContainSingle(p => p.IsCompleted);
        kept.Phrases.Single(p => p.ExternalId == "p1").Translation.Should().Be("Me empresta uma caneta?");
        kept.Phrases.Single(p => p.ExternalId == "p2").Translation.Should().Be("Tome.");
    }

    [Fact]
    public async Task FileProblems_AreAllReported_AndNothingIsSaved()
    {
        var manifest = Manifest();
        File.Delete(FullPath("u13/01/p1.mp3"));
        File.WriteAllText(FullPath("u13/01/video.mp4"), "video 99"); // mesmo tamanho, outro conteúdo
        var pdf = PutFile<ManifestAssetDto>("u13/02/aula.pdf", "pdf completo");
        pdf.Kind = "Pdf";
        manifest.Lessons[1].Assets = [pdf];
        File.WriteAllText(FullPath("u13/02/aula.pdf"), "pdf"); // envio interrompido

        var result = await ImportAsync(manifest);

        result.Imported.Should().BeFalse();
        result.FileProblems.Select(p => (Path.GetFileName(p.Path), p.Problem)).Should().BeEquivalentTo(
            [("p1.mp3", "Missing"), ("video.mp4", "HashMismatch"), ("aula.pdf", "SizeMismatch")]);
        await using var db = NewDb();
        (await db.Courses.AnyAsync()).Should().BeFalse();
    }

    [Fact]
    public async Task FilesOfAnotherUser_AreNotVisible()
    {
        var other = Guid.NewGuid();
        var manifest = Manifest(userId: other);

        (await ImportAsync(manifest)).FileProblems.Should().OnlyContain(p => p.Problem == "Missing");
        (await ImportAsync(manifest, other)).Imported.Should().BeTrue();
    }

    public static TheoryData<string, Action<CourseManifestDto>> InvalidManifests => new()
    {
        { "formatVersion", m => m.FormatVersion = 2 },
        { "course", m => m.Course = null },
        { "course.id", m => m.Course!.Id = "../outro" },
        { "course.id", m => m.Course!.Id = "Curso" },
        { "unit.number", m => m.Unit!.Number = 0 },
        { "lessons", m => m.Lessons = [] },
        { "lessons", m => m.Lessons = null! },
        { "lessons", m => m.Lessons[1].Id = "01" },
        { "lessons[0].type", m => m.Lessons[0].Type = "3" },
        { "lessons[0].day", m => m.Lessons[0].Day = 8 },
        { "lessons[0].assets[0].path", m => m.Lessons[0].Assets[0].Path = "../../outro/video.mp4" },
        { "lessons[0].assets[0].path", m => m.Lessons[0].Assets[0].Path = "/etc/video.mp4" },
        { "lessons[0].assets[0].sha256", m => m.Lessons[0].Assets[0].Sha256 = "abc" },
        { "lessons[0].phrases", m => m.Lessons[0].Phrases[1].Id = "P1" },
        { "lessons[0].phrases[0].text", m => m.Lessons[0].Phrases[0].Text = " " },
        { "lessons[0].phrases[0].text", m => m.Lessons[0].Phrases[0].Text = new string('a', 1001) },
    };

    [Theory]
    [MemberData(nameof(InvalidManifests))]
    public async Task InvalidManifest_IsRejected(string where, Action<CourseManifestDto> change)
    {
        var manifest = Manifest();
        change(manifest);

        var result = await ImportAsync(manifest);

        result.Imported.Should().BeFalse();
        result.Errors.Should().Contain(e => e.StartsWith(where + ":"));
    }
}
