using FluentAssertions;
using FluentFlow.Infrastructure.Services.Media;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.FileProviders;
using Microsoft.Extensions.Hosting;

namespace FluentFlow.Tests.Media;

public sealed class MediaFileResolverTests : IDisposable
{
    private readonly string _contentRoot = Directory.CreateTempSubdirectory("ff-media-").FullName;
    private readonly MediaFileResolver _sut;

    public MediaFileResolverTests()
    {
        Write("App_Data/Courses/u13/aula.mp4");
        Write("App_Data/Courses/u13/notas.txt");
        Write("App_Data/Uploads/fora.mp3");
        Write("App_Data/Courses-old/fora.mp3");
        _sut = new MediaFileResolver(new ConfigurationBuilder().Build(), new FakeEnvironment(_contentRoot));
    }

    [Fact]
    public void ExistingMedia_IsResolved()
    {
        var file = _sut.Resolve("u13/aula.mp4");
        file.Should().NotBeNull();
        file!.ContentType.Should().Be("video/mp4");
        File.Exists(file.FullPath).Should().BeTrue();
    }

    [Theory]
    [InlineData("")]
    [InlineData("u13/nao-existe.mp4")]
    [InlineData("u13/notas.txt")]              // extensão não permitida
    [InlineData("../Uploads/fora.mp3")]        // sai da pasta de mídia
    [InlineData("../Courses-old/fora.mp3")]    // pasta com o mesmo prefixo
    [InlineData("..\\Uploads\\fora.mp3")]
    [InlineData("C:/Windows/fora.mp3")]
    [InlineData("u13/aula.mp4:oculto.mp3")]
    public void InvalidPath_ReturnsNull(string path)
    {
        _sut.Resolve(path).Should().BeNull();
    }

    [Fact]
    public void AbsolutePath_ReturnsNull()
    {
        var outside = Path.Combine(_contentRoot, "App_Data", "Uploads", "fora.mp3").Replace('\\', '/');
        _sut.Resolve(outside).Should().BeNull();
    }

    public void Dispose() => Directory.Delete(_contentRoot, recursive: true);

    private void Write(string relativePath)
    {
        var path = Path.Combine(_contentRoot, relativePath);
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        File.WriteAllText(path, "x");
    }

    private sealed class FakeEnvironment(string contentRoot) : IHostEnvironment
    {
        public string EnvironmentName { get; set; } = "Test";
        public string ApplicationName { get; set; } = "FluentFlow.Tests";
        public string ContentRootPath { get; set; } = contentRoot;
        public IFileProvider ContentRootFileProvider { get; set; } = new NullFileProvider();
    }
}
