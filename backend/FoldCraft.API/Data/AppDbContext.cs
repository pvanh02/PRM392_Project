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
    public DbSet<MemoryReaction> MemoryReactions { get; set; }
    public DbSet<UserProgress> UserProgresses { get; set; }
    public DbSet<Follow> Follows { get; set; }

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

        // MemoryReaction - UserMemory (Many-to-One)
        modelBuilder.Entity<MemoryReaction>()
            .HasOne(mr => mr.UserMemory)
            .WithMany() // Can add collection to UserMemory if needed, omitted for simplicity
            .HasForeignKey(mr => mr.MemoryId)
            .OnDelete(DeleteBehavior.Cascade);

        // MemoryReaction - User (Many-to-One)
        modelBuilder.Entity<MemoryReaction>()
            .HasOne(mr => mr.User)
            .WithMany()
            .HasForeignKey(mr => mr.UserId)
            .OnDelete(DeleteBehavior.NoAction);

        // UserProgress - User (Many-to-One)
        modelBuilder.Entity<UserProgress>()
            .HasOne(up => up.User)
            .WithMany()
            .HasForeignKey(up => up.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        // UserProgress - OrigamiModel (Many-to-One)
        modelBuilder.Entity<UserProgress>()
            .HasOne(up => up.OrigamiModel)
            .WithMany()
            .HasForeignKey(up => up.ModelId)
            .OnDelete(DeleteBehavior.Cascade);

        // Follow - Follower (Many-to-One)
        modelBuilder.Entity<Follow>()
            .HasOne(f => f.Follower)
            .WithMany()
            .HasForeignKey(f => f.FollowerId)
            .OnDelete(DeleteBehavior.Cascade);

        // Follow - Following (Many-to-One)
        modelBuilder.Entity<Follow>()
            .HasOne(f => f.Following)
            .WithMany()
            .HasForeignKey(f => f.FollowingId)
            .OnDelete(DeleteBehavior.NoAction);

        // Unique index: a user can only follow another user once
        modelBuilder.Entity<Follow>()
            .HasIndex(f => new { f.FollowerId, f.FollowingId })
            .IsUnique();
    }
}
