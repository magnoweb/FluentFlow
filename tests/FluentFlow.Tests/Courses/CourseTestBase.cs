using System.Security.Cryptography;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Interfaces;
using FluentFlow.Infrastructure.Data;
using FluentFlow.Infrastructure.Services;
using FluentFlow.Infrastructure.Services.Courses;
using FluentFlow.Infrastructure.Services.Media;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace FluentFlow.Tests.Courses;

/// <summary>Base de dados em memória e pasta de mídia temporária. As frases são inventadas.</summary>
public abstract class CourseTestBase : IDisposable
{
    protected const string CourseId = "curso-teste";

    protected readonly Guid UserId = Guid.NewGuid();
    protected readonly string MediaRoot = Directory.CreateTempSubdirectory("ff-courses-").FullName;

    private readonly string _dbName = Guid.NewGuid().ToString();
    private readonly IMediaFileResolver _files;
    private readonly IMediaUrlSigner _signer;

    protected CourseTestBase()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["Jwt:Key"] = "chave-de-teste-com-mais-de-32-caracteres",
            ["Media:RootPath"] = MediaRoot,
        }).Build();
        _files = new MediaFileResolver(config, new TestEnvironment(MediaRoot));
        _signer = new MediaUrlSigner(config, TimeProvider.System);
    }

    /// <summary>Cada chamada usa um contexto novo, como cada pedido à API.</summary>
    protected FluentFlowDbContext NewDb() =>
        new(new DbContextOptionsBuilder<FluentFlowDbContext>().UseInMemoryDatabase(_dbName).Options);

    protected Task<CourseImportResultDto> ImportAsync(CourseManifestDto manifest, Guid? userId = null) =>
        new CourseImportService(NewDb(), _files, new FakePhonetic(), NullLogger<CourseImportService>.Instance)
            .ImportUnitAsync(manifest, userId ?? UserId);

    protected CourseService Courses() => new(NewDb(), _signer, _files, new FakePhonetic(), NullLogger<CourseService>.Instance);

    protected CourseCardService CourseCards() => new(NewDb(), new FakePhonetic());

    protected DrillService Drill() => new(NewDb(), _signer);

    protected CardService Cards() => new(NewDb(), new FakePhonetic(), _signer);

    protected bool OpensMedia(string url)
    {
        var uri = new Uri("http://x/" + url);
        var query = System.Web.HttpUtility.ParseQueryString(uri.Query);
        return _signer.IsValid(Uri.UnescapeDataString(uri.AbsolutePath["/media/".Length..]), long.Parse(query["exp"]!), query["sig"]);
    }

    private sealed class FakePhonetic : IPhoneticService
    {
        public string? Convert(string text, string language) => $"/{text}/";
    }

    protected QuizService Quiz(ISpeechToTextService? whisper = null) =>
        new(NewDb(), _signer, whisper ?? new FakeWhisper(""), new FakeConverter(), NullLogger<QuizService>.Instance);

    protected sealed class FakeWhisper(string heard) : ISpeechToTextService
    {
        public Task<string> TranscribeAsync(string audioPath, string language = "en") => Task.FromResult(heard);
    }

    private sealed class FakeConverter : IAudioConverterService
    {
        public Task<string> ConvertToWavAsync(string inputPath) => Task.FromResult(inputPath);
    }

    /// <summary>Grava o ficheiro na pasta do utilizador (como o FTP) e devolve a entrada do manifesto.</summary>
    protected T PutFile<T>(string path, string content, Guid? userId = null) where T : ManifestFileDto, new()
    {
        var bytes = System.Text.Encoding.UTF8.GetBytes(content);
        var fullPath = FullPath(path, userId);
        Directory.CreateDirectory(Path.GetDirectoryName(fullPath)!);
        File.WriteAllBytes(fullPath, bytes);
        return new T { Path = path, SizeBytes = bytes.Length, Sha256 = Convert.ToHexString(SHA256.HashData(bytes)) };
    }

    protected string FullPath(string path, Guid? userId = null) =>
        Path.Combine(MediaRoot, (userId ?? UserId).ToString(), CourseId, path);

    /// <summary>Unidade com duas aulas: um diálogo com duas frases e um treino com uma frase por rever.</summary>
    protected CourseManifestDto Manifest(int unit = 13, Guid? userId = null)
    {
        var video = PutFile<ManifestAssetDto>($"u{unit}/01/video.mp4", $"video {unit}", userId);
        video.Kind = "Video";
        video.DurationMs = 60_000;

        return new CourseManifestDto
        {
            FormatVersion = 1,
            Course = new() { Id = CourseId, Title = "Curso de teste", Language = "en", NativeLanguage = "pt" },
            Unit = new() { Wave = 2, Number = unit, Title = "Can e could" },
            Lessons =
            [
                new()
                {
                    Id = "01", Type = "Dialogue", Title = "Na loja de bicicletas", Day = 1, DurationMs = 60_000,
                    Assets = [video],
                    Phrases =
                    [
                        new() { Id = "p1", Text = "Can I borrow a pen?", Translation = "Posso pegar uma caneta?", Audio = PutFile<ManifestFileDto>($"u{unit}/01/p1.mp3", $"p1 {unit}", userId) },
                        new() { Id = "p2", Text = "Here you go.", Translation = "Aqui está." },
                    ]
                },
                new()
                {
                    Id = "02", Type = "Drill", Title = "Treino", Day = 5,
                    Phrases = [new() { Id = "p1", Text = "Could you wait outside?", Source = "Transcription" }]
                }
            ]
        };
    }

    public void Dispose()
    {
        Directory.Delete(MediaRoot, recursive: true);
        GC.SuppressFinalize(this);
    }

    private sealed class TestEnvironment(string root) : Microsoft.Extensions.Hosting.IHostEnvironment
    {
        public string EnvironmentName { get; set; } = "Test";
        public string ApplicationName { get; set; } = "FluentFlow.Tests";
        public string ContentRootPath { get; set; } = root;
        public Microsoft.Extensions.FileProviders.IFileProvider ContentRootFileProvider { get; set; } =
            new Microsoft.Extensions.FileProviders.NullFileProvider();
    }
}
