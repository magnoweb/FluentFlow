using FluentFlow.Core.Entities;
using FluentFlow.Infrastructure.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace FluentFlow.Infrastructure.Data.Configurations;

public class DrillAttemptMap : IEntityTypeConfiguration<DrillAttempt>
{
    public void Configure(EntityTypeBuilder<DrillAttempt> builder)
    {
        builder.HasKey(p => p.Id);

        builder.HasIndex(p => new { p.UserId, p.PhraseId });

        builder.HasOne<ApplicationUser>()
            .WithMany()
            .HasForeignKey(p => p.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(p => p.Phrase)
            .WithMany()
            .HasForeignKey(p => p.PhraseId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.ToTable(schema: "App", name: "DrillAttempts");
    }
}
