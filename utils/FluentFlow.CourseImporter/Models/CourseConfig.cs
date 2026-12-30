using System.Text.Json;
using FluentFlow.Core.Enums;

namespace FluentFlow.CourseImporter.Models;

/// <summary>Descrição do curso (Input/course-config.json): de onde ler, títulos, tipos e dias das aulas.</summary>
public class CourseConfig
{
    public static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web)
    {
        WriteIndented = true,
        ReadCommentHandling = JsonCommentHandling.Skip,
        AllowTrailingCommas = true,
        Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping
    };

    public string Id { get; set; } = "";
    public string Title { get; set; } = "";
    public string Language { get; set; } = "en";
    public string NativeLanguage { get; set; } = "pt";
    public string SourceDirectory { get; set; } = "";
    // Ficheiros a ignorar em qualquer aula (aceita * e ?)
    public List<string> Ignore { get; set; } = [];
    public List<UnitConfig> Units { get; set; } = [];

    public static CourseConfig Load(string file)
    {
        if (!File.Exists(file)) throw new ImporterException($"Configuração do curso não encontrada: {file}");
        CourseConfig config;
        try
        {
            config = JsonSerializer.Deserialize<CourseConfig>(File.ReadAllText(file), Json)
                ?? throw new ImporterException($"{file} está vazio.");
        }
        catch (JsonException ex)
        {
            throw new ImporterException($"{file} não é um JSON válido: {ex.Message}");
        }

        foreach (var unit in config.Units)
            foreach (var lesson in unit.Lessons)
                if (!Enum.GetNames<LessonType>().Contains(lesson.Type))
                    throw new ImporterException(
                        $"Unidade {unit.Number}, aula {lesson.Number}: tipo '{lesson.Type}' inválido. Use {string.Join(", ", Enum.GetNames<LessonType>())}.");
        return config;
    }

    public UnitConfig Unit(int number) =>
        Units.FirstOrDefault(u => u.Number == number)
        ?? throw new ImporterException($"A unidade {number} não está na configuração do curso.");
}

public class UnitConfig
{
    public int Wave { get; set; }
    public int Number { get; set; }
    public string Title { get; set; } = "";
    // Relativa a SourceDirectory
    public string Folder { get; set; } = "";
    public List<LessonConfig> Lessons { get; set; } = [];
}

public class LessonConfig
{
    // Corresponde ao número no início do nome da pasta ("03 - …")
    public int Number { get; set; }
    public string Type { get; set; } = "";
    public string Title { get; set; } = "";
    public int Day { get; set; } = 1;
    public List<string> Ignore { get; set; } = [];
}

/// <summary>Erro esperado: mostra-se só a mensagem, sem stack trace.</summary>
public class ImporterException(string message) : Exception(message);
