namespace FluentFlow.CourseImporter.Models;

/// <summary>Secção "Importer" do importer.json. Os caminhos relativos partem da pasta do projecto.</summary>
public class ImporterSettings
{
    public string CourseFile { get; set; } = "Input/course-config.json";
    public string OutputDirectory { get; set; } = "Output";
    public string CacheDirectory { get; set; } = "Cache";
    public string CorrectionsDirectory { get; set; } = "Input/corrections";
    public string FfmpegDirectory { get; set; } = "";
    public string WhisperModel { get; set; } = "";

    // Com e-mail, a quota diária do MyMemory é maior
    public string MyMemoryEmail { get; set; } = "";
    // Variante pedida ao MyMemory. Os PDFs do curso estão em português do Brasil.
    public string TranslationLanguage { get; set; } = "pt-BR";

    public string ApiBaseUrl { get; set; } = "";
    // Pasta App_Data/Courses de uma API na mesma máquina. Vazio = os ficheiros vão por FTP.
    public string ApiMediaRoot { get; set; } = "";
}
