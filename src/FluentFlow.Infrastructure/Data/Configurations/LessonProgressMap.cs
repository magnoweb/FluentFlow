using FluentFlow.Core.Entities;
using FluentFlow.Infrastructure.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class LessonProgressMap : IEntityTypeConfiguration<LessonProgress>
{
    public void Configure(EntityTypeBuilder<LessonProgress> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.Notes).HasMaxLength(4000);

        // Um registo por utilizador/aula (o índice também serve a FK de UserId)
        builder.HasIndex(p => new { p.UserId, p.LessonId }).IsUnique();

        builder.HasOne<ApplicationUser>()
            .WithMany()
            .HasForeignKey(p => p.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        // A relação com CourseLesson (cascade) está em CourseLessonMap

        builder.ToTable(schema: "App", name: "LessonProgress");
    }
}
