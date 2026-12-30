using FluentFlow.Api.Extensions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FluentFlow.Api.Controllers;

[Authorize]
[ApiController]
[Route("api/courses")]
public class CoursesController(ICourseService courses, ICourseCardService cards, ICourseImportService importer) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> GetCourses() =>
        Ok(await courses.GetCoursesAsync(User.GetUserId()));

    /// <summary>Mapa do curso: unidades, aulas e progresso.</summary>
    [HttpGet("{id:guid}")]
    public async Task<IActionResult> GetMap(Guid id) =>
        (await courses.GetMapAsync(id, User.GetUserId())).ToActionResult();

    /// <summary>Aula com frases e links temporários para os vídeos, áudios e PDFs.</summary>
    [HttpGet("lessons/{id:guid}")]
    public async Task<IActionResult> GetLesson(Guid id) =>
        (await courses.GetLessonAsync(id, User.GetUserId())).ToActionResult();

    /// <summary>Grava a posição, a conclusão e as notas. Os campos omitidos ficam como estão.</summary>
    [HttpPut("lessons/{id:guid}/progress")]
    public async Task<IActionResult> UpdateProgress(Guid id, [FromBody] UpdateLessonProgressDto dto)
    {
        var result = await courses.UpdateProgressAsync(id, dto, User.GetUserId());
        return result.IsSuccess ? Ok(result.Value) : BadRequest(new { error = result.Error });
    }

    /// <summary>Corrige o texto ou a tradução de uma frase.</summary>
    [HttpPatch("phrases/{id:guid}")]
    public async Task<IActionResult> UpdatePhrase(Guid id, [FromBody] UpdateLessonPhraseDto dto)
    {
        var result = await courses.UpdatePhraseAsync(id, dto, User.GetUserId());
        return result.IsSuccess ? Ok(result.Value) : BadRequest(new { error = result.Error });
    }

    /// <summary>Põe frases no deck do curso, que é criado na primeira vez.</summary>
    [HttpPost("{id:guid}/cards")]
    public async Task<IActionResult> AddCards(Guid id, [FromBody] AddPhrasesDto dto)
    {
        var result = await cards.AddAsync(id, dto, User.GetUserId());
        return result.IsSuccess ? Ok(result.Value) : BadRequest(new { error = result.Error });
    }

    /// <summary>Elimina o curso. Os ficheiros enviados por FTP só são apagados com deleteFiles=true.</summary>
    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id, [FromQuery] bool deleteFiles = false)
    {
        var result = await courses.DeleteAsync(id, deleteFiles, User.GetUserId());
        return result.IsSuccess ? NoContent() : NotFound(new { error = result.Error });
    }

    /// <summary>Pasta, dentro de App_Data/Courses, para onde enviar os ficheiros por FTP.</summary>
    [HttpGet("upload-folder")]
    public IActionResult GetUploadFolder() =>
        Ok(new CourseUploadFolderDto(importer.GetUploadFolder(User.GetUserId())));

    /// <summary>
    /// Importa (ou actualiza) uma unidade a partir do course.json, com os ficheiros já no servidor.
    /// Devolve 422 com a lista de problemas se algo não bater certo; nesse caso nada é gravado.
    /// </summary>
    [HttpPost("import")]
    public async Task<IActionResult> Import([FromBody] CourseManifestDto manifest, CancellationToken ct)
    {
        var result = await importer.ImportUnitAsync(manifest, User.GetUserId(), ct);
        return result.Imported ? Ok(result) : UnprocessableEntity(result);
    }
}
