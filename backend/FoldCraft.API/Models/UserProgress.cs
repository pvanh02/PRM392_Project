using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class UserProgress
{
    [Key]
    public int Id { get; set; }

    public int UserId { get; set; }
    
    [JsonIgnore]
    public User? User { get; set; }

    public int ModelId { get; set; }
    
    [JsonIgnore]
    public OrigamiModel? OrigamiModel { get; set; }

    public int CurrentStepIndex { get; set; }

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
