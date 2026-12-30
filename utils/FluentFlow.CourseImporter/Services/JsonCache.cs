using System.Text.Json;
using FluentFlow.CourseImporter.Models;

namespace FluentFlow.CourseImporter.Services;

/// <summary>Dicionário guardado em disco. Grava-se com regularidade para um Ctrl+C não perder o trabalho feito.</summary>
public class JsonCache(string file)
{
    private readonly SortedDictionary<string, string> _items = Load(file);
    private int _pending;

    public bool TryGet(string key, out string value) => _items.TryGetValue(key, out value!);

    public void Set(string key, string value)
    {
        _items[key] = value;
        if (++_pending >= 20) Save();
    }

    public void Save()
    {
        if (_pending == 0) return;
        AtomicFile.Write(file, JsonSerializer.Serialize(_items, CourseConfig.Json));
        _pending = 0;
    }

    private static SortedDictionary<string, string> Load(string file)
    {
        if (!File.Exists(file)) return new(StringComparer.Ordinal);
        try
        {
            return new(JsonSerializer.Deserialize<Dictionary<string, string>>(File.ReadAllText(file)) ?? [], StringComparer.Ordinal);
        }
        catch (JsonException)
        {
            return new(StringComparer.Ordinal); // cache estragada: refaz-se
        }
    }
}

public static class AtomicFile
{
    public static void Write(string file, string text)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        File.WriteAllText(file + ".tmp", text);
        File.Move(file + ".tmp", file, overwrite: true);
    }
}
