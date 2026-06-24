using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class MemoryReaction
{
    [Key]
    public int Id { get; set; }

    public int MemoryId { get; set; }

    [JsonIgnore]
    public UserMemory? UserMemory { get; set; }

    public int UserId { get; set; }

    [JsonIgnore]
    public User? User { get; set; }

    [Required]
    [MaxLength(10)]
    public string ReactionType { get; set; } = "Like"; // "Like", "Heart"

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
