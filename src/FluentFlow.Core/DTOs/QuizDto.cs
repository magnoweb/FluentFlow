namespace FluentFlow.Core.DTOs;

/// <summary>Página de entrada do quiz de uma unidade.</summary>
public record QuizOverviewDto(
    Guid UnitId,
    int UnitNumber,
    string UnitTitle,
    // Perguntas que o próximo quiz terá. 0 = ainda não há frases suficientes.
    int QuestionCount,
    // Frases fora do quiz por não estarem revistas.
    int PhrasesToReview,
    // Quiz a meio, que o próximo início retoma.
    int? OpenAnswered,
    int? OpenTotal,
    int? BestScore,
    // Do mais recente para o mais antigo.
    IReadOnlyList<QuizHistoryDto> History
);

public record QuizHistoryDto(Guid Id, DateTime CompletedAt, int Score, IReadOnlyList<QuizSkillDto> Skills);

public record QuizSkillDto(string Kind, int Correct, int Total);

public record QuizAttemptDto(
    Guid Id,
    int UnitNumber,
    string UnitTitle,
    string Language,
    bool IsCompleted,
    int Score,
    IReadOnlyList<QuizSkillDto> Skills,
    IReadOnlyList<QuizQuestionDto> Questions
);

/// <summary>Pergunta. O que daria a resposta (Prompt e Result) só vem quando pode ser mostrado.</summary>
public record QuizQuestionDto(
    Guid Id,
    Guid PhraseId,
    string Kind,
    // Tradução a escrever ou a dizer. Null nas perguntas de ouvir.
    string? Prompt,
    // Link temporário, só nas perguntas de ouvir.
    string? AudioUrl,
    IReadOnlyList<string>? Options,
    // Null até haver resposta.
    QuizResultDto? Result,
    bool InDeck
);

public record QuizResultDto(
    bool IsCorrect,
    bool IsAccepted,
    int Accuracy,
    string Answer,
    string Text,
    string Translation,
    string? AudioUrl,
    // Vazias em Listen.
    IReadOnlyList<GradedWordDto> AnswerWords,
    IReadOnlyList<GradedWordDto> TextWords
);

/// <summary>Palavra com a pontuação e o espaço que a seguem: juntas, dão o texto original.</summary>
public record GradedWordDto(string Text, string Status);

public class StartQuizDto
{
    // false: sem microfone, ou num sítio onde não se pode falar.
    public bool IncludeSpeaking { get; set; } = true;
}

public class AnswerQuizDto
{
    // Vazio = saltar a pergunta.
    public string? Answer { get; set; }
}

public class AnswerQuizSpeechDto
{
    public string AudioBase64 { get; set; } = "";
    public string Extension { get; set; } = "";
}
