using FluentFlow.Core.Entities.Base;

namespace FluentFlow.Core.Entities;

/// <summary>Progresso de um utilizador numa aula.</summary>
public class LessonProgress : BaseEntity
{
    public Guid UserId { get; set; }
    public Guid LessonId { get; set; }

    /// <summary>Última posição do vídeo, em ms.</summary>
    public int PositionMs { get; set; }

    public bool IsCompleted { get; set; }
    public DateTime? CompletedAt { get; set; }
    public string? Notes { get; set; }
    public DateTime LastAccessedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public CourseLesson Lesson { get; set; } = null!;
}
