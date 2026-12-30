using FluentFlow.Core.Entities.Base;
using FluentFlow.Core.Enums;

namespace FluentFlow.Core.Entities;

public class CourseLesson : BaseEntity
{
    public Guid UnitId { get; set; }

    /// <summary>Id da aula no importador (ex.: "u13-01"). Único na unidade: reimportar mantém o progresso.</summary>
    public string ExternalId { get; set; } = null!;

    public LessonType Type { get; set; }
    public string Title { get; set; } = null!;

    /// <summary>Dia da jornada da unidade (1 a 7).</summary>
    public int Day { get; set; }

    public int SortOrder { get; set; }

    /// <summary>Duração do vídeo ou áudio principal (0 se não houver).</summary>
    public int DurationMs { get; set; }

    // Navigation
    public CourseUnit Unit { get; set; } = null!;
    public ICollection<LessonAsset> Assets { get; set; } = new List<LessonAsset>();
    public ICollection<LessonPhrase> Phrases { get; set; } = new List<LessonPhrase>();
    public ICollection<LessonProgress> Progress { get; set; } = new List<LessonProgress>();
}
