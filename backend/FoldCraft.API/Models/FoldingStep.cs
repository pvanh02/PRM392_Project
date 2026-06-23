using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoldCraft.API.Models;

public class FoldingStep
{
    [Key]
    public int Id { get; set; }

    public int ModelId { get; set; }

    [JsonIgnore]
    public OrigamiModel? OrigamiModel { get; set; }

    public int StepNumber { get; set; }

    [Required]
    public string Description { get; set; } = string.Empty;

    [Required]
    public string ImageUrl { get; set; } = string.Empty;
}
