using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;

namespace FluentFlow.Core.Interfaces;

/// <summary>Quiz de fim de unidade, montado com as frases revistas da unidade.</summary>
public interface IQuizService
{
    Task<Result<QuizOverviewDto>> GetOverviewAsync(Guid unitId, Guid userId);

    /// <summary>Começa um quiz ou retoma o que ficou a meio nas últimas 24 horas.</summary>
    Task<Result<QuizAttemptDto>> StartAsync(Guid unitId, StartQuizDto dto, Guid userId);

    Task<Result<QuizAttemptDto>> GetAttemptAsync(Guid attemptId, Guid userId);

    Task<Result<QuizResultDto>> AnswerAsync(Guid questionId, string? answer, Guid userId);

    /// <summary>Transcreve a gravação e corrige. Pode repetir-se: conta a melhor tentativa.</summary>
    Task<Result<QuizResultDto>> AnswerSpeechAsync(Guid questionId, AnswerQuizSpeechDto dto, Guid userId);

    /// <summary>"A minha resposta também está certa": uma tradução pode ter mais do que uma versão.</summary>
    Task<Result<QuizResultDto>> AcceptAsync(Guid questionId, Guid userId);

    /// <summary>Fecha o quiz e calcula a nota. Exige todas as perguntas respondidas ou saltadas.</summary>
    Task<Result<QuizAttemptDto>> FinishAsync(Guid attemptId, Guid userId);
}
