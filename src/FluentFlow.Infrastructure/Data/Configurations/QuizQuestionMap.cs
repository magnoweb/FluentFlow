using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class QuizQuestionMap : IEntityTypeConfiguration<QuizQuestion>
{
    public void Configure(EntityTypeBuilder<QuizQuestion> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.Kind).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(p => p.Text).HasMaxLength(1000).IsRequired();
        builder.Property(p => p.Translation).HasMaxLength(1000).IsRequired();
        builder.Property(p => p.Answer).HasMaxLength(1000);

        builder.HasIndex(p => new { p.AttemptId, p.SortOrder }).IsUnique();

        // PhraseId não tem chave externa de propósito: ver QuizQuestion.PhraseId

        builder.ToTable(schema: "App", name: "QuizQuestions");
    }
}
