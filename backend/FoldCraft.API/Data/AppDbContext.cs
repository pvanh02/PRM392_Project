using Microsoft.EntityFrameworkCore;
using FoldCraft.API.Models;

namespace FoldCraft.API.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    public DbSet<User> Users { get; set; }
    public DbSet<OrigamiModel> OrigamiModels { get; set; }
    public DbSet<FoldingStep> FoldingSteps { get; set; }
    public DbSet<Bookmark> Bookmarks { get; set; }
    public DbSet<UserMemory> UserMemories { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Configure Composite Key for Bookmark
        modelBuilder.Entity<Bookmark>()
            .HasKey(b => new { b.UserId, b.ModelId });

        // Bookmark - User (Many-to-One)
        modelBuilder.Entity<Bookmark>()
            .HasOne(b => b.User)
            .WithMany(u => u.Bookmarks)
            .HasForeignKey(b => b.UserId);

        // Bookmark - OrigamiModel (Many-to-One)
        modelBuilder.Entity<Bookmark>()
            .HasOne(b => b.OrigamiModel)
            .WithMany(m => m.Bookmarks)
            .HasForeignKey(b => b.ModelId);

        // UserMemory - User (Many-to-One)
        modelBuilder.Entity<UserMemory>()
            .HasOne(m => m.User)
            .WithMany(u => u.UserMemories)
            .HasForeignKey(m => m.UserId);

        // UserMemory - OrigamiModel (Many-to-One, optional nullable link)
        modelBuilder.Entity<UserMemory>()
            .HasOne(m => m.OrigamiModel)
            .WithMany(o => o.UserMemories)
            .HasForeignKey(m => m.ModelId)
            .OnDelete(DeleteBehavior.SetNull);

        // FoldingStep - OrigamiModel (Many-to-One)
        modelBuilder.Entity<FoldingStep>()
            .HasOne(f => f.OrigamiModel)
            .WithMany(o => o.Steps)
            .HasForeignKey(f => f.ModelId);
    }
}
