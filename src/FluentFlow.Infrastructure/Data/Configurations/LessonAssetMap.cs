using FluentFlow.Core.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class LessonAssetMap : IEntityTypeConfiguration<LessonAsset>
{
    public void Configure(EntityTypeBuilder<LessonAsset> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.Kind).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(p => p.StoragePath).HasMaxLength(500).IsRequired();
        builder.Property(p => p.Sha256).HasMaxLength(64).IsRequired();

        builder.HasIndex(p => new { p.LessonId, p.StoragePath }).IsUnique();

        builder.ToTable(schema: "App", name: "LessonAssets");
    }
}
