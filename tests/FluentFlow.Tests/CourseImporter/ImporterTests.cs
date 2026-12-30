using System.IO.Compression;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using FluentAssertions;
using FluentFlow.Core.Enums;
using FluentFlow.CourseImporter.Models;
using FluentFlow.CourseImporter.Services;

namespace FluentFlow.Tests.CourseImporter;

public sealed class ImporterTests : IDisposable
{
    private readonly string _root = Directory.CreateTempSubdirectory("ff-importer-").FullName;
    private string Source => Path.Combine(_root, "curso");
    private string Output => Path.Combine(_root, "saida");
    private string CorrectionsFolder => Path.Combine(_root, "revisoes");

    public void Dispose() => Directory.Delete(_root, recursive: true);

    private CourseConfig Course(params LessonConfig[] lessons) => new()
    {
        Id = "curso-teste", Title = "Curso de teste", SourceDirectory = Source, Ignore = ["*lixo*"],
        Units = [new() { Wave = 1, Number = 1, Title = "Unidade", Folder = "Unit 01", Lessons = [.. lessons] }]
    };

    private string Lesson(string folder, params string[] files)
    {
        var path = Directory.CreateDirectory(Path.Combine(Source, "Unit 01", folder)).FullName;
        foreach (var file in files) File.WriteAllText(Path.Combine(path, file), file);
        return path;
    }

    private JsonCache Cache(string name) => new(Path.Combine(_root, "cache", name));

    private sealed class FakeHttp(Func<HttpRequestMessage, HttpResponseMessage> answer) : HttpMessageHandler
    {
        public int Calls { get; private set; }

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
        {
            Calls++;
            return Task.FromResult(answer(request));
        }
    }

    private static HttpResponseMessage Json(string json, HttpStatusCode status = HttpStatusCode.OK) =>
        new(status) { Content = new StringContent(json, Encoding.UTF8, "application/json") };

    // ── Classificação ─────────────────────────────────────────────

    [Fact]
    public void Scan_classifies_files_and_reports_the_rest()
    {
        Lesson("01 - At the bakery", "At the bakery.mp4", "X_dialogo_audio_1x.mp3", "X_dialogo_audio_3x.mp3", "X_audio_aula.mp3",
            "X_Walk_n_Talk.mp3", "X_PDF.pdf", "X_audio_frases.zip", "lixo.mp4", "estranho.mp3");
        var course = Course(new LessonConfig { Number = 1, Type = "Dialogue", Title = "At the bakery" });

        var lesson = CourseScanner.Scan(course, course.Units[0]).Single();

        lesson.Assets.Select(a => a.Kind).Should().BeEquivalentTo(
            [LessonAssetKind.Video, LessonAssetKind.DialogueOnce, LessonAssetKind.DialogueThreeTimes, LessonAssetKind.LessonAudio,
                LessonAssetKind.WalkAndTalk, LessonAssetKind.Pdf]);
        lesson.PhraseZips.Should().ContainSingle();
        lesson.Notes.Should().BeEquivalentTo("ignorado: lixo.mp4", "não reconhecido, fica de fora: estranho.mp3");
    }

    [Fact]
    public void Scan_uses_the_schedule_pdf_only_when_the_lesson_has_no_other()
    {
        Lesson("01 - A", "Cronograma_01.pdf", "tabela_complementar.pdf");
        Lesson("02 - B", "Cronograma_01.pdf", "B_PDF.pdf");
        var course = Course(new LessonConfig { Number = 1, Type = "Grammar", Title = "A" }, new LessonConfig { Number = 2, Type = "Grammar", Title = "B" });

        var lessons = CourseScanner.Scan(course, course.Units[0]);

        lessons[0].Assets.Select(a => Path.GetFileName(a.File)).Should().Equal("Cronograma_01.pdf", "tabela_complementar.pdf");
        lessons[1].Assets.Select(a => Path.GetFileName(a.File)).Should().Equal("B_PDF.pdf");
    }

    [Theory]
    [InlineData("ftyp,moov,mdat", false)]
    [InlineData("ftyp,moov,moof,mdat", true)]
    [InlineData("ftyp,mdat,moov", true)]
    [InlineData("", false)]
    public void NeedsIndex_detects_videos_that_cannot_be_seeked(string boxes, bool expected)
    {
        var file = Path.Combine(_root, "v.mp4");
        File.WriteAllBytes(file, [.. boxes.Split(',', StringSplitOptions.RemoveEmptyEntries)
            .SelectMany(b => new byte[] { 0, 0, 0, 12 }.Concat(Encoding.ASCII.GetBytes(b)).Concat(new byte[4]))]);
        MediaTools.NeedsIndex(file).Should().Be(expected);
    }

    // ── Geração ───────────────────────────────────────────────────

    [Fact]
    public async Task Build_groups_variations_respects_corrections_and_removes_leftovers()
    {
        var folder = Lesson("01 - Drill");
        var transcriptions = Cache("t.json");
        using (var zip = ZipFile.Open(Path.Combine(folder, "frases.zip"), ZipArchiveMode.Create))
            foreach (var (name, heard) in new[] { ("02_The_owl_is_awake", "The owl is awake."), ("01_We_are_hungry", "We're hungry."), ("01_Were_hungry", "We're hungry.") })
            {
                var bytes = Encoding.UTF8.GetBytes(name);
                await using (var entry = zip.CreateEntry($"set/{name}.mp3").Open()) entry.Write(bytes);
                transcriptions.Set(Convert.ToHexStringLower(SHA256.HashData(bytes)), heard);
            }
        var leftover = Path.Combine(Output, "curso-teste", "u01", "01", "antigo.mp3");
        Directory.CreateDirectory(Path.GetDirectoryName(leftover)!);
        File.WriteAllText(leftover, "x");

        var course = Course(new LessonConfig { Number = 1, Type = "Drill", Title = "Drill" });
        var http = new FakeHttp(_ => Json("""{"responseStatus":200,"responseData":{"translatedText":"Estamos com fome."}}"""));
        new Corrections(CorrectionsFolder, 1).Save("u01-01", "02-the-owl-is-awake", new() { Text = "The owl is awake!", Translation = "A coruja está acordada!" });
        var builder = new UnitBuilder(course, new MediaTools("", Cache("h.json"), Cache("d.json")), new Corrections(CorrectionsFolder, 1), null,
            transcriptions, Cache("v.json"), new PhraseTranslator(new HttpClient(http), Cache("mt.json"), "", "en", "pt"), Output, Path.Combine(_root, "tmp"), _ => { });

        var (manifest, report) = await builder.BuildAsync(course.Units[0], new BuildOptions(false, false, true), default);

        var phrases = manifest.Lessons.Single().Phrases;
        phrases.Select(p => p.Text).Should().Equal("We are hungry.", "We're hungry.", "The owl is awake!");
        phrases.Select(p => p.NeedsReview).Should().Equal(true, true, false);
        phrases[0].Group.Should().NotBeNull().And.Be(phrases[1].Group);
        phrases[2].Group.Should().BeNull();
        phrases[1].Translation.Should().Be("Estamos com fome.");
        http.Calls.Should().Be(1, "as variações partilham a tradução");
        report.NeedsReview.Should().Be(2);
        File.Exists(leftover).Should().BeFalse();
        File.Exists(Path.Combine(Output, "curso-teste", "u01", "01", "frases", "01-we-are-hungry.mp3")).Should().BeTrue();
    }

    [Fact]
    public void Review_saves_each_answer_and_quits_on_q()
    {
        var manifest = new Core.DTOs.CourseManifestDto
        {
            Lessons = [new() { Id = "u01-01", Title = "Aula", Phrases =
            [
                new() { Id = "a", Text = "The owl is awake.", Translation = "O mocho", NeedsReview = true },
                new() { Id = "b", Text = "It rains.", NeedsReview = true },
                new() { Id = "c", Text = "Fine.", Translation = "Bem.", NeedsReview = false }
            ] }]
        };
        var output = new StringWriter();
        var session = new ReviewSession(new Corrections(CorrectionsFolder, 1), Output, new StringReader("t\nA coruja está acordada.\n\nq\n"), output);

        session.Run(manifest).Should().Be(1);

        var saved = new Corrections(CorrectionsFolder, 1);
        saved.Find("u01-01", "a")!.Translation.Should().Be("A coruja está acordada.");
        saved.Find("u01-01", "b").Should().BeNull();
    }

    // ── Rede ──────────────────────────────────────────────────────

    [Fact]
    public async Task Translator_stops_at_the_quota_and_never_stores_the_warning()
    {
        var http = new FakeHttp(_ => Json("""{"responseStatus":"429","responseData":{"translatedText":"MYMEMORY WARNING: YOU USED ALL AVAILABLE FREE TRANSLATIONS"}}"""));
        var translator = new PhraseTranslator(new HttpClient(http), Cache("mt.json"), "", "en", "pt");

        (await translator.TranslateAsync("It rains.", default)).Should().BeNull();
        (await translator.TranslateAsync("It snows.", default)).Should().BeNull();

        translator.Stopped.Should().BeTrue();
        http.Calls.Should().Be(1);
    }

    [Fact]
    public async Task Push_lists_the_missing_files()
    {
        var http = new FakeHttp(r => r.RequestUri!.AbsolutePath.EndsWith("upload-folder")
            ? Json("""{"folder":"utilizador"}""")
            : Json("""{"courseId":null,"unitId":null,"lessons":0,"phrases":0,"phrasesToReview":0,"errors":[],"fileProblems":[{"path":"u01/01/video.mp4","problem":"Missing"}]}""", HttpStatusCode.UnprocessableEntity));
        var lines = new List<string>();
        var pusher = new CoursePusher(new HttpClient(http) { BaseAddress = new Uri("https://localhost/") }, lines.Add);
        var manifest = new Core.DTOs.CourseManifestDto { Course = new() { Id = "curso-teste" }, Unit = new() { Number = 1 } };

        (await pusher.PushAsync(manifest, Output, null, default)).Should().BeFalse();

        lines.Should().Contain(l => l.Contains("App_Data/Courses/utilizador/curso-teste/u01"));
        lines.Should().Contain(l => l.Contains("u01/01/video.mp4"));
    }

    [Theory]
    [InlineData("../outro")]
    [InlineData("C:\\\\x")]
    public async Task Push_rejects_an_unsafe_folder(string folder)
    {
        var http = new FakeHttp(_ => Json($$"""{"folder":"{{folder}}"}"""));
        var pusher = new CoursePusher(new HttpClient(http) { BaseAddress = new Uri("https://localhost/") }, _ => { });
        var manifest = new Core.DTOs.CourseManifestDto { Course = new() { Id = "c" }, Unit = new() { Number = 1 } };

        await pusher.Invoking(p => p.PushAsync(manifest, Output, null, default)).Should().ThrowAsync<ImporterException>();
    }
}
