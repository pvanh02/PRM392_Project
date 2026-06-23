using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class Bookmark
{
    public int UserId { get; set; }
    
    [JsonIgnore]
    public User? User { get; set; }

    public int ModelId { get; set; }
    
    public OrigamiModel? OrigamiModel { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
