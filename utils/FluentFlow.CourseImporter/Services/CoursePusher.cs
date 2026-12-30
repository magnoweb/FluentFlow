using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using FluentFlow.Core.DTOs;
using FluentFlow.CourseImporter.Models;

namespace FluentFlow.CourseImporter.Services;

/// <summary>Entrega a unidade à API. O token e a palavra-passe ficam só em memória.</summary>
public class CoursePusher(HttpClient http, Action<string> log)
{
    private sealed record LoginResponse(string? AccessToken);

    public async Task LoginAsync(string email, string password, CancellationToken ct)
    {
        using var response = await http.PostAsJsonAsync("api/auth/login", new { Email = email, Password = password }, ct);
        if (!response.IsSuccessStatusCode)
            throw new ImporterException(response.StatusCode is HttpStatusCode.Unauthorized or HttpStatusCode.BadRequest
                ? "Login recusado: verifica o e-mail e a palavra-passe."
                : $"O login falhou ({(int)response.StatusCode}).");
        var login = await response.Content.ReadFromJsonAsync<LoginResponse>(ct);
        UseToken(login?.AccessToken ?? throw new ImporterException("A API não devolveu um token."));
    }

    public void UseToken(string token)
    {
        token = token.Trim();
        if (token.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase)) token = token[7..].Trim();
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
    }

    public async Task<bool> PushAsync(CourseManifestDto manifest, string outputDirectory, string? mediaRoot, CancellationToken ct)
    {
        var courseId = manifest.Course!.Id;
        var unit = $"u{manifest.Unit!.Number:00}";
        using var folderResponse = await http.GetAsync("api/courses/upload-folder", ct);
        if (folderResponse.StatusCode == HttpStatusCode.Unauthorized) throw new ImporterException("Token recusado ou expirado.");
        folderResponse.EnsureSuccessStatusCode();
        var userFolder = (await folderResponse.Content.ReadFromJsonAsync<CourseUploadFolderDto>(ct))?.Folder;
        // Vem do servidor e entra num caminho local
        if (string.IsNullOrEmpty(userFolder) || userFolder.IndexOfAny(['/', '\\', ':']) >= 0 || userFolder.Contains(".."))
            throw new ImporterException("A API devolveu uma pasta inválida.");

        var source = Path.Combine(outputDirectory, courseId);
        if (!string.IsNullOrEmpty(mediaRoot))
        {
            var copied = CopyFiles(manifest, source, Path.Combine(mediaRoot, userFolder, courseId), ct);
            log($"{copied} ficheiro(s) copiado(s) para {mediaRoot}.");
        }
        else
        {
            log("Por FTP, os ficheiros vão assim:");
            log($"  de   {Path.Combine(source, unit)}");
            log($"  para App_Data/Courses/{userFolder}/{courseId}/{unit}");
        }

        using var response = await http.PostAsJsonAsync("api/courses/import", manifest, ct);
        if (response.StatusCode is not (HttpStatusCode.OK or HttpStatusCode.UnprocessableEntity))
        {
            var body = await response.Content.ReadAsStringAsync(ct);
            throw new ImporterException($"A API respondeu {(int)response.StatusCode}: {(body.Length > 500 ? body[..500] : body)}");
        }
        var result = await response.Content.ReadFromJsonAsync<CourseImportResultDto>(ct) ?? throw new ImporterException("Resposta vazia da API.");
        Report(result);
        return result.Imported;
    }

    private static int CopyFiles(CourseManifestDto manifest, string source, string target, CancellationToken ct)
    {
        var copied = 0;
        var paths = manifest.Lessons.SelectMany(l => l.Assets.Select(a => a.Path).Concat(l.Phrases.Where(p => p.Audio is not null).Select(p => p.Audio!.Path)));
        foreach (var path in paths.Distinct())
        {
            ct.ThrowIfCancellationRequested();
            var local = Path.Combine(path.Split('/'));
            var from = new FileInfo(Path.Combine(source, local));
            var to = new FileInfo(Path.Combine(target, local));
            if (!from.Exists) throw new ImporterException($"Falta {from.FullName}. Volta a correr o build.");
            if (to.Exists && to.Length == from.Length && to.LastWriteTimeUtc == from.LastWriteTimeUtc) continue;
            to.Directory!.Create();
            from.CopyTo(to.FullName, overwrite: true);
            copied++;
        }
        return copied;
    }

    private void Report(CourseImportResultDto result)
    {
        if (result.Imported)
        {
            log($"Importada: {result.Lessons} aulas, {result.Phrases} frases ({result.PhrasesToReview} por rever).");
            return;
        }
        log("Nada foi gravado na API:");
        foreach (var error in result.Errors) log($"  {error}");
        foreach (var group in result.FileProblems.GroupBy(p => p.Problem))
        {
            log($"  {group.Count()} ficheiro(s) {Describe(group.Key)}:");
            foreach (var problem in group.Take(10)) log($"    {problem.Path}");
            if (group.Count() > 10) log($"    … e mais {group.Count() - 10}");
        }
        if (result.FileProblems.Count > 0) log("Envia-os e volta a correr o push.");
    }

    private static string Describe(string problem) => problem switch
    {
        "Missing" => "em falta no servidor",
        "SizeMismatch" => "com tamanho diferente (envio incompleto?)",
        "HashMismatch" => "com conteúdo diferente (confirma que o FTP está em modo binário)",
        _ => problem
    };
}
