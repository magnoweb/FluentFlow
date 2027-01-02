using Microsoft.AspNetCore.Components.Forms;
using System.Net.Http.Json;
using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs.Auth;
using FluentFlow.Core.DTOs;
using FluentFlow.Core.Enums;

namespace FluentFlow.Web.Client.Services;

public class ApiClient(HttpClient http)
{
    public string? ApiBaseUrl => http.BaseAddress?.ToString();
    
    // ── Auth ──────────────────────────────────────────────────────────────────
    public Task<ApiResult<AuthResultDto>> RegisterAsync(RegisterDto dto) =>
        PostAsync<AuthResultDto>("api/auth/register", dto);

    public Task<ApiResult<AuthResultDto>> LoginAsync(LoginDto dto) =>
        PostAsync<AuthResultDto>("api/auth/login", dto);

    public Task<ApiResult<AuthResultDto>> RefreshAsync(RefreshTokenDto dto) => PostAsync<AuthResultDto>("api/auth/refresh", dto);

    public Task<ApiResult> LogoutAsync(RefreshTokenDto dto) =>
        PostVoidAsync("api/auth/logout", dto);

    // ── Profile ───────────────────────────────────────────────────────────────────
    public Task<ApiResult<UserProfileDto>> GetProfileAsync() => GetAsync<UserProfileDto>("api/auth/profile");

    public Task<ApiResult<UserProfileDto>> UpdateProfileAsync(UpdateProfileDto dto) => PutAsync<UserProfileDto>("api/auth/profile", dto);
    
    // ── Decks ─────────────────────────────────────────────────────────────────
    public Task<PagedResult<DeckDto>?> GetDecksAsync(int page = 1, int pageSize = 20) =>
        http.GetFromJsonAsync<PagedResult<DeckDto>>($"api/decks?page={page}&pageSize={pageSize}");

    public Task<DeckDto?> GetDeckAsync(Guid id) =>
        http.GetFromJsonAsync<DeckDto>($"api/decks/{id}");

    public Task<ApiResult<DeckDto>> CreateDeckAsync(CreateDeckDto dto) =>
        PostAsync<DeckDto>("api/decks", dto);

    public Task<ApiResult<DeckDto>> UpdateDeckAsync(Guid id, UpdateDeckDto dto) =>
        PutAsync<DeckDto>($"api/decks/{id}", dto);

    public Task<ApiResult> DeleteDeckAsync(Guid id) =>
        DeleteAsync($"api/decks/{id}");

    // ── Cards ─────────────────────────────────────────────────────────────────
    public Task<PagedResult<CardDto>?> GetCardsAsync(Guid deckId, int page = 1, int pageSize = 20, string? search = null)
    {
        var url = $"api/decks/{deckId}/cards?page={page}&pageSize={pageSize}";
        if (!string.IsNullOrWhiteSpace(search))
            url += $"&search={Uri.EscapeDataString(search)}";
        return http.GetFromJsonAsync<PagedResult<CardDto>>(url);
    }

    public Task<ApiResult<CardDto>> CreateCardAsync(Guid deckId, CreateCardDto dto) =>
        PostAsync<CardDto>($"api/decks/{deckId}/cards", dto);

    public Task<ApiResult<CardDto>> UpdateCardAsync(Guid deckId, Guid cardId, UpdateCardDto dto) =>
        PutAsync<CardDto>($"api/decks/{deckId}/cards/{cardId}", dto);

    public Task<ApiResult> DeleteCardAsync(Guid deckId, Guid cardId) =>
        DeleteAsync($"api/decks/{deckId}/cards/{cardId}");
    
    // ── Card Audio ────────────────────────────────────────────────────────────────
    public async Task<ApiResult<CardAudioDto>> UploadCardAudioAsync(Guid deckId, Guid cardId, UploadFileDto file)
    {
        try
        {
            using var content  = new MultipartFormDataContent();
            using var byteContent = new ByteArrayContent(file.Bytes);
            
            byteContent.Headers.ContentType = new System.Net.Http.Headers.MediaTypeHeaderValue(file.ContentType);
            content.Add(byteContent, "file", file.FileName);

            var response = await http.PostAsync($"api/decks/{deckId}/cards/{cardId}/audio", content);
            return await ParseAsync<CardAudioDto>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<CardAudioDto>.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    public async Task<ApiResult> DeleteCardAudioAsync(Guid deckId, Guid cardId)
    {
        try
        {
            var response = await http.DeleteAsync($"api/decks/{deckId}/cards/{cardId}/audio");
            return response.IsSuccessStatusCode
                ? ApiResult.Ok()
                : ApiResult.Fail(await ReadErrorAsync(response));
        }
        catch (Exception ex)
        {
            return ApiResult.Fail($"Erro de ligação: {ex.Message}");
        }
    }
    
    // ── Batch ─────────────────────────────────────────────────────────────────────
    public async Task<ApiResult<Guid>> UploadBatchAsync(Guid deckId, MultipartFormDataContent content)
    {
        try
        {
            var response = await http.PostAsync($"api/batch/upload/{deckId}", content);
            if (!response.IsSuccessStatusCode)
            {
                var err = await ReadErrorAsync(response);
                return ApiResult<Guid>.Fail(err);
            }
            var result = await response.Content.ReadFromJsonAsync<UploadBatchResponse>();
            return ApiResult<Guid>.Ok(result!.JobId);
        }
        catch (Exception ex)
        {
            return ApiResult<Guid>.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    public Task<BatchJobDto?> GetJobAsync(Guid jobId) =>
        http.GetFromJsonAsync<BatchJobDto>($"api/batch/jobs/{jobId}/status");

    private record UploadBatchResponse(Guid JobId);

    // ── Study ─────────────────────────────────────────────────────────────────
    public Task<StudyPlanDto?> GetPlanAsync(Guid deckId, StudyMode mode) =>
        http.GetFromJsonAsync<StudyPlanDto>($"api/study/plan/{deckId}?mode={mode}");

    public Task<DashboardDto?> GetDashboardAsync(Guid deckId) =>
        http.GetFromJsonAsync<DashboardDto>($"api/study/dashboard/{deckId}");

    /// <summary>Sessão em aberto que pode ser retomada para este deck+modo (null se não houver).</summary>
    public async Task<ResumableSessionDto?> GetResumableSessionAsync(Guid deckId, StudyMode mode)
    {
        // A API devolve corpo vazio quando não há sessão para retomar.
        using var response = await http.GetAsync($"api/study/resumable/{deckId}?mode={mode}");
        response.EnsureSuccessStatusCode();
        var body = await response.Content.ReadAsStringAsync();
        return string.IsNullOrWhiteSpace(body) || body.Trim() == "null"
            ? null
            : System.Text.Json.JsonSerializer.Deserialize<ResumableSessionDto>(body,
                new System.Text.Json.JsonSerializerOptions(System.Text.Json.JsonSerializerDefaults.Web));
    }

    public async Task<ApiResult<Guid>> StartSessionAsync(StartSessionDto dto)
    {
        var result = await PostAsync<StartSessionResponse>("api/study/start", dto);
        if (!result.Success) return ApiResult<Guid>.Fail(result.Error);
        return ApiResult<Guid>.Ok(result.Value!.SessionId);
    }
    
    public string GetAudioUrl(string path) => path.StartsWith("http") ? path : $"{http.BaseAddress}uploads/{path}";

    public Task<ApiResult> SubmitReviewAsync(SubmitReviewDto dto) => PostVoidAsync("api/study/review", dto);

    public Task<ApiResult<SessionResultDto>> EndSessionAsync(Guid sessionId) =>
        PostAsync<SessionResultDto>($"api/study/end/{sessionId}", new { });

    public Task<PagedResult<StudySessionListDto>?> GetSessionsAsync(int page = 1, int pageSize = 20, string? modeFilter = null)
    {
        var qs = $"api/study/sessions?page={page}&pageSize={pageSize}";
        if (modeFilter is not null) qs += $"&mode={modeFilter}";
        return http.GetFromJsonAsync<PagedResult<StudySessionListDto>>(qs);
    }

    public Task<StudySessionDetailDto?> GetSessionDetailAsync(Guid id) =>
        http.GetFromJsonAsync<StudySessionDetailDto>($"api/study/sessions/{id}");
    
    // ── Transcrição (Speaking mode) ───────────────────────────────────────────────
    public async Task<ApiResult<TranscribeResultDto>> TranscribeAudioAsync(string audioBase64, string extension, string originalText, Guid deckId)
    {
        // Buscar idioma do deck
        var deck = await GetDeckAsync(deckId);
        if (deck is null)
            return ApiResult<TranscribeResultDto>.Fail("Deck não encontrado.");

        return await PostAsync<TranscribeResultDto>("api/study/transcribe", new TranscribeRequestDto(audioBase64, extension, originalText, deck.Language));
    }

    // ── Logs ──────────────────────────────────────────────────────────────────────
    public Task<PagedResult<LogDto>?> GetLogsAsync(LogFilterDto filter)
    {
        var qs = $"api/logs?page={filter.Page}&pageSize={filter.PageSize}";
        if (!string.IsNullOrEmpty(filter.Level))   qs += $"&level={filter.Level}";
        if (!string.IsNullOrEmpty(filter.Search))  qs += $"&search={Uri.EscapeDataString(filter.Search)}";
        if (filter.DateFrom.HasValue) qs += $"&dateFrom={filter.DateFrom:yyyy-MM-dd}";
        if (filter.DateTo.HasValue)   qs += $"&dateTo={filter.DateTo:yyyy-MM-dd}";
        return http.GetFromJsonAsync<PagedResult<LogDto>>(qs);
    }

    public Task<LogDetailDto?> GetLogAsync(int id) => http.GetFromJsonAsync<LogDetailDto>($"api/logs/{id}");
    
    // ── Admin ─────────────────────────────────────────────────────────────────────
    public Task<PagedResult<AdminUserListDto>?> GetAdminUsersAsync(int page = 1, int pageSize = 20, string? search = null)
    {
        var qs = $"api/admin/users?page={page}&pageSize={pageSize}";
        if (!string.IsNullOrEmpty(search)) qs += $"&search={Uri.EscapeDataString(search)}";
        return http.GetFromJsonAsync<PagedResult<AdminUserListDto>>(qs);
    }

    public Task<AdminUserDetailDto?> GetAdminUserDetailAsync(Guid id) =>
        http.GetFromJsonAsync<AdminUserDetailDto>($"api/admin/users/{id}");

    public Task<PagedResult<AccessLogDto>?> GetAccessLogsAsync(AccessLogFilterDto filter)
    {
        var qs = $"api/admin/access-logs?page={filter.Page}&pageSize={filter.PageSize}";
        if (filter.UserId.HasValue)    qs += $"&userId={filter.UserId}";
        if (!string.IsNullOrEmpty(filter.Platform)) qs += $"&platform={filter.Platform}";
        if (filter.DateFrom.HasValue)  qs += $"&dateFrom={filter.DateFrom:yyyy-MM-dd}";
        if (filter.DateTo.HasValue)    qs += $"&dateTo={filter.DateTo:yyyy-MM-dd}";
        return http.GetFromJsonAsync<PagedResult<AccessLogDto>>(qs);
    }
    
    // ── Podcasts ──────────────────────────────────────────────────────────────────
    public Task<ApiResult<PodcastLibraryDto>> GetPodcastLibraryAsync() =>
        GetAsync<PodcastLibraryDto>("api/podcasts");

    public Task<ApiResult<PodcastEpisodeDetailDto>> GetPodcastEpisodeAsync(string id) =>
        GetAsync<PodcastEpisodeDetailDto>($"api/podcasts/{Uri.EscapeDataString(id)}");

    public Task<ApiResult<PodcastProgressDto>> UpdatePodcastProgressAsync(string id, int positionMs, bool completed) =>
        PutAsync<PodcastProgressDto>($"api/podcasts/{Uri.EscapeDataString(id)}/progress",
            new UpdatePodcastProgressDto { PositionMs = positionMs, Completed = completed });

    public async Task<ApiResult<PodcastProgressDto>> ResetPodcastProgressAsync(string id)
    {
        try
        {
            var response = await http.DeleteAsync($"api/podcasts/{Uri.EscapeDataString(id)}/progress");
            return await ParseAsync<PodcastProgressDto>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<PodcastProgressDto>.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    public Task<ApiResult<PodcastProgressDto>> SetPodcastFavoriteAsync(string id, bool isFavorite) =>
        PutAsync<PodcastProgressDto>($"api/podcasts/{Uri.EscapeDataString(id)}/favorite",
            new SetPodcastFavoriteDto { IsFavorite = isFavorite });

    /// <summary>Envia um episódio (transcrição + áudio [+ versão lenta]). Substitui se o id do gerador já existir.</summary>
    public async Task<ApiResult<PodcastUploadResultDto>> UploadPodcastAsync(
        IBrowserFile transcript, IBrowserFile audio, IBrowserFile? slowAudio, long maxFileSize)
    {
        try
        {
            using var content = new MultipartFormDataContent();
            AddFile(content, "transcript", transcript, maxFileSize, "application/json");
            AddFile(content, "audio", audio, maxFileSize, "audio/mpeg");
            if (slowAudio is not null) AddFile(content, "slowAudio", slowAudio, maxFileSize, "audio/mpeg");

            var response = await http.PostAsync("api/podcasts", content);
            return await ParseAsync<PodcastUploadResultDto>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<PodcastUploadResultDto>.Fail($"Erro de ligação: {ex.Message}");
        }

        static void AddFile(MultipartFormDataContent content, string name, IBrowserFile file, long max, string fallbackType)
        {
            var part = new StreamContent(file.OpenReadStream(max));
            part.Headers.ContentType = new System.Net.Http.Headers.MediaTypeHeaderValue(
                string.IsNullOrWhiteSpace(file.ContentType) ? fallbackType : file.ContentType);
            content.Add(part, name, file.Name);
        }
    }

    public Task<ApiResult> DeletePodcastAsync(string id) =>
        DeleteAsync($"api/podcasts/{Uri.EscapeDataString(id)}");

    /// <summary>URL absoluto de um ficheiro de podcast (o caminho vem relativo da API).</summary>
    public string GetPodcastAudioUrl(string path) =>
        path.StartsWith("http", StringComparison.OrdinalIgnoreCase) ? path : $"{http.BaseAddress}{path.TrimStart('/')}";

    // ── Cursos ────────────────────────────────────────────────────────────────
    public Task<ApiResult<List<CourseListItemDto>>> GetCoursesAsync() =>
        GetAsync<List<CourseListItemDto>>("api/courses");

    public Task<ApiResult<CourseMapDto>> GetCourseMapAsync(Guid id) =>
        GetAsync<CourseMapDto>($"api/courses/{id}");

    public Task<ApiResult<LessonDetailDto>> GetLessonAsync(Guid id) =>
        GetAsync<LessonDetailDto>($"api/courses/lessons/{id}");

    public Task<ApiResult<LessonProgressDto>> UpdateLessonProgressAsync(Guid id, UpdateLessonProgressDto dto) =>
        PutAsync<LessonProgressDto>($"api/courses/lessons/{id}/progress", dto);

    public Task<ApiResult<LessonPhraseDto>> UpdateLessonPhraseAsync(Guid id, UpdateLessonPhraseDto dto) =>
        PatchAsync<LessonPhraseDto>($"api/courses/phrases/{id}", dto);

    public Task<ApiResult<AddPhrasesResultDto>> AddPhrasesToDeckAsync(Guid courseId, IEnumerable<Guid> phraseIds) =>
        PostAsync<AddPhrasesResultDto>($"api/courses/{courseId}/cards", new AddPhrasesDto { PhraseIds = [.. phraseIds] });

    public Task<ApiResult<DrillRoundDto>> GetDrillRoundAsync(Guid unitId, Guid? lessonId) =>
        GetAsync<DrillRoundDto>($"api/courses/units/{unitId}/drill{(lessonId is null ? "" : $"?lessonId={lessonId}")}");

    public Task<ApiResult> RecordDrillAsync(Guid phraseId, bool wasOnTime) =>
        PostVoidAsync($"api/courses/phrases/{phraseId}/drill", new RecordDrillDto { WasOnTime = wasOnTime });

    public Task<ApiResult<QuizOverviewDto>> GetQuizOverviewAsync(Guid unitId) =>
        GetAsync<QuizOverviewDto>($"api/courses/units/{unitId}/quiz");

    public Task<ApiResult<QuizAttemptDto>> StartQuizAsync(Guid unitId, bool includeSpeaking) =>
        PostAsync<QuizAttemptDto>($"api/courses/units/{unitId}/quiz", new StartQuizDto { IncludeSpeaking = includeSpeaking });

    public Task<ApiResult<QuizAttemptDto>> GetQuizAsync(Guid attemptId) =>
        GetAsync<QuizAttemptDto>($"api/courses/quiz/{attemptId}");

    public Task<ApiResult<QuizResultDto>> AnswerQuizAsync(Guid questionId, string answer) =>
        PostAsync<QuizResultDto>($"api/courses/quiz/questions/{questionId}/answer", new AnswerQuizDto { Answer = answer });

    public Task<ApiResult<QuizResultDto>> AnswerQuizSpeechAsync(Guid questionId, string audioBase64, string extension) =>
        PostAsync<QuizResultDto>($"api/courses/quiz/questions/{questionId}/speech", new AnswerQuizSpeechDto { AudioBase64 = audioBase64, Extension = extension });

    public Task<ApiResult<QuizResultDto>> AcceptQuizAnswerAsync(Guid questionId) =>
        PostAsync<QuizResultDto>($"api/courses/quiz/questions/{questionId}/accept", new { });

    public Task<ApiResult<QuizAttemptDto>> FinishQuizAsync(Guid attemptId) =>
        PostAsync<QuizAttemptDto>($"api/courses/quiz/{attemptId}/finish", new { });

    /// <summary>URL absoluto de um link temporário de mídia (vem relativo da API).</summary>
    public string GetMediaUrl(string path) => $"{http.BaseAddress}{path.TrimStart('/')}";

    // ── Core HTTP helpers ─────────────────────────────────────────────────────
    private async Task<ApiResult<T>> GetAsync<T>(string url)
    {
        try
        {
            var response = await http.GetAsync(url);
            return await ParseAsync<T>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<T>.Fail($"Erro de ligação: {ex.Message}");
        }
    }
    private async Task<ApiResult<T>> PostAsync<T>(string url, object body)
    {
        try
        {
            var response = await http.PostAsJsonAsync(url, body);
            return await ParseAsync<T>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<T>.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    private async Task<ApiResult<T>> PutAsync<T>(string url, object body)
    {
        try
        {
            var response = await http.PutAsJsonAsync(url, body);
            return await ParseAsync<T>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<T>.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    private async Task<ApiResult<T>> PatchAsync<T>(string url, object body)
    {
        try
        {
            var response = await http.PatchAsJsonAsync(url, body);
            return await ParseAsync<T>(response);
        }
        catch (Exception ex)
        {
            return ApiResult<T>.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    private async Task<ApiResult> PostVoidAsync(string url, object body)
    {
        try
        {
            var response = await http.PostAsJsonAsync(url, body);
            if (response.IsSuccessStatusCode) return ApiResult.Ok();
            var err = await ReadErrorAsync(response);
            return ApiResult.Fail(err);
        }
        catch (Exception ex)
        {
            return ApiResult.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    private async Task<ApiResult> DeleteAsync(string url)
    {
        try
        {
            var response = await http.DeleteAsync(url);
            if (response.IsSuccessStatusCode) return ApiResult.Ok();
            var err = await ReadErrorAsync(response);
            return ApiResult.Fail(err);
        }
        catch (Exception ex)
        {
            return ApiResult.Fail($"Erro de ligação: {ex.Message}");
        }
    }

    private static async Task<ApiResult<T>> ParseAsync<T>(HttpResponseMessage response)
    {
        if (response.IsSuccessStatusCode)
        {
            var value = await response.Content.ReadFromJsonAsync<T>();
            return ApiResult<T>.Ok(value!);
        }
        var error = await ReadErrorAsync(response);
        return ApiResult<T>.Fail(error);
    }

    // Lê a mensagem de erro da API (campo "error" ou texto raw)
    private static async Task<string> ReadErrorAsync(HttpResponseMessage response)
    {
        try
        {
            var body = await response.Content.ReadFromJsonAsync<ApiErrorResponse>();
            return body?.Error
                ?? $"Erro {(int)response.StatusCode}: {response.ReasonPhrase}";
        }
        catch
        {
            return $"Erro {(int)response.StatusCode}: {response.ReasonPhrase}";
        }
    }

    private record ApiErrorResponse(string? Error);
    private record StartSessionResponse(Guid SessionId);
}