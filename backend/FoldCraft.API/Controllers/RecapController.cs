using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FoldCraft.API.Data;
using FoldCraft.API.Models;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
using FoldCraft.API.Helpers;

namespace FoldCraft.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class RecapController : ControllerBase
{
    private readonly AppDbContext _context;

    public RecapController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("my-recap")]
    public async Task<ActionResult<IEnumerable<UserMemory>>> GetMyMemories()
    {
        var userIdStr = User.FindFirstValue("UserId");
        if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
        {
            return Unauthorized();
        }

        var memories = await _context.UserMemories
            .Include(m => m.OrigamiModel)
            .Where(m => m.UserId == userId)
            .OrderBy(m => m.CreatedAt)
            .ToListAsync();

        var host = $"{Request.Scheme}://{Request.Host}";
        foreach (var memory in memories)
        {
            if (memory.OrigamiModel != null)
            {
                memory.OrigamiModel.ResolveImageUrls(host);
            }
        }

        return memories;
    }

    [HttpGet("community")]
    [AllowAnonymous]
    public async Task<IActionResult> GetCommunityFeed()
    {
        var memories = await _context.UserMemories
            .Include(m => m.OrigamiModel)
            .Include(m => m.User)
            .Where(m => m.IsPublic)
            .OrderByDescending(m => m.CreatedAt)
            .Take(50)
            .ToListAsync();

        var host = $"{Request.Scheme}://{Request.Host}";
        foreach (var memory in memories)
        {
            if (memory.OrigamiModel != null)
            {
                memory.OrigamiModel.ResolveImageUrls(host);
            }
        }

        var result = memories.Select(m => new {
            id = m.Id,
            month = m.Month,
            title = m.Title,
            subtitle = m.Description,
            imageUrl = m.ImageUrl,
            likesCount = m.LikesCount,
            heartsCount = m.HeartsCount,
            sadsCount = m.SadsCount,
            hahasCount = m.HahasCount,
            isPublic = m.IsPublic,
            createdAt = m.CreatedAt,
            origamiModel = m.OrigamiModel,
            user = m.User != null ? new { username = m.User.Username } : null
        });

        return Ok(result);
    }

    [HttpPost("share")]
    public async Task<IActionResult> ShareRecap()
    {
        var userIdStr = User.FindFirstValue("UserId");
        if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
        {
            return Unauthorized();
        }

        // Get all user memories
        var memories = await _context.UserMemories
            .Include(m => m.OrigamiModel)
            .Where(m => m.UserId == userId)
            .OrderBy(m => m.CreatedAt)
            .ToListAsync();

        if (memories.Count == 0)
        {
            return BadRequest("Bạn chưa có hành trình nào để chia sẻ.");
        }

        // Collect all image URLs
        var allImageUrls = new List<string>();
        var host = $"{Request.Scheme}://{Request.Host}";

        foreach (var memory in memories)
        {
            if (memory.Title == "Hành trình sáng tạo" || memory.Month == "Tổng kết")
                continue;

            // Resolve image urls if it's an origami model
            if (memory.OrigamiModel != null)
            {
                memory.OrigamiModel.ResolveImageUrls(host);
            }

            var imageUrl = memory.ImageUrl;
            if (!string.IsNullOrWhiteSpace(imageUrl) && imageUrl != "[]")
            {
                if (imageUrl.StartsWith("["))
                {
                    try
                    {
                        var urls = System.Text.Json.JsonSerializer.Deserialize<List<string>>(imageUrl);
                        if (urls != null && urls.Count > 0)
                        {
                            allImageUrls.AddRange(urls);
                        }
                    }
                    catch
                    {
                        allImageUrls.Add(imageUrl);
                    }
                }
                else
                {
                    allImageUrls.Add(imageUrl);
                }
            }
        }

        allImageUrls = allImageUrls.Distinct().ToList();

        if (allImageUrls.Count == 0)
        {
            allImageUrls.Add("https://images.unsplash.com/photo-1572945281704-75228ae7f13b?auto=format&fit=crop&q=80&w=800");
        }

        // Set IsPublic = false for all other memories of this user
        foreach (var memory in memories)
        {
            if (memory.Title != "Hành trình sáng tạo" || memory.Month != "Tổng kết")
            {
                memory.IsPublic = false;
            }
        }

        // Check if there is an existing recap post for this user
        var existingRecap = await _context.UserMemories
            .FirstOrDefaultAsync(m => m.UserId == userId && m.Title == "Hành trình sáng tạo" && m.Month == "Tổng kết");

        if (existingRecap != null)
        {
            existingRecap.ImageUrl = System.Text.Json.JsonSerializer.Serialize(allImageUrls);
            existingRecap.IsPublic = true;
            existingRecap.CreatedAt = DateTime.UtcNow;
            _context.UserMemories.Update(existingRecap);
        }
        else
        {
            var newRecap = new UserMemory
            {
                UserId = userId,
                Title = "Hành trình sáng tạo",
                Description = "Nhìn lại hành trình 1 năm đầy sáng tạo cùng FoldCraft của tôi!",
                Month = "Tổng kết",
                ImageUrl = System.Text.Json.JsonSerializer.Serialize(allImageUrls),
                IsPublic = true,
                CreatedAt = DateTime.UtcNow
            };
            _context.UserMemories.Add(newRecap);
        }

        await _context.SaveChangesAsync();
        return Ok(new { message = "Chia sẻ video recap thành công!" });
    }
}

