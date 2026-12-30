using System.Buffers.Binary;
using System.Diagnostics;
using System.Globalization;
using System.Security.Cryptography;
using FluentFlow.CourseImporter.Models;

namespace FluentFlow.CourseImporter.Services;

/// <summary>ffmpeg/ffprobe e hashes.</summary>
public class MediaTools(string ffmpegDirectory, JsonCache hashes, JsonCache durations)
{
    private readonly string _ffmpeg = Tool(ffmpegDirectory, "ffmpeg");
    private readonly string _ffprobe = Tool(ffmpegDirectory, "ffprobe");

    // Se não estiver na pasta configurada, usa o do PATH
    private static string Tool(string directory, string name)
    {
        foreach (var file in new[] { Path.Combine(directory, name + ".exe"), Path.Combine(directory, name) })
            if (File.Exists(file)) return file;
        return name;
    }

    public async Task EnsureAvailableAsync(CancellationToken ct)
    {
        foreach (var tool in new[] { _ffmpeg, _ffprobe }) await RunAsync(tool, ["-version"], ct);
    }

    public async Task<string> Sha256Async(string file, CancellationToken ct)
    {
        var info = new FileInfo(file);
        var key = $"{info.FullName}|{info.Length}|{info.LastWriteTimeUtc.Ticks}";
        if (hashes.TryGet(key, out var known)) return known;
        await using var stream = File.OpenRead(file);
        var hash = Convert.ToHexStringLower(await SHA256.HashDataAsync(stream, ct));
        hashes.Set(key, hash);
        return hash;
    }

    public async Task<int> DurationMsAsync(string file, string sha256, CancellationToken ct)
    {
        if (durations.TryGet(sha256, out var known)) return int.Parse(known, CultureInfo.InvariantCulture);
        var output = await RunAsync(_ffprobe, ["-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", file], ct);
        if (!double.TryParse(output.Trim(), CultureInfo.InvariantCulture, out var seconds))
            throw new ImporterException($"Não foi possível ler a duração de {file}.");
        var ms = (int)Math.Round(seconds * 1000);
        durations.Set(sha256, ms.ToString(CultureInfo.InvariantCulture));
        return ms;
    }

    /// <summary>WAV 16 kHz mono, o formato que o Whisper aceita.</summary>
    public Task ToWavAsync(string source, string target, CancellationToken ct) =>
        RunAsync(_ffmpeg, ["-v", "error", "-y", "-i", source, "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le", target], ct);

    /// <summary>
    /// Vídeos vindos de streaming têm o índice espalhado em fragmentos: o leitor não consegue saltar para um ponto
    /// nem retomar. Só olha para as primeiras caixas do MP4.
    /// </summary>
    public static bool NeedsIndex(string file)
    {
        using var stream = File.OpenRead(file);
        Span<byte> header = stackalloc byte[16];
        var hasIndex = false;
        while (stream.ReadAtLeast(header[..8], 8, false) == 8)
        {
            long size = BinaryPrimitives.ReadUInt32BigEndian(header);
            var type = System.Text.Encoding.ASCII.GetString(header[4..8]);
            var read = 8;
            if (size == 1)
            {
                if (stream.ReadAtLeast(header[8..], 8, false) < 8) return false;
                size = BinaryPrimitives.ReadInt64BigEndian(header[8..]);
                read = 16;
            }
            if (type == "moof") return true;
            // Índice depois dos dados: também se corrige, para o vídeo começar logo
            if (type == "mdat") return !hasIndex;
            if (type == "moov") hasIndex = true;
            if (size < read) return false;
            stream.Seek(size - read, SeekOrigin.Current);
        }
        return false;
    }

    /// <summary>Reescreve o índice no início, sem recomprimir a imagem nem o som.</summary>
    public Task WriteIndexAsync(string source, string target, CancellationToken ct) =>
        RunAsync(_ffmpeg, ["-v", "error", "-y", "-i", source, "-map", "0:v:0", "-map", "0:a:0?", "-c", "copy",
            "-movflags", "+faststart", "-fflags", "+bitexact", "-f", "mp4", target], ct);

    private static async Task<string> RunAsync(string tool, string[] args, CancellationToken ct)
    {
        using var process = new Process();
        process.StartInfo = new ProcessStartInfo(tool, args) { RedirectStandardOutput = true, RedirectStandardError = true, UseShellExecute = false };
        try
        {
            process.Start();
        }
        catch (System.ComponentModel.Win32Exception)
        {
            throw new ImporterException($"{tool} não encontrado. Verifica Importer:FfmpegDirectory no importer.json.");
        }

        var output = process.StandardOutput.ReadToEndAsync(ct);
        var error = process.StandardError.ReadToEndAsync(ct);
        try
        {
            await process.WaitForExitAsync(ct);
        }
        catch (OperationCanceledException)
        {
            if (!process.HasExited) process.Kill(true);
            throw;
        }
        if (process.ExitCode != 0) throw new ImporterException($"{Path.GetFileName(tool)} falhou: {(await error).Trim()}");
        return await output;
    }
}
