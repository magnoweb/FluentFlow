using FluentFlow.Core.Entities.Base;

namespace FluentFlow.Core.Entities;

/// <summary>Uma realização do quiz de uma unidade. As perguntas são sorteadas ao começar.</summary>
public class QuizAttempt : BaseEntity
{
    public Guid UserId { get; set; }
    public Guid UnitId { get; set; }

    /// <summary>Null enquanto está a meio.</summary>
    public DateTime? CompletedAt { get; set; }

    /// <summary>Percentagem de respostas certas (0–100).</summary>
    public int Score { get; set; }

    // Navigation
    public CourseUnit Unit { get; set; } = null!;
    public ICollection<QuizQuestion> Questions { get; set; } = new List<QuizQuestion>();
}
