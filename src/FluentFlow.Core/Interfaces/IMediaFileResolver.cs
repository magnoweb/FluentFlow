namespace FluentFlow.Core.Interfaces;

/// <summary>Localiza no disco os ficheiros de mídia privada (App_Data/Courses, fora de /uploads).</summary>
public interface IMediaFileResolver
{
    /// <summary>Ficheiro e content type, ou null se não existir, sair da pasta de mídia ou tiver uma extensão não permitida.</summary>
    MediaFile? Resolve(string path);

    /// <summary>Apaga uma pasta e tudo o que contém. Ignora caminhos fora da pasta de mídia ou inexistentes.</summary>
    void DeleteFolder(string path);
}

public sealed record MediaFile(string FullPath, string ContentType);
