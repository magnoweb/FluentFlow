namespace FluentFlow.Core.DTOs;

public record CourseListItemDto(
    Guid Id,
    string Title,
    string Language,
    string NativeLanguage,
    int TotalUnits,
    int TotalLessons,
    int CompletedLessons
);

/// <summary>Mapa do curso: unidades e aulas, com o progresso.</summary>
public record CourseMapDto(
    Guid Id,
    string Title,
    string Language,
    string NativeLanguage,
    int TotalLessons,
    int CompletedLessons,
    // Aula por concluir aberta mais recentemente; senão, a primeira por concluir. Null se o curso estiver completo.
    Guid? ContinueLessonId,
    // Deck com as frases do curso. Null enquanto não houver nenhuma.
    Guid? DeckId,
    IReadOnlyList<CourseUnitDto> Units
);

public record CourseUnitDto(
    Guid Id,
    int Wave,
    int Number,
    string Title,
    int TotalLessons,
    int CompletedLessons,
    // Melhor nota no quiz (0–100). Null se ainda não foi feito.
    int? BestQuizScore,
    IReadOnlyList<LessonSummaryDto> Lessons
);

public record LessonSummaryDto(
    Guid Id,
    string Type,
    string Title,
    int Day,
    int DurationMs,
    int PhraseCount,
    int PhrasesToReview,
    int PositionMs,
    bool IsCompleted
);

public record LessonDetailDto(
    Guid Id,
    Guid CourseId,
    string CourseTitle,
    int UnitNumber,
    string UnitTitle,
    string Type,
    string Title,
    int Day,
    int DurationMs,
    IReadOnlyList<LessonAssetDto> Assets,
    IReadOnlyList<LessonPhraseDto> Phrases,
    LessonProgressDto Progress,
    Guid? PreviousLessonId,
    Guid? NextLessonId,
    string? NextLessonTitle
);

public record LessonAssetDto(
    string Kind,
    // Link temporário, relativo à API (ex.: "media/…?exp=…&sig=…"). Pedir a aula de novo renova-o.
    string Url,
    long SizeBytes,
    int DurationMs
);

public record LessonPhraseDto(
    Guid Id,
    string Text,
    string? Translation,
    // Link temporário, relativo à API.
    string? AudioUrl,
    string? GroupKey,
    string Source,
    bool NeedsReview,
    bool InDeck
);

public record LessonProgressDto(
    int PositionMs,
    bool IsCompleted,
    DateTime? CompletedAt,
    string? Notes
);

public class UpdateLessonProgressDto
{
    // Os campos a null ficam como estão.
    public int? PositionMs { get; set; }
    public bool? IsCompleted { get; set; }
    public string? Notes { get; set; }
}

public class UpdateLessonPhraseDto
{
    public string Text { get; set; } = "";
    public string? Translation { get; set; }
}

public class AddPhrasesDto
{
    public List<Guid> PhraseIds { get; set; } = [];
}

public record AddPhrasesResultDto(
    // Null se nenhuma frase servia e o curso ainda não tem deck.
    Guid? DeckId,
    int Added,
    int AlreadyInDeck,
    // Texto ou tradução por confirmar.
    int NeedReview
);

/// <summary>Pasta, dentro de App_Data/Courses, para onde o utilizador envia os ficheiros por FTP.</summary>
public record CourseUploadFolderDto(string Folder);

/// <summary>Resultado da importação de uma unidade. Se houver erros, nada foi gravado.</summary>
public record CourseImportResultDto(
    Guid? CourseId,
    Guid? UnitId,
    int Lessons,
    int Phrases,
    int PhrasesToReview,
    // Problemas no course.json.
    IReadOnlyList<string> Errors,
    // Ficheiros em falta ou diferentes do esperado.
    IReadOnlyList<CourseFileProblemDto> FileProblems
)
{
    public bool Imported => UnitId is not null;
}

public record CourseFileProblemDto(
    string Path,
    // "Missing", "SizeMismatch" ou "HashMismatch".
    string Problem
);
