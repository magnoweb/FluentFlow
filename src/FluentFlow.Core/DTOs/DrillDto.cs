namespace FluentFlow.Core.DTOs;

/// <summary>Uma ronda do treino rápido, com o estado da unidade (ou da aula).</summary>
public record DrillRoundDto(
    string UnitTitle,
    // Preenchido quando o treino é só de uma aula.
    string? LessonTitle,
    string Language,
    string NativeLanguage,
    // Frases que podem ser treinadas.
    int Total,
    // Das que podem ser treinadas, as que saíram a tempo da última vez.
    int OnTime,
    int PhrasesToReview,
    IReadOnlyList<DrillPhraseDto> Phrases
);

public record DrillPhraseDto(
    Guid Id,
    string Text,
    string Translation,
    // Link temporário, relativo à API.
    string? AudioUrl,
    bool InDeck
);

public class RecordDrillDto
{
    public bool WasOnTime { get; set; }
}
