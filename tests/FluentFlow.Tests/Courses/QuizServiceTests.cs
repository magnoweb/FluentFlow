using FluentAssertions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;

namespace FluentFlow.Tests.Courses;

public class QuizServiceTests : CourseTestBase
{
    private async Task<Guid> UnitAsync()
    {
        var manifest = Manifest();
        manifest.Lessons[0].Phrases = [.. Enumerable.Range(1, 12).Select(i => new ManifestPhraseDto
        {
            Id = $"p{i}", Text = $"The robot number {i} sings well.", Translation = $"O robô número {i} canta bem.",
            Audio = PutFile<ManifestFileDto>($"u13/01/p{i}.mp3", $"som {i}")
        })];
        return (await ImportAsync(manifest)).UnitId!.Value;
    }

    private async Task<QuizAttemptDto> StartAsync(Guid unit, bool speaking = true) =>
        (await Quiz().StartAsync(unit, new() { IncludeSpeaking = speaking }, UserId)).Value!;

    private async Task<QuizQuestion> StoredAsync(Guid id)
    {
        await using var db = NewDb();
        return await db.QuizQuestions.SingleAsync(q => q.Id == id);
    }

    /// <summary>Responde a tudo; wrong erra as primeiras perguntas que não sejam de falar.</summary>
    private async Task<QuizAttemptDto> CompleteAsync(QuizAttemptDto quiz, int wrong = 0)
    {
        foreach (var question in quiz.Questions)
        {
            var stored = await StoredAsync(question.Id);
            if (question.Kind == "Speak") await Quiz(new FakeWhisper(stored.Text)).AnswerSpeechAsync(question.Id, new() { AudioBase64 = "AAAA", Extension = ".webm" }, UserId);
            else await Quiz().AnswerAsync(question.Id, wrong-- > 0 ? "" : question.Kind == "Listen" ? stored.Translation : stored.Text, UserId);
        }
        return (await Quiz().FinishAsync(quiz.Id, UserId)).Value!;
    }

    [Fact]
    public async Task Questions_do_not_reveal_the_answer()
    {
        var quiz = await StartAsync(await UnitAsync());

        quiz.Questions.Should().HaveCount(12).And.OnlyContain(q => q.Result == null);
        quiz.Questions.Where(q => q.Kind is "Listen" or "Dictation").Should().OnlyContain(q => q.Prompt == null && q.AudioUrl != null);
        quiz.Questions.Where(q => q.Kind is "Write" or "Speak").Should().OnlyContain(q => q.Prompt != null && q.AudioUrl == null);
    }

    [Fact]
    public async Task A_perfect_quiz_scores_100_and_shows_on_the_map()
    {
        var unit = await UnitAsync();
        var result = await CompleteAsync(await StartAsync(unit));

        result.Score.Should().Be(100);
        result.IsCompleted.Should().BeTrue();
        result.Skills.Sum(s => s.Correct).Should().Be(12);

        var course = (await Courses().GetCoursesAsync(UserId)).Single();
        (await Courses().GetMapAsync(course.Id, UserId)).Value!.Units.Single().BestQuizScore.Should().Be(100);
    }

    [Fact]
    public async Task Overview_keeps_the_best_score_and_the_history()
    {
        var unit = await UnitAsync();
        await CompleteAsync(await StartAsync(unit));
        await CompleteAsync(await StartAsync(unit), wrong: 3);

        var overview = (await Quiz().GetOverviewAsync(unit, UserId)).Value!;

        overview.QuestionCount.Should().Be(12);
        overview.PhrasesToReview.Should().Be(1);
        overview.BestScore.Should().Be(100);
        overview.History.Select(h => h.Score).Should().Equal(75, 100);
        overview.OpenAnswered.Should().BeNull();
    }

    [Fact]
    public async Task Starting_again_resumes_the_open_quiz()
    {
        var unit = await UnitAsync();
        var first = await StartAsync(unit);
        await Quiz().AnswerAsync(first.Questions[0].Id, "", UserId);

        var again = await StartAsync(unit);

        again.Id.Should().Be(first.Id);
        again.Questions[0].Result.Should().NotBeNull();
        (await Quiz().GetOverviewAsync(unit, UserId)).Value!.OpenAnswered.Should().Be(1);
    }

    [Fact]
    public async Task An_old_open_quiz_is_replaced()
    {
        var unit = await UnitAsync();
        var old = await StartAsync(unit);
        await using (var db = NewDb())
        {
            (await db.QuizAttempts.SingleAsync()).CreatedAt = DateTime.UtcNow.AddDays(-2);
            await db.SaveChangesAsync();
        }

        (await StartAsync(unit)).Id.Should().NotBe(old.Id);
        await using var check = NewDb();
        (await check.QuizAttempts.CountAsync()).Should().Be(1);
    }

    [Fact]
    public async Task Only_the_first_written_answer_counts()
    {
        var quiz = await StartAsync(await UnitAsync());
        var question = quiz.Questions.First(q => q.Kind == "Dictation");
        await Quiz().AnswerAsync(question.Id, "nothing like it", UserId);

        var second = await Quiz().AnswerAsync(question.Id, (await StoredAsync(question.Id)).Text, UserId);

        second.Value!.IsCorrect.Should().BeFalse();
        second.Value.TextWords.Should().NotBeEmpty();
    }

    [Fact]
    public async Task Speaking_can_be_repeated_and_the_best_counts()
    {
        var quiz = await StartAsync(await UnitAsync());
        var question = quiz.Questions.First(q => q.Kind == "Speak");
        var text = (await StoredAsync(question.Id)).Text;
        Task<Core.Common.Result<QuizResultDto>> Say(string heard) =>
            Quiz(new FakeWhisper(heard)).AnswerSpeechAsync(question.Id, new() { AudioBase64 = "AAAA", Extension = "../../x" }, UserId);

        (await Say("[BLANK_AUDIO]")).IsSuccess.Should().BeFalse("o silêncio não gasta a pergunta");
        (await Say("The robot")).Value!.IsCorrect.Should().BeFalse();
        (await Say(text)).Value!.IsCorrect.Should().BeTrue();
        (await Say("bananas")).Value!.IsCorrect.Should().BeTrue("uma tentativa pior não apaga a boa");
    }

    [Fact]
    public async Task Accepting_my_answer_changes_the_score_even_after_finishing()
    {
        var quiz = await StartAsync(await UnitAsync(), speaking: false);
        var question = quiz.Questions.First(q => q.Kind == "Write");
        await Quiz().AnswerAsync(question.Id, "Another good translation", UserId);
        var result = await CompleteAsync(quiz);
        result.Score.Should().Be(92);

        (await Quiz().AcceptAsync(question.Id, UserId)).Value!.IsAccepted.Should().BeTrue();

        (await Quiz().GetAttemptAsync(quiz.Id, UserId)).Value!.Score.Should().Be(100);
    }

    [Fact]
    public async Task A_skipped_question_cannot_be_accepted()
    {
        var quiz = await StartAsync(await UnitAsync());
        var question = quiz.Questions.First(q => q.Kind == "Write");
        await Quiz().AnswerAsync(question.Id, null, UserId);
        (await Quiz().AcceptAsync(question.Id, UserId)).IsSuccess.Should().BeFalse();
    }

    [Fact]
    public async Task Writing_accepts_another_phrase_with_the_same_translation()
    {
        var unit = await UnitAsync();
        var quiz = await StartAsync(unit);
        var question = quiz.Questions.First(q => q.Kind == "Write");
        await using (var db = NewDb())
        {
            var other = await db.LessonPhrases.FirstAsync(p => p.Lesson.UnitId == unit && p.Translation != question.Prompt && p.Translation != null);
            other.Text = "Machine sings nicely.";
            other.Translation = question.Prompt;
            await db.SaveChangesAsync();
        }
        (await Quiz().AnswerAsync(question.Id, "Machine sings nicely", UserId)).Value!.IsCorrect.Should().BeTrue();
    }

    [Fact]
    public async Task Missed_phrases_return_in_the_next_quiz()
    {
        var unit = await UnitAsync();
        await using (var db = NewDb())
        {
            var lesson = await db.CourseLessons.FirstAsync(l => l.UnitId == unit);
            for (var i = 20; i < 60; i++) db.LessonPhrases.Add(new() { LessonId = lesson.Id, ExternalId = $"x{i}", Text = $"The green car number {i} is fast.", Translation = $"O carro verde {i} é rápido.", AudioPath = "a.mp3" });
            await db.SaveChangesAsync();
        }
        var quiz = await StartAsync(unit);
        await CompleteAsync(quiz, wrong: 4);
        var missed = new List<Guid>();
        foreach (var q in quiz.Questions.Take(4)) missed.Add((await StoredAsync(q.Id)).PhraseId);

        var next = await StartAsync(unit);
        var phrases = new List<Guid>();
        foreach (var q in next.Questions) phrases.Add((await StoredAsync(q.Id)).PhraseId);

        phrases.Should().Contain(missed);
    }

    [Fact]
    public async Task Cannot_finish_with_open_questions() =>
        (await Quiz().FinishAsync((await StartAsync(await UnitAsync())).Id, UserId)).IsSuccess.Should().BeFalse();

    [Fact]
    public async Task Another_user_sees_nothing()
    {
        var unit = await UnitAsync();
        var quiz = await StartAsync(unit);
        var stranger = Guid.NewGuid();

        (await Quiz().GetOverviewAsync(unit, stranger)).IsSuccess.Should().BeFalse();
        (await Quiz().StartAsync(unit, new(), stranger)).IsSuccess.Should().BeFalse();
        (await Quiz().GetAttemptAsync(quiz.Id, stranger)).IsSuccess.Should().BeFalse();
        (await Quiz().AnswerAsync(quiz.Questions[0].Id, "x", stranger)).IsSuccess.Should().BeFalse();
        (await Quiz().AcceptAsync(quiz.Questions[0].Id, stranger)).IsSuccess.Should().BeFalse();
    }

    [Fact]
    public async Task Reimporting_keeps_the_results()
    {
        var unit = await UnitAsync();
        await CompleteAsync(await StartAsync(unit));
        await ImportAsync(Manifest()); // as frases p3 a p12 saem do curso

        var overview = (await Quiz().GetOverviewAsync(unit, UserId)).Value!;
        overview.BestScore.Should().Be(100);
        overview.QuestionCount.Should().Be(0);
        (await Quiz().GetAttemptAsync(overview.History[0].Id, UserId)).Value!.Questions.Should().HaveCount(12);
    }
}
