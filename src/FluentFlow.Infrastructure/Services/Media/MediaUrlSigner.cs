using System.Buffers.Text;
using System.Security.Cryptography;
using System.Text;
using FluentFlow.Core.Interfaces;
using Microsoft.Extensions.Configuration;

namespace FluentFlow.Infrastructure.Services.Media;

/// <summary>
/// Assina os links de mídia com HMAC-SHA256 (caminho + expiração).
/// A chave é derivada de Jwt:Key, por isso não é preciso configurar um segredo novo;
/// trocar Jwt:Key invalida os links já emitidos.
/// Opcional: Media:LinkLifetimeHours (por omissão, 6).
/// </summary>
public class MediaUrlSigner : IMediaUrlSigner
{
    private const string KeyPurpose = "FluentFlow.Media.v1";
    private const int DefaultLifetimeHours = 6;
    private const int SecondsPerHour = 3600;

    private readonly byte[] _key;
    private readonly int _lifetimeHours;
    private readonly TimeProvider _time;

    public MediaUrlSigner(IConfiguration config, TimeProvider time)
    {
        var secret = config["Jwt:Key"];
        if (string.IsNullOrWhiteSpace(secret))
            throw new InvalidOperationException("Jwt:Key não está configurada.");

        // Chave própria: uma assinatura de mídia nunca serve como assinatura de JWT, nem o contrário
        _key = HMACSHA256.HashData(Encoding.UTF8.GetBytes(secret), Encoding.UTF8.GetBytes(KeyPurpose));
        _lifetimeHours = int.TryParse(config["Media:LinkLifetimeHours"], out var hours) && hours > 0
            ? hours
            : DefaultLifetimeHours;
        _time = time;
    }

    public string CreateUrl(string path)
    {
        // Arredonda para a hora seguinte: o link fica igual durante a hora e o browser aproveita a cache
        var now = _time.GetUtcNow().ToUnixTimeSeconds();
        var expiresAt = (now / SecondsPerHour + 1 + _lifetimeHours) * SecondsPerHour;

        var encodedPath = string.Join('/', path.Split('/').Select(Uri.EscapeDataString));
        return $"media/{encodedPath}?exp={expiresAt}&sig={Base64Url.EncodeToString(Sign(path, expiresAt))}";
    }

    public bool IsValid(string path, long expiresAtUnix, string? signature)
    {
        if (string.IsNullOrEmpty(signature) || expiresAtUnix <= _time.GetUtcNow().ToUnixTimeSeconds())
            return false;

        var expected = Base64Url.EncodeToString(Sign(path, expiresAtUnix));
        return CryptographicOperations.FixedTimeEquals(
            Encoding.UTF8.GetBytes(expected), Encoding.UTF8.GetBytes(signature));
    }

    private byte[] Sign(string path, long expiresAt) =>
        HMACSHA256.HashData(_key, Encoding.UTF8.GetBytes($"{expiresAt}\n{path}"));
}
