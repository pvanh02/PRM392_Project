using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class OrigamiModel
{
    [Key]
    public int Id { get; set; }

    [Required]
    [MaxLength(100)]
    public string Title { get; set; } = string.Empty;

    [Required]
    [MaxLength(20)]
    public string Difficulty { get; set; } = "Dễ"; // Dễ, Trung bình, Khó

    [Required]
    [MaxLength(20)]
    public string Duration { get; set; } = "10 phút";

    public int StepsCount { get; set; }

    [Required]
    public string ImageUrl { get; set; } = string.Empty;

    public double Rating { get; set; } = 5.0;

    // Relationships
    public ICollection<FoldingStep> Steps { get; set; } = new List<FoldingStep>();

    [JsonIgnore]
    public ICollection<Bookmark> Bookmarks { get; set; } = new List<Bookmark>();

    [JsonIgnore]
    public ICollection<UserMemory> UserMemories { get; set; } = new List<UserMemory>();
}
