using FluentFlow.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FluentFlow.Api.Controllers;

/// <summary>
/// Mídia privada dos cursos. Anónimo porque &lt;video&gt; e &lt;audio&gt; não enviam o JWT:
/// quem autoriza é a assinatura do link, gerada por <see cref="IMediaUrlSigner"/>.
/// </summary>
[AllowAnonymous]
[ApiController]
[Route("media")]
public class MediaController(IMediaUrlSigner signer, IMediaFileResolver files) : ControllerBase
{
    /// <summary>Devolve o ficheiro, com suporte a Range (avançar no vídeo sem descarregar tudo).</summary>
    [HttpGet("{**path}")]
    [HttpHead("{**path}")]
    [HttpGet("/uploads/media/{**path}")] // áudio dos cards vindos do curso: os clientes procuram-no em /uploads
    [HttpHead("/uploads/media/{**path}")]
    public IActionResult Get(string path, [FromQuery] long exp, [FromQuery] string? sig)
    {
        // A assinatura vem primeiro: sem link válido, não se revela se o ficheiro existe
        if (!signer.IsValid(path, exp, sig))
            return StatusCode(StatusCodes.Status403Forbidden);

        var file = files.Resolve(path);
        if (file is null)
            return NotFound();

        Response.Headers.CacheControl = "private, max-age=3600";
        Response.Headers.XContentTypeOptions = "nosniff";
        return PhysicalFile(file.FullPath, file.ContentType, enableRangeProcessing: true);
    }
}
