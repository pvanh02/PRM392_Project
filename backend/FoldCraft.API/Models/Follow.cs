using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class Follow
{
    [Key]
    public int Id { get; set; }

    public int FollowerId { get; set; }

    [JsonIgnore]
    public User? Follower { get; set; }

    public int FollowingId { get; set; }

    [JsonIgnore]
    public User? Following { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
