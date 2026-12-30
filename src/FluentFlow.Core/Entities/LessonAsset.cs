using FluentFlow.Core.Entities.Base;
using FluentFlow.Core.Enums;

namespace FluentFlow.Core.Entities;

/// <summary>Ficheiro de uma aula (vídeo, áudio ou PDF), guardado em App_Data/Courses.</summary>
public class LessonAsset : BaseEntity
{
    public Guid LessonId { get; set; }
    public LessonAssetKind Kind { get; set; }

    /// <summary>Caminho relativo a App_Data/Courses, ex.: "{userId}/ingles-intensivo/u13/01/video.mp4".</summary>
    public string StoragePath { get; set; } = null!;

    /// <summary>SHA-256 em hexadecimal minúsculo.</summary>
    public string Sha256 { get; set; } = null!;

    public long SizeBytes { get; set; }
    public int DurationMs { get; set; }
    public int SortOrder { get; set; }

    // Navigation
    public CourseLesson Lesson { get; set; } = null!;
}
