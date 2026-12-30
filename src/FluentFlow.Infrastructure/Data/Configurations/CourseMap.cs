using FluentFlow.Core.Entities;
using FluentFlow.Infrastructure.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class CourseMap : IEntityTypeConfiguration<Course>
{
    public void Configure(EntityTypeBuilder<Course> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.ExternalId).HasMaxLength(100).IsRequired();
        builder.Property(p => p.Title).HasMaxLength(200).IsRequired();
        builder.Property(p => p.Language).HasMaxLength(10).IsRequired();
        builder.Property(p => p.NativeLanguage).HasMaxLength(10).IsRequired();

        // Reimportar actualiza o curso (o índice também serve a FK de UserId)
        builder.HasIndex(p => new { p.UserId, p.ExternalId }).IsUnique();

        // Restrict (como nos Decks) para evitar múltiplos caminhos de cascade até ao progresso
        builder.HasOne<ApplicationUser>()
            .WithMany()
            .HasForeignKey(p => p.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        // Os decks só têm soft delete, por isso a FK nunca bloqueia
        builder.HasOne(p => p.Deck)
            .WithMany()
            .HasForeignKey(p => p.DeckId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasMany(p => p.Units)
            .WithOne(p => p.Course)
            .HasForeignKey(p => p.CourseId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.ToTable(schema: "App", name: "Courses");
    }
}
