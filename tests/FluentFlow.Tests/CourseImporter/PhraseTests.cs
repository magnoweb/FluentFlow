using FluentAssertions;
using FluentFlow.CourseImporter.Pdf;
using FluentFlow.CourseImporter.Phrases;

namespace FluentFlow.Tests.CourseImporter;

// Frases inventadas: nada do conteúdo do curso entra no repositório.
public class PhraseTests
{
    private static TextBlock En(string text, double top = 0, bool numbered = true) =>
        new() { Page = 1, Text = text, Bold = true, Size = 28, Top = top, Bottom = top + 28, Numbered = numbered };

    private static TextBlock Pt(string text, double top = 40) =>
        new() { Page = 1, Text = text, Italic = true, Size = 24, Top = top, Bottom = top + 24 };

    private static PhraseMatch? Match(string name, params TextBlock[] blocks) =>
        PhraseMatcher.Match([AudioName.Parse(name)], blocks)[0];

    [Theory]
    [InlineData("GH3 - 1. The cat sleeps.mp3", 1, 0, "The cat sleeps")]
    [InlineData("Dialog10 - 04. The cat sleeps..mp3", 4, 0, "The cat sleeps.")]
    [InlineData("02_1_The_cat_sleeps.mp3", 2, 1, "The cat sleeps")]
    [InlineData("12_The_cat_sleeps_.mp3", 12, 0, "The cat sleeps")]
    [InlineData("pasta/17 The cat_s asleep.mp3", 17, 0, "The cat s asleep")]
    [InlineData("09_The_cat_sleeps_UNIT.mp3", 9, 0, "The cat sleeps")]
    [InlineData("Audio04.mp3", 4, 0, "")]
    public void AudioName_reads_every_naming_style(string file, int number, int sub, string text) =>
        AudioName.Parse(file).Should().Match<AudioName>(n => n.Number == number && n.Sub == sub && n.Text == text);

    [Fact]
    public void Match_restores_punctuation_and_takes_the_translation_below() =>
        Match("03_I_cant_find_my_hat.mp3", En("I can’t find my hat!"), Pt("Não acho o meu chapéu!"))
            .Should().Be(new PhraseMatch("I can't find my hat!", "Não acho o meu chapéu!", false));

    [Fact]
    public void Match_completes_a_name_cut_in_the_middle() =>
        Match("05_The_old_lighthouse_keepe.mp3", En("The old lighthouse keeper waves. He is happy."), Pt("O velho faroleiro acena. Ele está feliz."))!
            .Text.Should().Be("The old lighthouse keeper waves. He is happy.");

    [Fact]
    public void Match_cut_name_stops_where_the_next_audio_starts()
    {
        var blocks = new[] { En("The old lighthouse keeper waves. He is happy."), Pt("O velho faroleiro acena. Ele está feliz.") };
        var result = PhraseMatcher.Match([AudioName.Parse("05_The_old_lighthouse_keepe.mp3"), AudioName.Parse("06_He_is_happy.mp3")], blocks);
        result[0].Should().Be(new PhraseMatch("The old lighthouse keeper waves.", "O velho faroleiro acena.", false));
        result[1].Should().Be(new PhraseMatch("He is happy.", "Ele está feliz.", false));
    }

    [Fact]
    public void Match_drops_the_translation_when_sentences_do_not_line_up() =>
        Match("06_He_is_happy.mp3", En("The keeper waves. He is happy."), Pt("O faroleiro acena, feliz."))
            .Should().Be(new PhraseMatch("He is happy.", null, false));

    [Fact]
    public void Match_prefers_the_phrase_with_translation_over_the_cover_title() =>
        Match("01_Where_is_the_boat.mp3", En("WHERE IS THE BOAT?"), Pt("#13"), En("Where is the boat?", 200), Pt("Onde está o barco?", 240))!
            .Translation.Should().Be("Onde está o barco?");

    [Theory]
    [InlineData("07_I_want_to_swim.mp3")]
    [InlineData("07_I_wanna_swim.mp3")]
    public void Match_accepts_full_and_reduced_form(string name) =>
        Match(name, En("I want to (wanna) swim."), Pt("Eu quero nadar.")).Should().NotBeNull();

    [Fact]
    public void Match_flags_small_differences_as_doubtful() =>
        Match("08_We_painted_the_fense_blue.mp3", En("We painted the fence blue."), Pt("Pintámos a cerca de azul."))!
            .Doubtful.Should().BeTrue();

    [Fact]
    public void Match_ignores_audio_that_is_not_in_the_pdf() =>
        Match("09_Penguins_cannot_fly.mp3", En("We painted the fence blue."), Pt("Pintámos a cerca de azul.")).Should().BeNull();

    [Fact]
    public void SentenceStarts_ignores_abbreviations() =>
        PhraseText.SentenceStarts("Mr. Brown came at 3 p.m. He sat.").Should().HaveCount(2)
            .And.EndWith("Mr. Brown came at 3 p.m. ".Length);

    [Fact]
    public void Tidy_fixes_capitals_and_notes() =>
        PhraseText.Tidy("HOLD ON (expressão)").Should().Be("Hold on");

    [Theory]
    // O nome diz a forma; a transcrição dá os apóstrofos, a pontuação e o que falta
    [InlineData("Were hungry", "We're hungry.", "We're hungry.")]
    [InlineData("Were hungry", "We are hungry.", "We're hungry.")]
    [InlineData("We are hungry", "We're hungry.", "We are hungry.")]
    [InlineData("Is the shop open on Sund", "Is the shop open on Sundays?", "Is the shop open on Sundays?")]
    [InlineData("The green boats as slow as", "The green boat is as slow as a turtle.", "The green boat's as slow as a turtle.")]
    [InlineData("They arent here", "They are not here.", "They aren't here.")]
    public void Reconcile_combines_name_and_transcript(string name, string transcript, string expected)
    {
        var (text, agrees) = TranscriptReconciler.Reconcile(name, transcript);
        text.Should().Be(expected);
        agrees.Should().BeTrue();
    }

    [Theory]
    [InlineData("You are late", "You were late.", "You are late.")]
    [InlineData("Is she good singer", "Is she a good singer?", "Is she a good singer?")]
    [InlineData("It snows", "\"It snows.\"", "It snows.")]
    public void Reconcile_trusts_the_name_for_one_misheard_word(string name, string transcript, string expected) =>
        TranscriptReconciler.Reconcile(name, transcript).Text.Should().Be(expected);

    [Theory]
    [InlineData("Were late", "We are late", "We're late")]
    [InlineData("The green boats as slow as a t", "The green boat is as slow as", "The green boat's as slow as a t")]
    [InlineData("Were late", "They are early", "Were late")]
    public void RestoreApostrophes_uses_the_full_form_next_to_it(string name, string sibling, string expected) =>
        TranscriptReconciler.RestoreApostrophes(name, [sibling]).Should().Be(expected);

    [Fact]
    public void Reconcile_reports_disagreement() =>
        TranscriptReconciler.Reconcile("The dog barks", "Thank you.").Agrees.Should().BeFalse();

    [Fact]
    public void VariationKey_joins_contracted_and_full_forms() =>
        new[] { "They're not here.", "They aren't here.", "They are not here." }
            .Select(TranscriptReconciler.VariationKey).Distinct().Should().ContainSingle();
}
