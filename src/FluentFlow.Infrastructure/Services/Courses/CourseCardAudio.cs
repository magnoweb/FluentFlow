using FluentFlow.Core.Interfaces;

namespace FluentFlow.Infrastructure.Services.Courses;

/// <summary>
/// Áudio de um card que vem do curso. Na base de dados fica "media/{caminho}"; o cliente recebe um link
/// assinado, porque o ficheiro é privado. A Web e o telemóvel pedem-no em /uploads/media/…, como os outros áudios.
/// </summary>
internal static class CourseCardAudio
{
    public const string Prefix = "media/";

    public static bool IsPrivate(string? audioPath) => audioPath?.StartsWith(Prefix, StringComparison.OrdinalIgnoreCase) == true;

    public static string? FromPhrase(string? phraseAudioPath) => phraseAudioPath is null ? null : Prefix + phraseAudioPath;

    public static string? ToClient(string? audioPath, IMediaUrlSigner signer) =>
        IsPrivate(audioPath) ? signer.CreateUrl(audioPath![Prefix.Length..]) : audioPath;
}
