using FluentFlow.Api.Extensions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FluentFlow.Api.Controllers;

[Authorize]
[ApiController]
[Route("api/courses")]
public class DrillController(IDrillService drill) : ControllerBase
{
    /// <summary>Próxima ronda do treino rápido da unidade, ou só de uma aula.</summary>
    [HttpGet("units/{unitId:guid}/drill")]
    public async Task<IActionResult> GetRound(Guid unitId, [FromQuery] Guid? lessonId = null) =>
        (await drill.GetRoundAsync(unitId, lessonId, User.GetUserId())).ToActionResult();

    /// <summary>Regista se a frase saiu a tempo.</summary>
    [HttpPost("phrases/{phraseId:guid}/drill")]
    public async Task<IActionResult> Record(Guid phraseId, [FromBody] RecordDrillDto dto)
    {
        var result = await drill.RecordAsync(phraseId, dto, User.GetUserId());
        return result.IsSuccess ? NoContent() : NotFound(new { error = result.Error });
    }
}
