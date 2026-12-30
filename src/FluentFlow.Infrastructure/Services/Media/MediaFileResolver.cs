using FluentFlow.Core.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Hosting;

namespace FluentFlow.Infrastructure.Services.Media;

/// <summary>
/// Mídia privada em App_Data/Courses. Fica fora de App_Data/Uploads, que é servida sem autenticação.
/// Opcional: Media:RootPath (caminho absoluto, ou relativo à pasta da API).
/// </summary>
public class MediaFileResolver(IConfiguration config, IHostEnvironment environment) : IMediaFileResolver
{
    private static readonly Dictionary<string, string> ContentTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        [".mp4"] = "video/mp4",
        [".mp3"] = "audio/mpeg",
        [".pdf"] = "application/pdf",
    };

    private readonly string _root = Path.TrimEndingDirectorySeparator(Path.GetFullPath(Path.Combine(
        environment.ContentRootPath,
        config["Media:RootPath"] is { Length: > 0 } configured ? configured : Path.Combine("App_Data", "Courses"))));

    public MediaFile? Resolve(string path)
    {
        if (ToFullPath(path) is not { } fullPath || !ContentTypes.TryGetValue(Path.GetExtension(path), out var contentType))
            return null;

        return File.Exists(fullPath) ? new MediaFile(fullPath, contentType) : null;
    }

    public void DeleteFolder(string path)
    {
        if (ToFullPath(path) is { } fullPath && Directory.Exists(fullPath))
            Directory.Delete(fullPath, recursive: true);
    }

    /// <summary>Caminho no disco, ou null se sair da pasta de mídia (a própria raiz também não serve).</summary>
    private string? ToFullPath(string path)
    {
        // ':' cobre letras de unidade e alternate data streams do Windows
        if (string.IsNullOrWhiteSpace(path) || path.IndexOfAny(['\\', ':', '\0']) >= 0)
            return null;

        var fullPath = Path.TrimEndingDirectorySeparator(Path.GetFullPath(Path.Combine(_root, path)));
        return fullPath.StartsWith(_root + Path.DirectorySeparatorChar, StringComparison.Ordinal) ? fullPath : null;
    }
}
