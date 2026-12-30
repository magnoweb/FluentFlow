using FluentAssertions;
using FluentFlow.Core.Enums;
using FluentFlow.Infrastructure.Services.Courses;

namespace FluentFlow.Tests.Courses;

public class QuizBuilderTests
{
    private static readonly HashSet<Guid> None = [];

    private static List<QuizPhrase> Phrases(int count, int lessons = 1, bool audio = true, string name = "robot")
    {
        var ids = Enumerable.Range(0, lessons).Select(_ => Guid.NewGuid()).ToArray();
        return [.. Enumerable.Range(0, count).Select(i => new QuizPhrase(Guid.NewGuid(), ids[i % lessons], $"The {name} number r{i} sings.", $"O {name} r{i} canta.", audio, null))];
    }

    [Fact]
    public void Splits_the_questions_between_skills()
    {
        var quiz = QuizBuilder.Build(Phrases(60), None, None, true, new Random(1));

        quiz.Should().HaveCount(15);
        quiz.GroupBy(q => q.Kind).Select(g => (g.Key, g.Count())).Should().Equal(
            (QuizQuestionKind.Listen, 4), (QuizQuestionKind.Dictation, 4), (QuizQuestionKind.Write, 4), (QuizQuestionKind.Speak, 3));
        quiz.Select(q => q.Phrase.Id).Should().OnlyHaveUniqueItems();
    }

    [Fact]
    public void Without_microphone_there_is_no_speaking() =>
        QuizBuilder.Build(Phrases(60), None, None, false, new Random(1)).GroupBy(q => q.Kind).Select(g => g.Count()).Should().Equal(5, 5, 5);

    [Fact]
    public void Without_audio_there_is_nothing_to_listen_to() =>
        QuizBuilder.Build(Phrases(60, audio: false), None, None, true, new Random(1)).Should().HaveCount(15)
            .And.OnlyContain(q => q.Kind == QuizQuestionKind.Write || q.Kind == QuizQuestionKind.Speak);

    [Fact]
    public void Options_are_four_different_and_include_the_answer()
    {
        foreach (var question in QuizBuilder.Build(Phrases(30), None, None, true, new Random(2)).Where(q => q.Kind == QuizQuestionKind.Listen))
            question.Options.Should().HaveCount(4).And.OnlyHaveUniqueItems().And.Contain(question.Phrase.Translation);
    }

    [Fact]
    public void Missed_phrases_come_first_and_seen_ones_last()
    {
        var phrases = Phrases(40, lessons: 3);
        var missed = phrases.Take(5).Select(p => p.Id).ToHashSet();
        var seen = phrases.Take(20).Select(p => p.Id).ToHashSet();

        var ids = QuizBuilder.Build(phrases, missed, seen, true, new Random(3)).Select(q => q.Phrase.Id).ToList();

        ids.Should().Contain(missed);
        ids.Except(missed).Should().NotIntersectWith(seen);
    }

    [Fact]
    public void A_big_lesson_does_not_take_over()
    {
        var phrases = Phrases(50).Concat(Phrases(5, name: "bird")).Concat(Phrases(5, name: "child")).ToList();
        QuizBuilder.Build(phrases, None, None, true, new Random(4)).GroupBy(q => q.Phrase.LessonId).Should().OnlyContain(g => g.Count() == 5);
    }

    [Fact]
    public void Variations_count_as_one_phrase()
    {
        var lesson = Guid.NewGuid();
        var phrases = Phrases(5).Concat([
            new(Guid.NewGuid(), lesson, "We're ready.", "Estamos prontos.", true, "g1"),
            new(Guid.NewGuid(), lesson, "We are ready.", "Estamos prontos.", true, "g1")]).ToList();

        QuizBuilder.CountQuestions(phrases).Should().Be(6);
        QuizBuilder.Build(phrases, None, None, true, new Random(5)).Should().HaveCount(6);
    }

    [Fact]
    public void Single_words_are_only_for_choosing()
    {
        var words = Enumerable.Range(0, 10).Select(i => new QuizPhrase(Guid.NewGuid(), Guid.NewGuid(), $"Robot{i}", $"Robô {i}", true, null)).ToList();
        QuizBuilder.Build(words, None, None, true, new Random(6)).Should().HaveCount(10).And.OnlyContain(q => q.Kind == QuizQuestionKind.Listen);
    }

    [Fact]
    public void Too_few_phrases_make_no_quiz()
    {
        QuizBuilder.CountQuestions(Phrases(5)).Should().Be(0);
        QuizBuilder.Build(Phrases(5), None, None, true, new Random(7)).Should().BeEmpty();
    }
}
