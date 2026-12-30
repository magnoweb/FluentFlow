using FluentFlow.Core.Entities.Base;

namespace FluentFlow.Core.Entities;

/// <summary>Tentativa de uma frase no treino rápido (com cronómetro).</summary>
public class DrillAttempt : BaseEntity
{
    public Guid UserId { get; set; }
    public Guid PhraseId { get; set; }

    /// <summary>true se a frase saiu antes de o tempo acabar.</summary>
    public bool WasOnTime { get; set; }

    // Navigation
    public LessonPhrase Phrase { get; set; } = null!;
}
