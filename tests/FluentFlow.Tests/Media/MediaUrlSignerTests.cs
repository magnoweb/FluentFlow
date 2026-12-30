using FluentAssertions;
using FluentFlow.Infrastructure.Services.Media;
using Microsoft.Extensions.Configuration;

namespace FluentFlow.Tests.Media;

public class MediaUrlSignerTests
{
    private const string MediaPath = "courses/user-1/u13/aula 01 - diálogo.mp4";

    private readonly FakeTime _time = new(new DateTimeOffset(2026, 1, 10, 12, 30, 0, TimeSpan.Zero));

    private MediaUrlSigner Signer(string key = "chave-de-teste-com-mais-de-32-caracteres") => new(
        new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { ["Jwt:Key"] = key })
            .Build(),
        _time);

    private static (long Exp, string Sig) Parse(string url)
    {
        var query = url[(url.IndexOf('?') + 1)..].Split('&').Select(p => p.Split('=', 2)).ToDictionary(p => p[0], p => p[1]);
        return (long.Parse(query["exp"]), query["sig"]);
    }

    [Fact]
    public void FreshLink_IsValid()
    {
        var (exp, sig) = Parse(Signer().CreateUrl(MediaPath));
        Signer().IsValid(MediaPath, exp, sig).Should().BeTrue();
    }

    [Fact]
    public void Link_EscapesPathSegments()
    {
        Signer().CreateUrl(MediaPath).Should().StartWith("media/courses/user-1/u13/aula%2001%20-%20di%C3%A1logo.mp4?");
    }

    [Fact]
    public void Link_IsStableWithinTheHour()
    {
        var first = Signer().CreateUrl(MediaPath);
        _time.Now = _time.Now.AddMinutes(20);
        Signer().CreateUrl(MediaPath).Should().Be(first);
    }

    [Fact]
    public void ExpiredLink_IsRejected()
    {
        var (exp, sig) = Parse(Signer().CreateUrl(MediaPath));

        _time.Now = _time.Now.AddHours(6);
        Signer().IsValid(MediaPath, exp, sig).Should().BeTrue("o link dura pelo menos 6 horas");

        _time.Now = _time.Now.AddHours(1);
        Signer().IsValid(MediaPath, exp, sig).Should().BeFalse();
    }

    [Fact]
    public void ChangedPathExpiryOrSignature_IsRejected()
    {
        var (exp, sig) = Parse(Signer().CreateUrl(MediaPath));

        Signer().IsValid("courses/user-2/u13/aula 01 - diálogo.mp4", exp, sig).Should().BeFalse();
        Signer().IsValid(MediaPath, exp + 3600, sig).Should().BeFalse();
        Signer().IsValid(MediaPath, exp, "x" + sig[1..]).Should().BeFalse();
        Signer().IsValid(MediaPath, exp, "não-é-base64").Should().BeFalse();
        Signer().IsValid(MediaPath, exp, null).Should().BeFalse();
    }

    [Fact]
    public void LinkFromAnotherKey_IsRejected()
    {
        var (exp, sig) = Parse(Signer("outra-chave-com-mais-de-32-caracteres!!").CreateUrl(MediaPath));
        Signer().IsValid(MediaPath, exp, sig).Should().BeFalse();
    }

    private sealed class FakeTime(DateTimeOffset now) : TimeProvider
    {
        public DateTimeOffset Now { get; set; } = now;
        public override DateTimeOffset GetUtcNow() => Now;
    }
}
