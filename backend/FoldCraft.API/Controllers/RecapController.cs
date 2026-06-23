using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FoldCraft.API.Data;
using FoldCraft.API.Models;

namespace FoldCraft.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class RecapController : ControllerBase
{
    private readonly AppDbContext _context;

    public RecapController(AppDbContext context)
    {
        _context = context;
    }

    // GET: api/recap/user/1
    [HttpGet("user/{userId}")]
    public async Task<ActionResult<IEnumerable<UserMemory>>> GetUserMemories(int userId)
    {
        // Kiểm tra xem User có tồn tại không
        var userExists = await _context.Users.AnyAsync(u => u.Id == userId);
        if (!userExists)
        {
            return NotFound(new { message = $"Người dùng với ID {userId} không tồn tại." });
        }

        var memories = await _context.UserMemories
            .Include(m => m.OrigamiModel)
            .Where(m => m.UserId == userId)
            .OrderBy(m => m.CreatedAt)
            .ToListAsync();

        return memories;
    }
}
