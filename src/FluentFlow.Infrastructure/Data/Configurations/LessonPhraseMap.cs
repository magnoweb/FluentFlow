using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class LessonPhraseMap : IEntityTypeConfiguration<LessonPhrase>
{
    public void Configure(EntityTypeBuilder<LessonPhrase> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.ExternalId).HasMaxLength(100).IsRequired();
        // Mesmo limite de Card.Front e Card.Back
        builder.Property(p => p.Text).HasMaxLength(1000).IsRequired();
        builder.Property(p => p.Translation).HasMaxLength(1000);
        builder.Property(p => p.AudioPath).HasMaxLength(500);
        builder.Property(p => p.GroupKey).HasMaxLength(100);
        builder.Property(p => p.Source).HasConversion<string>().HasMaxLength(20).IsRequired();

        builder.HasIndex(p => new { p.LessonId, p.ExternalId }).IsUnique();

        builder.ToTable(schema: "App", name: "LessonPhrases");
    }
}
