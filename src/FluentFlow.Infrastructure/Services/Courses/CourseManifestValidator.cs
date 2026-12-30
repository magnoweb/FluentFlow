using System.Text.RegularExpressions;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Enums;

namespace FluentFlow.Infrastructure.Services.Courses;

/// <summary>
/// Valida o course.json antes de tocar no disco ou na base de dados.
/// As mensagens são técnicas (dizem onde está o erro no ficheiro) e destinam-se a quem corre o importador.
/// </summary>
public static partial class CourseManifestValidator
{
    private const int MaxId = 100;
    private const int MaxTitle = 200;
    private const int MaxLanguage = 10;
    private const int MaxText = 1000;
    private const int MaxPath = 300; // cabe em StoragePath (500) com a pasta do utilizador e do curso

    // Nome de pasta seguro em Windows e Linux
    [GeneratedRegex(@"^[a-z0-9][a-z0-9-]*\z")]
    private static partial Regex CourseIdPattern();

    [GeneratedRegex(@"^[0-9a-fA-F]{64}\z")]
    private static partial Regex Sha256Pattern();

    public static IReadOnlyList<string> Validate(CourseManifestDto manifest)
    {
        var errors = new List<string>();

        if (manifest.FormatVersion != CourseManifestDto.CurrentFormatVersion)
        {
            // Outra versão pode ter outros campos: o resto da validação só confundiria
            errors.Add($"formatVersion: esperado {CourseManifestDto.CurrentFormatVersion}, recebido {manifest.FormatVersion}.");
            return errors;
        }

        if (manifest.Course is not { } course)
            errors.Add("course: em falta.");
        else
        {
            Text(errors, "course.id", course.Id, MaxId);
            if (!string.IsNullOrEmpty(course.Id) && !CourseIdPattern().IsMatch(course.Id))
                errors.Add("course.id: use só letras minúsculas, dígitos e hífens.");
            Text(errors, "course.title", course.Title, MaxTitle);
            Text(errors, "course.language", course.Language, MaxLanguage);
            Text(errors, "course.nativeLanguage", course.NativeLanguage, MaxLanguage);
        }

        if (manifest.Unit is not { } unit)
            errors.Add("unit: em falta.");
        else
        {
            if (unit.Number < 1) errors.Add("unit.number: tem de ser 1 ou mais.");
            if (unit.Wave < 1) errors.Add("unit.wave: tem de ser 1 ou mais.");
            Text(errors, "unit.title", unit.Title, MaxTitle);
        }

        if (manifest.Lessons is not { Count: > 0 })
        {
            errors.Add("lessons: a unidade não tem aulas.");
            return errors;
        }

        Duplicates(errors, "lessons", manifest.Lessons.Select(l => l?.Id));
        for (var i = 0; i < manifest.Lessons.Count; i++)
            Lesson(errors, $"lessons[{i}]", manifest.Lessons[i]);

        return errors;
    }

    private static void Lesson(List<string> errors, string at, ManifestLessonDto? lesson)
    {
        if (lesson is null) { errors.Add($"{at}: em falta."); return; }

        Text(errors, $"{at}.id", lesson.Id, MaxId);
        Text(errors, $"{at}.title", lesson.Title, MaxTitle);
        Name<LessonType>(errors, $"{at}.type", lesson.Type);
        if (lesson.Day is < 1 or > 7) errors.Add($"{at}.day: tem de estar entre 1 e 7.");
        if (lesson.DurationMs < 0) errors.Add($"{at}.durationMs: não pode ser negativo.");

        var assets = lesson.Assets ?? [];
        Duplicates(errors, $"{at}.assets", assets.Select(a => a?.Path));
        for (var i = 0; i < assets.Count; i++)
        {
            var assetAt = $"{at}.assets[{i}]";
            if (assets[i] is not { } asset) { errors.Add($"{assetAt}: em falta."); continue; }
            Name<LessonAssetKind>(errors, $"{assetAt}.kind", asset.Kind);
            if (asset.DurationMs < 0) errors.Add($"{assetAt}.durationMs: não pode ser negativo.");
            File(errors, assetAt, asset);
        }

        var phrases = lesson.Phrases ?? [];
        Duplicates(errors, $"{at}.phrases", phrases.Select(p => p?.Id));
        for (var i = 0; i < phrases.Count; i++)
        {
            var phraseAt = $"{at}.phrases[{i}]";
            if (phrases[i] is not { } phrase) { errors.Add($"{phraseAt}: em falta."); continue; }
            Text(errors, $"{phraseAt}.id", phrase.Id, MaxId);
            Text(errors, $"{phraseAt}.text", phrase.Text, MaxText);
            Name<PhraseSource>(errors, $"{phraseAt}.source", phrase.Source);
            if (phrase.Translation?.Length > MaxText) errors.Add($"{phraseAt}.translation: máximo {MaxText} caracteres.");
            if (phrase.Group?.Length > MaxId) errors.Add($"{phraseAt}.group: máximo {MaxId} caracteres.");
            if (phrase.Audio is { } audio) File(errors, $"{phraseAt}.audio", audio);
        }
    }

    private static void File(List<string> errors, string at, ManifestFileDto file)
    {
        Text(errors, $"{at}.path", file.Path, MaxPath);

        // O caminho junta-se à pasta do curso: não pode sair dela (nem para a pasta de outro utilizador)
        if (!string.IsNullOrEmpty(file.Path) &&
            (file.Path.IndexOfAny(['\\', ':', '\0']) >= 0 ||
             file.Path.Split('/').Any(s => s.Length == 0 || s.Trim() != s || s is "." or ".." || s.EndsWith('.'))))
            errors.Add($"{at}.path: caminho inválido '{file.Path}'.");

        if (file.SizeBytes <= 0) errors.Add($"{at}.sizeBytes: tem de ser maior que zero.");
        if (!Sha256Pattern().IsMatch(file.Sha256 ?? "")) errors.Add($"{at}.sha256: esperados 64 dígitos hexadecimais.");
    }

    private static void Text(List<string> errors, string at, string? value, int max)
    {
        if (string.IsNullOrWhiteSpace(value)) errors.Add($"{at}: em falta.");
        else if (value.Length > max) errors.Add($"{at}: máximo {max} caracteres.");
    }

    private static void Name<TEnum>(List<string> errors, string at, string? value) where TEnum : struct, Enum
    {
        // Compara nomes: ao contrário de TryParse, não aceita números
        if (!Enum.GetNames<TEnum>().Contains(value))
            errors.Add($"{at}: '{value}' não é válido. Use {string.Join(", ", Enum.GetNames<TEnum>())}.");
    }

    private static void Duplicates(List<string> errors, string at, IEnumerable<string?> ids)
    {
        // Sem distinguir maiúsculas, como a collation do SQL Server
        foreach (var group in ids.Where(id => !string.IsNullOrEmpty(id)).GroupBy(id => id, StringComparer.OrdinalIgnoreCase))
            if (group.Count() > 1) errors.Add($"{at}: '{group.Key}' está repetido.");
    }
}
