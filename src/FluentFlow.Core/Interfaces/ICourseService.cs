using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;

namespace FluentFlow.Core.Interfaces;

/// <summary>Leitura e progresso dos cursos do utilizador.</summary>
public interface ICourseService
{
    Task<IReadOnlyList<CourseListItemDto>> GetCoursesAsync(Guid userId);

    Task<Result<CourseMapDto>> GetMapAsync(Guid courseId, Guid userId);

    /// <summary>Aula com frases e links temporários para a mídia.</summary>
    Task<Result<LessonDetailDto>> GetLessonAsync(Guid lessonId, Guid userId);

    Task<Result<LessonProgressDto>> UpdateProgressAsync(Guid lessonId, UpdateLessonProgressDto dto, Guid userId);

    /// <summary>Corrige uma frase e dá-a como revista (se tiver tradução).</summary>
    Task<Result<LessonPhraseDto>> UpdatePhraseAsync(Guid phraseId, UpdateLessonPhraseDto dto, Guid userId);

    /// <summary>Elimina o curso e o progresso. Os cards já criados ficam. Os ficheiros só saem com deleteFiles.</summary>
    Task<Result> DeleteAsync(Guid courseId, bool deleteFiles, Guid userId);
}
