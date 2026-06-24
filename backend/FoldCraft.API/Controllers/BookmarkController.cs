using FoldCraft.API.Data;
using FoldCraft.API.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace FoldCraft.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class BookmarkController : ControllerBase
    {
        private readonly AppDbContext _context;

        public BookmarkController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetMyBookmarks()
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
            {
                return Unauthorized();
            }

            var bookmarks = await _context.Bookmarks
                .Where(b => b.UserId == userId)
                .Select(b => b.ModelId)
                .ToListAsync();

            return Ok(bookmarks); // Return array of OrigamiModelIds
        }

        [HttpPost("{modelId}")]
        public async Task<IActionResult> AddBookmark(int modelId)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
            {
                return Unauthorized();
            }

            var exists = await _context.Bookmarks.AnyAsync(b => b.UserId == userId && b.ModelId == modelId);
            if (!exists)
            {
                _context.Bookmarks.Add(new Bookmark
                {
                    UserId = userId,
                    ModelId = modelId,
                    CreatedAt = DateTime.UtcNow
                });
                await _context.SaveChangesAsync();
            }

            return Ok(new { message = "Bookmarked successfully" });
        }

        [HttpDelete("{modelId}")]
        public async Task<IActionResult> RemoveBookmark(int modelId)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
            {
                return Unauthorized();
            }

            var bookmark = await _context.Bookmarks.FirstOrDefaultAsync(b => b.UserId == userId && b.ModelId == modelId);
            if (bookmark != null)
            {
                _context.Bookmarks.Remove(bookmark);
                await _context.SaveChangesAsync();
            }

            return Ok(new { message = "Bookmark removed" });
        }
    }
}
