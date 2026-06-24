using FoldCraft.API.Models;

namespace FoldCraft.API.Helpers;

public static class UrlHelperExtensions
{
    public static void ResolveImageUrls(this OrigamiModel model, string baseUrl)
    {
        if (model == null) return;

        if (!string.IsNullOrEmpty(model.ImageUrl) && model.ImageUrl.StartsWith("/"))
        {
            model.ImageUrl = $"{baseUrl}{model.ImageUrl}";
        }

        if (model.Steps != null)
        {
            foreach (var step in model.Steps)
            {
                if (!string.IsNullOrEmpty(step.ImageUrl) && step.ImageUrl.StartsWith("/"))
                {
                    step.ImageUrl = $"{baseUrl}{step.ImageUrl}";
                }
            }
        }
    }
}
