using FluentFlow.Core.Common;
using FluentFlow.Core.DTOs;
using Microsoft.AspNetCore.Components;
using MudBlazor;

namespace FluentFlow.Web.Client.Components.Pages.Courses;

/// <summary>Aspecto comum das páginas de cursos.</summary>
public static class CourseUi
{
    /// <summary>Nota (%) a partir da qual a unidade está dominada.</summary>
    public const int QuizPass = 80;

    public static string TypeIcon(string type) => type switch
    {
        "Dialogue" => Icons.Material.Filled.Forum,
        "Grammar" => Icons.Material.Filled.MenuBook,
        "Pronunciation" => Icons.Material.Filled.RecordVoiceOver,
        "NativeTalk" => Icons.Material.Filled.Public,
        "PhrasalVerbs" => Icons.Material.Filled.Extension,
        "Drill" => Icons.Material.Filled.Bolt,
        "WrapUp" => Icons.Material.Filled.TaskAlt,
        _ => Icons.Material.Filled.PlayLesson
    };

    public static string TypeKey(string type) => $"Courses.Type.{type}";

    public static string FormatTime(int ms)
    {
        var time = TimeSpan.FromMilliseconds(Math.Max(ms, 0));
        return time.TotalHours >= 1 ? time.ToString(@"h\:mm\:ss") : time.ToString(@"m\:ss");
    }

    public static double Percent(int done, int total) => total == 0 ? 0 : 100.0 * done / total;

    public static string LessonUrl(Guid id) => $"/courses/lessons/{id}";
    public static string UnitUrl(Guid courseId, int unit) => $"/courses/{courseId}/units/{unit}";

    /// <summary>Aviso depois de levar frases para o deck, com atalho para o abrir.</summary>
    public static void ShowAdded(ISnackbar snackbar, NavigationManager nav, AddPhrasesResultDto result)
    {
        var text = result.Added switch
        {
            0 => LocalizationHelper.Get("Courses.Deck.AlreadyThere"),
            1 => LocalizationHelper.Get("Courses.Deck.AddedOne"),
            _ => LocalizationHelper.Get("Courses.Deck.Added", result.Added)
        };
        snackbar.Add(text, result.Added > 0 ? Severity.Success : Severity.Info, options =>
        {
            if (result.DeckId is not { } deckId) return;
            options.Action = LocalizationHelper.Get("Courses.Deck.OpenShort");
            options.OnClick = _ =>
            {
                nav.NavigateTo($"/decks/{deckId}");
                return Task.CompletedTask;
            };
        });
    }
}
