using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;

namespace FluentFlow.Core.Interfaces;

/// <summary>Treino rápido: dizer a frase antes de o tempo acabar. Quem avalia é o próprio aluno.</summary>
public interface IDrillService
{
    /// <summary>Próxima ronda da unidade, ou só de uma das suas aulas. Primeiro o que falhou da última vez.</summary>
    Task<Result<DrillRoundDto>> GetRoundAsync(Guid unitId, Guid? lessonId, Guid userId);

    Task<Result> RecordAsync(Guid phraseId, RecordDrillDto dto, Guid userId);
}
