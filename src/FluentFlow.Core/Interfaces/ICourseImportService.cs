using FluentFlow.Core.DTOs;

namespace FluentFlow.Core.Interfaces;

public interface ICourseImportService
{
    /// <summary>
    /// Pasta do utilizador dentro de App_Data/Courses. Cada curso ocupa uma subpasta com o seu id.
    /// </summary>
    string GetUploadFolder(Guid userId);

    /// <summary>
    /// Cria ou actualiza uma unidade a partir do course.json, depois de confirmar que os ficheiros
    /// enviados por FTP estão completos. Tudo ou nada: com qualquer erro, não grava.
    /// </summary>
    Task<CourseImportResultDto> ImportUnitAsync(CourseManifestDto manifest, Guid userId, CancellationToken ct = default);
}
