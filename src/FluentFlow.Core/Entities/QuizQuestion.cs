using FluentFlow.Core.Entities.Base;
using FluentFlow.Core.Enums;

namespace FluentFlow.Core.Entities;

/// <summary>Pergunta de um quiz e a resposta dada.</summary>
public class QuizQuestion : BaseEntity
{
    public Guid AttemptId { get; set; }
    public int SortOrder { get; set; }
    public QuizQuestionKind Kind { get; set; }

    /// <summary>
    /// Frase de origem. Sem chave externa: o SQL Server não aceita dois caminhos de cascade desde CourseUnits,
    /// e o resultado deve sobreviver a uma frase que saia do curso. Por isso o texto fica copiado aqui.
    /// </summary>
    public Guid PhraseId { get; set; }

    public string Text { get; set; } = null!;
    public string Translation { get; set; } = null!;

    /// <summary>Só em Listen: as traduções a escolher, em JSON.</summary>
    public string? Options { get; set; }

    /// <summary>Resposta escrita, opção escolhida ou transcrição da fala. Null = por responder; vazia = saltada.</summary>
    public string? Answer { get; set; }

    public bool IsCorrect { get; set; }

    /// <summary>Palavras certas, em percentagem.</summary>
    public int Accuracy { get; set; }

    /// <summary>O utilizador deu a sua própria resposta como certa.</summary>
    public bool IsAccepted { get; set; }

    // Navigation
    public QuizAttempt Attempt { get; set; } = null!;
}
