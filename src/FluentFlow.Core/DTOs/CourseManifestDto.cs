namespace FluentFlow.Core.DTOs;

// Formato do course.json gerado pelo FluentFlow.CourseImporter: uma unidade por ficheiro.
// Classes mutáveis, sem validação aqui: quem valida é o CourseManifestValidator.

public class CourseManifestDto
{
    public const int CurrentFormatVersion = 1;

    public int FormatVersion { get; set; }
    public ManifestCourseDto? Course { get; set; }
    public ManifestUnitDto? Unit { get; set; }
    public List<ManifestLessonDto> Lessons { get; set; } = [];
}

public class ManifestCourseDto
{
    // Letras minúsculas, dígitos e hífens: também é o nome da pasta.
    public string Id { get; set; } = "";
    public string Title { get; set; } = "";
    public string Language { get; set; } = "";
    public string NativeLanguage { get; set; } = "";
}

public class ManifestUnitDto
{
    public int Wave { get; set; }
    public int Number { get; set; }
    public string Title { get; set; } = "";
}

public class ManifestLessonDto
{
    public string Id { get; set; } = "";
    // Nome de um LessonType.
    public string Type { get; set; } = "";
    public string Title { get; set; } = "";
    public int Day { get; set; }
    public int DurationMs { get; set; }
    public List<ManifestAssetDto> Assets { get; set; } = [];
    public List<ManifestPhraseDto> Phrases { get; set; } = [];
}

public class ManifestFileDto
{
    // Relativo à pasta do curso, com '/', ex.: "u13/01/video.mp4".
    public string Path { get; set; } = "";
    public long SizeBytes { get; set; }
    // Hexadecimal, 64 caracteres.
    public string Sha256 { get; set; } = "";
}

public class ManifestAssetDto : ManifestFileDto
{
    // Nome de um LessonAssetKind.
    public string Kind { get; set; } = "";
    public int DurationMs { get; set; }
}

public class ManifestPhraseDto
{
    public string Id { get; set; } = "";
    public string Text { get; set; } = "";
    public string? Translation { get; set; }
    public ManifestFileDto? Audio { get; set; }
    public string? Group { get; set; }
    // Nome de um PhraseSource.
    public string Source { get; set; } = "Pdf";
    public bool NeedsReview { get; set; }
}
