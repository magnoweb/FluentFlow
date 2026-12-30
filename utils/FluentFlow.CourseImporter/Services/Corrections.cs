using System.Text.Json;
using FluentFlow.CourseImporter.Models;

namespace FluentFlow.CourseImporter.Services;

public class PhraseCorrection
{
    public string Text { get; set; } = "";
    public string? Translation { get; set; }
}

/// <summary>Revisões feitas à mão (Input/corrections/u13.json). Mandam sobre o PDF e a transcrição em todas as gerações.</summary>
public class Corrections(string directory, int unit)
{
    private readonly string _file = Path.Combine(directory, $"u{unit:00}.json");
    private SortedDictionary<string, PhraseCorrection>? _items;

    private SortedDictionary<string, PhraseCorrection> Items => _items ??= Load();

    public static string Key(string lessonId, string phraseId) => $"{lessonId}/{phraseId}";

    public PhraseCorrection? Find(string lessonId, string phraseId) => Items.GetValueOrDefault(Key(lessonId, phraseId));

    public void Save(string lessonId, string phraseId, PhraseCorrection correction)
    {
        Items[Key(lessonId, phraseId)] = correction;
        AtomicFile.Write(_file, JsonSerializer.Serialize(Items, CourseConfig.Json));
    }

    private SortedDictionary<string, PhraseCorrection> Load()
    {
        if (!File.Exists(_file)) return new(StringComparer.Ordinal);
        try
        {
            return new(JsonSerializer.Deserialize<Dictionary<string, PhraseCorrection>>(File.ReadAllText(_file), CourseConfig.Json) ?? [], StringComparer.Ordinal);
        }
        catch (JsonException ex)
        {
            // Trabalho manual: nunca se deita fora em silêncio
            throw new ImporterException($"{_file} não é um JSON válido: {ex.Message}");
        }
    }
}
