using FluentAssertions;
using FluentFlow.Core.Common;

namespace FluentFlow.Tests.Courses;

public class AnswerGraderTests
{
    [Theory]
    [InlineData("I'm late.", "i am late")]
    [InlineData("I'm late.", "Im late")]
    [InlineData("They aren't here.", "They're not here!")]
    [InlineData("He’s lost his hat.", "He has lost his hat")]
    [InlineData("He's tall.", "He is tall")]
    [InlineData("I'd like some tea.", "I would like some tea")]
    [InlineData("I want to (wanna) swim.", "I wanna swim")]
    [InlineData("The train leaves at three p.m.", "The train leaves at 3 pm")]
    [InlineData("She is forty-five.", "she is 45")]
    [InlineData("He's a know-it-all.", "He is a know it all")]
    [InlineData("Do me a favor.", "Do me a favour")]
    [InlineData("I can't swim.", "I cannot swim")]
    public void Accepts_other_ways_to_write_the_same(string expected, string answer)
    {
        var grade = AnswerGrader.GradeText(expected, answer);
        grade.IsCorrect.Should().BeTrue();
        grade.Accuracy.Should().Be(100);
        grade.Answer.Should().OnlyContain(w => w.Status == WordStatus.Ok);
    }

    [Theory]
    [InlineData("I can swim.", "I can't swim")]
    [InlineData("He is taller than me.", "He is taller then me")]
    [InlineData("They were at home.", "They where at home")]
    [InlineData("I want to go.", "I went to go")]
    [InlineData("She has a red bike.", "She has a bike")]
    [InlineData("She has a bike.", "She has a red bike")]
    [InlineData("She has a bike.", "")]
    [InlineData("I have to run.", "I had to run")]
    public void Rejects_changes_of_meaning(string expected, string answer) =>
        AnswerGrader.GradeText(expected, answer).IsCorrect.Should().BeFalse();

    [Theory]
    [InlineData("The neighbor paints the kitchen.", "The neighbor paints the kitchne", true)]
    [InlineData("The restaurant is closed.", "The restaraunt is closed", true)]
    [InlineData("The kitchen window is broken.", "The kitchn windwo is brokn", false)]
    public void Tolerates_one_typo_but_not_many(string expected, string answer, bool correct)
    {
        var grade = AnswerGrader.GradeText(expected, answer);
        grade.IsCorrect.Should().Be(correct);
        grade.Answer.Should().Contain(w => w.Status == WordStatus.Typo);
    }

    [Fact]
    public void Marks_the_missing_and_the_wrong_word()
    {
        var grade = AnswerGrader.GradeText("Open the big door, please.", "Open the window please");

        grade.Expected.Select(w => w.Text).Should().Equal("Open ", "the ", "big ", "door, ", "please.");
        grade.Expected.Where(w => w.Status == WordStatus.Wrong).Select(w => w.Text).Should().Equal("big ", "door, ");
        grade.Answer.Where(w => w.Status == WordStatus.Wrong).Select(w => w.Text).Should().Equal("window ");
        grade.Accuracy.Should().Be(60);
    }

    [Theory]
    [InlineData("Could you open the window for me?", "Could you open the windows for me", true)]
    [InlineData("Could you open the window for me?", "Could you open window for me", true)]
    [InlineData("Could you open the window for me?", "Good morning everyone", false)]
    [InlineData("Hang on!", "Hang up", false)]
    [InlineData("I can't find the blue folder anywhere today", "I can find the blue folder anywhere today", false)]
    public void Speech_only_needs_to_be_understood(string expected, string heard, bool correct) =>
        AnswerGrader.GradeSpeech(expected, heard).IsCorrect.Should().Be(correct);

    [Theory]
    [InlineData("[BLANK_AUDIO]")]
    [InlineData("(silence)")]
    [InlineData(" ... ")]
    public void Silence_has_no_words(string transcript) => AnswerGrader.WordCount(transcript).Should().Be(0);
}
