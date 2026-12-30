namespace FluentFlow.CourseImporter.Pdf;

public enum BlockLabel { None, Example, Translation }

/// <summary>Linhas seguidas com o mesmo estilo: nos PDFs do curso, uma frase ou a tradução dela.</summary>
public class TextBlock
{
    public required int Page { get; init; }
    public required string Text { get; set; }
    public bool Bold { get; init; }
    public bool Italic { get; init; }
    public double Size { get; init; }
    // Distância ao topo da página
    public double Top { get; init; }
    public double Bottom { get; set; }
    public BlockLabel Label { get; init; }
    // Começava por "12." (o número já não está em Text)
    public bool Numbered { get; init; }
    // "The steak - O bife", na mesma linha
    public string? InlineTranslation { get; init; }

    public bool SameStyle(TextBlock other) =>
        Bold == other.Bold && Italic == other.Italic && Math.Abs(Size - other.Size) <= 1.5;
}
