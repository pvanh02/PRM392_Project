using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FoldCraft.API.Data;
using FoldCraft.API.Models;
using System.Security.Claims;

namespace FoldCraft.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class UserProgressController : ControllerBase
{
    private readonly AppDbContext _context;

    public UserProgressController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("{modelId}")]
    public async Task<IActionResult> GetProgress(int modelId)
    {
        var userIdStr = User.FindFirstValue("UserId");
        if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
        {
            return Unauthorized();
        }

        var progress = await _context.UserProgresses
            .FirstOrDefaultAsync(p => p.UserId == userId && p.ModelId == modelId);

        if (progress == null)
        {
            return Ok(new { currentStepIndex = 0 });
        }

        return Ok(new { currentStepIndex = progress.CurrentStepIndex });
    }

    public class UpdateProgressDto
    {
        public int ModelId { get; set; }
        public int CurrentStepIndex { get; set; }
    }

    [HttpPost]
    public async Task<IActionResult> SaveProgress([FromBody] UpdateProgressDto dto)
    {
        var userIdStr = User.FindFirstValue("UserId");
        if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
        {
            return Unauthorized();
        }

        var progress = await _context.UserProgresses
            .FirstOrDefaultAsync(p => p.UserId == userId && p.ModelId == dto.ModelId);

        if (progress == null)
        {
            progress = new UserProgress
            {
                UserId = userId,
                ModelId = dto.ModelId,
                CurrentStepIndex = dto.CurrentStepIndex,
                UpdatedAt = DateTime.UtcNow
            };
            _context.UserProgresses.Add(progress);
        }
        else
        {
            progress.CurrentStepIndex = dto.CurrentStepIndex;
            progress.UpdatedAt = DateTime.UtcNow;
            _context.UserProgresses.Update(progress);
        }

        await _context.SaveChangesAsync();

        return Ok(new { message = "Lưu tiến trình thành công" });
    }

    [HttpDelete("{modelId}")]
    public async Task<IActionResult> DeleteProgress(int modelId)
    {
        var userIdStr = User.FindFirstValue("UserId");
        if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
        {
            return Unauthorized();
        }

        var progress = await _context.UserProgresses
            .FirstOrDefaultAsync(p => p.UserId == userId && p.ModelId == modelId);

        if (progress != null)
        {
            _context.UserProgresses.Remove(progress);
            await _context.SaveChangesAsync();
        }

        return Ok(new { message = "Đã xóa tiến trình" });
    }
}
