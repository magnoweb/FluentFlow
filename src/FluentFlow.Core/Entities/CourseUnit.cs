using FluentFlow.Core.Entities.Base;

namespace FluentFlow.Core.Entities;

public class CourseUnit : BaseEntity
{
    public Guid CourseId { get; set; }

    /// <summary>Etapa do curso (wave).</summary>
    public int Wave { get; set; }

    /// <summary>Número da unidade, único no curso.</summary>
    public int Number { get; set; }

    public string Title { get; set; } = null!;

    // Navigation
    public Course Course { get; set; } = null!;
    public ICollection<CourseLesson> Lessons { get; set; } = new List<CourseLesson>();
    public ICollection<QuizAttempt> QuizAttempts { get; set; } = new List<QuizAttempt>();
}
