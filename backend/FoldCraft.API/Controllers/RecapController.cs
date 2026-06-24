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
}
