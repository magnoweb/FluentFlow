using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class CourseLessonMap : IEntityTypeConfiguration<CourseLesson>
{
    public void Configure(EntityTypeBuilder<CourseLesson> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.ExternalId).HasMaxLength(100).IsRequired();
        builder.Property(p => p.Type).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(p => p.Title).HasMaxLength(200).IsRequired();

        builder.HasIndex(p => new { p.UnitId, p.ExternalId }).IsUnique();

        builder.HasMany(p => p.Assets)
            .WithOne(p => p.Lesson)
            .HasForeignKey(p => p.LessonId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(p => p.Phrases)
            .WithOne(p => p.Lesson)
            .HasForeignKey(p => p.LessonId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(p => p.Progress)
            .WithOne(p => p.Lesson)
            .HasForeignKey(p => p.LessonId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.ToTable(schema: "App", name: "CourseLessons");
    }
}
