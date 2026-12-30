using System.Text;
using System.Text.Json;
using FluentFlow.Core.DTOs;
using FluentFlow.CourseImporter.Models;
using FluentFlow.CourseImporter.Services;
using FluentFlow.Infrastructure.Services.Tools;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

// FluentFlow Course Importer
// Uso:
//   dotnet run -- scan [--unit 13]     → só lê: mostra o que há em cada aula e as irregularidades
//   dotnet run -- build --unit 13      → monta o pacote em Output (repetir é rápido: só refaz o que mudou)
//        --with-lesson-audio           → inclui o áudio das aulas (repete o som do vídeo)
//        --no-transcribe               → não usa o Whisper nas frases sem PDF
//        --no-translate                → não envia frases para o MyMemory
//   dotnet run -- review --unit 13     → rever na consola as frases duvidosas
//   dotnet run -- push --unit 13       → entrega a unidade à API (--api https://… para escolher outra)

Console.OutputEncoding = Encoding.UTF8;
Console.InputEncoding = Encoding.UTF8;
using var cts = new CancellationTokenSource();
Console.CancelKeyPress += (_, e) => { e.Cancel = true; cts.Cancel(); };

string[] flags = ["--with-lesson-audio", "--no-transcribe", "--no-translate"];
string[] options = ["--unit", "--api"];

try
{
    return await RunAsync();
}
catch (ImporterException ex)
{
    return Fail(ex.Message);
}
catch (OperationCanceledException) when (cts.IsCancellationRequested)
{
    return Fail("Cancelado. O que já estava feito aproveita-se na próxima vez.");
}
catch (HttpRequestException ex)
{
    return Fail($"Sem ligação à API: {ex.Message}");
}

async Task<int> RunAsync()
{
    var command = args.FirstOrDefault() ?? "";
    for (var i = 1; i < args.Length; i++)
    {
        if (options.Contains(args[i])) i++;
        else if (!flags.Contains(args[i])) throw new ImporterException($"Opção desconhecida: {args[i]}");
    }

    var projectRoot = FindProjectRoot();
    var environment = Environment.GetEnvironmentVariable("DOTNET_ENVIRONMENT") ?? "Development";
    var settings = new ConfigurationBuilder()
        .SetBasePath(AppContext.BaseDirectory)
        .AddJsonFile("importer.json", optional: false)
        .AddJsonFile($"importer.{environment}.json", optional: true)
        .AddUserSecrets<Program>(optional: true)
        .AddEnvironmentVariables()
        .Build().GetSection("Importer").Get<ImporterSettings>() ?? new ImporterSettings();

    string Resolve(string path) => Path.GetFullPath(Path.Combine(projectRoot, path));
    var output = Resolve(settings.OutputDirectory);
    var course = CourseConfig.Load(Resolve(settings.CourseFile));
    var unitNumber = Option("--unit") is { } u ? int.TryParse(u, out var n) ? n : throw new ImporterException($"--unit: '{u}' não é um número.") : (int?)null;
    UnitConfig RequiredUnit() => course.Unit(unitNumber ?? throw new ImporterException($"Falta a unidade, ex.: {command} --unit 13"));

    switch (command)
    {
        case "scan":
            foreach (var unit in unitNumber is null ? course.Units : [RequiredUnit()]) PrintScan(course, unit);
            return 0;
        case "build":
            await BuildAsync(course, RequiredUnit(), settings, Resolve, output);
            return 0;
        case "review":
        {
            var unit = RequiredUnit();
            var reviewed = new ReviewSession(new Corrections(Resolve(settings.CorrectionsDirectory), unit.Number),
                Path.Combine(output, course.Id), Console.In, Console.Out).Run(LoadManifest(output, course, unit));
            if (reviewed > 0) Console.WriteLine($"\n{reviewed} frase(s) revista(s). Corre o build outra vez para as incluir.");
            return 0;
        }
        case "push":
            return await PushAsync(LoadManifest(output, course, RequiredUnit()), settings, output) ? 0 : 1;
        default:
            Console.WriteLine("Comandos: scan, build, review, push. Os detalhes estão no README.md.");
            return command.Length == 0 ? 0 : 1;
    }
}

async Task BuildAsync(CourseConfig course, UnitConfig unit, ImporterSettings settings, Func<string, string> resolve, string output)
{
    var cache = resolve(settings.CacheDirectory);
    JsonCache hashes = new(Path.Combine(cache, "hashes.json")), durations = new(Path.Combine(cache, "durations.json")),
        transcriptions = new(Path.Combine(cache, "transcriptions.json")), translations = new(Path.Combine(cache, "translations.json")),
        indexed = new(Path.Combine(cache, "videos.json"));
    var media = new MediaTools(resolve(settings.FfmpegDirectory), hashes, durations);
    await media.EnsureAvailableAsync(cts.Token);

    var transcribe = !args.Contains("--no-transcribe");
    var model = resolve(settings.WhisperModel);
    if (transcribe && !File.Exists(model))
        throw new ImporterException($"Modelo do Whisper não encontrado: {model}\nCorrige Importer:WhisperModel ou usa --no-transcribe.");
    var whisperConfig = new ConfigurationBuilder().AddInMemoryCollection([new("Whisper:ModelPath", model)]).Build();
    using var whisper = new WhisperSpeechToTextService(whisperConfig, NullLogger<WhisperSpeechToTextService>.Instance);
    using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(20) };
    var translator = new PhraseTranslator(http, translations, settings.MyMemoryEmail, course.Language, settings.TranslationLanguage);
    var builder = new UnitBuilder(course, media, new Corrections(resolve(settings.CorrectionsDirectory), unit.Number),
        transcribe ? whisper : null, transcriptions, indexed, translator, output, Path.Combine(cache, "tmp"), Console.WriteLine);

    Console.WriteLine($"Unidade {unit.Number} — {unit.Title}\n");
    BuildReport report;
    try
    {
        (_, report) = await builder.BuildAsync(unit,
            new BuildOptions(args.Contains("--with-lesson-audio"), transcribe, !args.Contains("--no-translate")), cts.Token);
    }
    finally
    {
        foreach (var c in new[] { hashes, durations, transcriptions, translations, indexed }) c.Save();
    }

    Console.WriteLine();
    if (report.WithPdf > 0) Console.WriteLine($"Frases com PDF : {report.Matched} de {report.WithPdf} encontradas ({100.0 * report.Matched / report.WithPdf:0.0}%)");
    if (report.Transcribed > 0) Console.WriteLine($"Transcritas    : {report.Transcribed}");
    if (report.MachineTranslated > 0) Console.WriteLine($"Tradução autom.: {report.MachineTranslated}");
    if (report.WithoutTranslation > 0) Console.WriteLine($"Sem tradução   : {report.WithoutTranslation}");
    Console.WriteLine($"Por rever      : {report.NeedsReview} de {report.Phrases}");
    Console.WriteLine($"Tamanho        : {report.Bytes / 1024.0 / 1024.0:0} MB");
    if (translator.Stopped) Console.WriteLine($"Aviso: tradução interrompida — {translator.StopReason}. Volta a correr o build mais tarde: só traduz o que falta.");
    Console.WriteLine($"\nPacote em {Path.Combine(output, course.Id)}");
}

async Task<bool> PushAsync(CourseManifestDto manifest, ImporterSettings settings, string output)
{
    var address = Option("--api") ?? settings.ApiBaseUrl;
    if (!Uri.TryCreate(address.TrimEnd('/') + "/", UriKind.Absolute, out var api) || (api.Scheme != Uri.UriSchemeHttps && !api.IsLoopback))
        throw new ImporterException("Indica o endereço da API com --api ou em Importer:ApiBaseUrl (https, excepto em localhost).");

    // Confirmar os ficheiros no servidor obriga a ler centenas de MB
    using var http = new HttpClient { BaseAddress = api, Timeout = TimeSpan.FromMinutes(10) };
    var pusher = new CoursePusher(http, Console.WriteLine);
    if (Environment.GetEnvironmentVariable("FLUENTFLOW_TOKEN") is { Length: > 0 } token) pusher.UseToken(token);
    else
    {
        Console.Write("E-mail: ");
        var email = Console.ReadLine()?.Trim() ?? "";
        Console.Write("Palavra-passe: ");
        await pusher.LoginAsync(email, ReadHidden(), cts.Token);
    }

    // A pasta local só serve a API desta máquina
    var mediaRoot = api.IsLoopback ? settings.ApiMediaRoot : null;
    if (!string.IsNullOrEmpty(mediaRoot)) mediaRoot = Path.GetFullPath(Path.Combine(FindProjectRoot(), mediaRoot));
    return await pusher.PushAsync(manifest, output, mediaRoot, cts.Token);
}

static void PrintScan(CourseConfig course, UnitConfig unit)
{
    Console.WriteLine($"\nUnidade {unit.Number} — {unit.Title}");
    foreach (var lesson in CourseScanner.Scan(course, unit))
    {
        var kinds = string.Join(", ", lesson.Assets.GroupBy(a => a.Kind).Select(g => g.Count() > 1 ? $"{g.Key} ×{g.Count()}" : $"{g.Key}"));
        Console.WriteLine($"  {lesson.Config.Number:00} dia {lesson.Config.Day} {lesson.Config.Type,-13} {lesson.Config.Title}");
        Console.WriteLine($"     {(kinds.Length > 0 ? kinds : "sem vídeo nem PDF")}{(lesson.PhraseZips.Count > 0 ? $" + {lesson.PhraseZips.Count} zip de frases" : "")}{(lesson.LooseAudios.Count > 0 ? $" + {lesson.LooseAudios.Count} áudios de frases" : "")}");
        foreach (var note in lesson.Notes) Console.WriteLine($"     · {note}");
    }
}

static CourseManifestDto LoadManifest(string output, CourseConfig course, UnitConfig unit)
{
    var file = UnitBuilder.ManifestFile(output, course.Id, unit.Number);
    if (!File.Exists(file)) throw new ImporterException($"A unidade {unit.Number} ainda não foi gerada: corre primeiro o build.");
    return JsonSerializer.Deserialize<CourseManifestDto>(File.ReadAllText(file), CourseConfig.Json)!;
}

static string ReadHidden()
{
    if (Console.IsInputRedirected) return Console.ReadLine() ?? "";
    var sb = new StringBuilder();
    while (Console.ReadKey(intercept: true) is var key && key.Key != ConsoleKey.Enter)
    {
        if (key.Key == ConsoleKey.Backspace) { if (sb.Length > 0) sb.Length--; }
        else if (!char.IsControl(key.KeyChar)) sb.Append(key.KeyChar);
    }
    Console.WriteLine();
    return sb.ToString();
}

string? Option(string name)
{
    var i = Array.IndexOf(args, name);
    return i < 0 ? null : i + 1 < args.Length ? args[i + 1] : throw new ImporterException($"Falta o valor de {name}.");
}

static int Fail(string message)
{
    Console.ForegroundColor = ConsoleColor.Red;
    Console.WriteLine($"\n✗ {message}");
    Console.ResetColor();
    return 1;
}

static string FindProjectRoot()
{
    for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        if (dir.EnumerateFiles("FluentFlow.CourseImporter.csproj").Any()) return dir.FullName;
    return Directory.GetCurrentDirectory();
}

public partial class Program;
