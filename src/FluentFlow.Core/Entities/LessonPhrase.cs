using FluentFlow.Core.Entities.Base;
using FluentFlow.Core.Enums;

namespace FluentFlow.Core.Entities;

/// <summary>Frase de uma aula: texto, tradução e áudio curto.</summary>
public class LessonPhrase : BaseEntity
{
    public Guid LessonId { get; set; }

    /// <summary>Id da frase no importador. Único na aula: reimportar mantém o card associado.</summary>
    public string ExternalId { get; set; } = null!;

    public int SortOrder { get; set; }
    public string Text { get; set; } = null!;
    public string? Translation { get; set; }

    /// <summary>Caminho relativo a App_Data/Courses.</summary>
    public string? AudioPath { get; set; }

    /// <summary>Agrupa variações da mesma frase (ex.: forma completa e contraída).</summary>
    public string? GroupKey { get; set; }

    public PhraseSource Source { get; set; }

    /// <summary>Texto ou tradução por confirmar: a frase não pode ir para o deck.</summary>
    public bool NeedsReview { get; set; }

    /// <summary>Corrigida à mão: reimportar não substitui o texto nem a tradução.</summary>
    public bool IsEdited { get; set; }

    // Navigation
    public CourseLesson Lesson { get; set; } = null!;
}
