using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class UserMemory
{
    [Key]
    public int Id { get; set; }

    public int UserId { get; set; }

    [JsonIgnore]
    public User? User { get; set; }

    [Required]
    [MaxLength(20)]
    public string Month { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string Title { get; set; } = string.Empty;

    [Required]
    public string Description { get; set; } = string.Empty;

    [Required]
    public string ImageUrl { get; set; } = string.Empty;

    public int? ModelId { get; set; }
    
    public OrigamiModel? OrigamiModel { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
