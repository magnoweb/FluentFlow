using FluentFlow.Api.Extensions;
using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FluentFlow.Api.Controllers;

[Authorize]
[ApiController]
[Route("api/courses")]
public class QuizController(IQuizService quiz) : ControllerBase
{
    /// <summary>Histórico e estado do quiz de uma unidade.</summary>
    [HttpGet("units/{unitId:guid}/quiz")]
    public async Task<IActionResult> GetOverview(Guid unitId) =>
        (await quiz.GetOverviewAsync(unitId, User.GetUserId())).ToActionResult();

    /// <summary>Começa um quiz, ou retoma o que ficou a meio.</summary>
    [HttpPost("units/{unitId:guid}/quiz")]
    public async Task<IActionResult> Start(Guid unitId, [FromBody] StartQuizDto dto) =>
        OkOrBadRequest(await quiz.StartAsync(unitId, dto, User.GetUserId()));

    [HttpGet("quiz/{attemptId:guid}")]
    public async Task<IActionResult> GetAttempt(Guid attemptId) =>
        (await quiz.GetAttemptAsync(attemptId, User.GetUserId())).ToActionResult();

    /// <summary>Responde por escrito ou por escolha. Sem texto, salta a pergunta.</summary>
    [HttpPost("quiz/questions/{questionId:guid}/answer")]
    public async Task<IActionResult> Answer(Guid questionId, [FromBody] AnswerQuizDto dto) =>
        OkOrBadRequest(await quiz.AnswerAsync(questionId, dto.Answer, User.GetUserId()));

    /// <summary>Responde com uma gravação.</summary>
    [HttpPost("quiz/questions/{questionId:guid}/speech")]
    public async Task<IActionResult> AnswerSpeech(Guid questionId, [FromBody] AnswerQuizSpeechDto dto) =>
        OkOrBadRequest(await quiz.AnswerSpeechAsync(questionId, dto, User.GetUserId()));

    /// <summary>Dá a própria resposta como certa.</summary>
    [HttpPost("quiz/questions/{questionId:guid}/accept")]
    public async Task<IActionResult> Accept(Guid questionId) =>
        OkOrBadRequest(await quiz.AcceptAsync(questionId, User.GetUserId()));

    [HttpPost("quiz/{attemptId:guid}/finish")]
    public async Task<IActionResult> Finish(Guid attemptId) =>
        OkOrBadRequest(await quiz.FinishAsync(attemptId, User.GetUserId()));

    private IActionResult OkOrBadRequest<T>(Result<T> result) =>
        result.IsSuccess ? Ok(result.Value) : BadRequest(new { error = result.Error });
}
