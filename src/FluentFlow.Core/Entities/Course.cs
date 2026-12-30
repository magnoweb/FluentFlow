using FluentFlow.Core.Entities.Base;

namespace FluentFlow.Core.Entities;

/// <summary>Curso privado de um utilizador, importado unidade a unidade pelo FluentFlow.CourseImporter.</summary>
public class Course : BaseEntity
{
    public Guid UserId { get; set; }

    /// <summary>Id do curso no importador (ex.: "ingles-intensivo"). Único por utilizador; é também o nome da pasta.</summary>
    public string ExternalId { get; set; } = null!;

    public string Title { get; set; } = null!;
    public string Language { get; set; } = null!;       // ex: "en"
    public string NativeLanguage { get; set; } = null!; // ex: "pt"

    /// <summary>Deck que recebe as frases do curso. Null até a primeira frase ser adicionada.</summary>
    public Guid? DeckId { get; set; }

    // Navigation
    public Deck? Deck { get; set; }
    public ICollection<CourseUnit> Units { get; set; } = new List<CourseUnit>();
}
