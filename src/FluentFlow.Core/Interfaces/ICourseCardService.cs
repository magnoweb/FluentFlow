using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;

namespace FluentFlow.Core.Interfaces;

/// <summary>Leva frases do curso para o deck de revisão do curso.</summary>
public interface ICourseCardService
{
    /// <summary>
    /// Cria um card por frase, pela ordem das aulas. O deck é criado na primeira vez.
    /// Frases por rever, ou que já estão no deck, são contadas mas não dão erro.
    /// </summary>
    Task<Result<AddPhrasesResultDto>> AddAsync(Guid courseId, AddPhrasesDto dto, Guid userId);
}
