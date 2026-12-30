namespace FluentFlow.Core.Interfaces;

/// <summary>
/// Links temporários para a mídia privada (vídeos, áudios e PDFs dos cursos).
/// As tags &lt;video&gt; e &lt;audio&gt; não enviam o header Authorization, por isso a permissão vai no próprio link.
/// Quem gera o link é responsável por confirmar antes que o ficheiro pertence ao utilizador.
/// </summary>
public interface IMediaUrlSigner
{
    /// <summary>Link relativo à API, ex.: "media/courses/{userId}/u13/aula-01.mp4?exp=…&amp;sig=…".</summary>
    string CreateUrl(string path);

    /// <summary>true se a assinatura corresponde ao caminho e o link ainda não expirou.</summary>
    bool IsValid(string path, long expiresAtUnix, string? signature);
}
