using FoldCraft.API.Data;
using FoldCraft.API.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace FoldCraft.API.Controllers
{
    public class UserMemoryRequest
    {
        public int? ModelId { get; set; }
        public string Title { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
        public List<string> ImageUrls { get; set; } = new List<string>();
    }

    public class ReactRequest
    {
        public string ReactionType { get; set; } = "Like";
    }

    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class UserMemoryController : ControllerBase
    {
        private readonly AppDbContext _context;

        public UserMemoryController(AppDbContext context)
        {
            _context = context;
        }

        [HttpPost]
        public async Task<IActionResult> AddMemory([FromBody] UserMemoryRequest request)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
            {
                return Unauthorized();
            }

            var memory = new UserMemory
            {
                UserId = userId,
                ModelId = request.ModelId,
                Title = request.Title,
                Description = request.Description,
                ImageUrl = System.Text.Json.JsonSerializer.Serialize(request.ImageUrls),
                Month = "Tháng " + DateTime.Now.Month,
                CreatedAt = DateTime.UtcNow,
                IsPublic = false
            };

            _context.UserMemories.Add(memory);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Memory saved successfully", memoryId = memory.Id });
        }

        [HttpPut("{id}/share")]
        public async Task<IActionResult> ShareMemory(int id)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
                return Unauthorized();

            var memory = await _context.UserMemories.FindAsync(id);
            if (memory == null || memory.UserId != userId)
                return NotFound("Memory not found or you don't own it");

            memory.IsPublic = true;
            await _context.SaveChangesAsync();

            return Ok(new { message = "Memory shared successfully" });
        }

        [HttpPut("{id}/unshare")]
        public async Task<IActionResult> UnshareMemory(int id)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
                return Unauthorized();

            var memory = await _context.UserMemories.FindAsync(id);
            if (memory == null || memory.UserId != userId)
                return NotFound("Memory not found or you don't own it");

            memory.IsPublic = false;
            await _context.SaveChangesAsync();

            return Ok(new { message = "Memory unshared successfully" });
        }

        [HttpPost("{id}/react")]
        public async Task<IActionResult> ReactMemory(int id, [FromBody] ReactRequest request)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
                return Unauthorized();

            var memory = await _context.UserMemories.FindAsync(id);
            if (memory == null)
                return NotFound("Memory not found");

            // Check if user already reacted to this memory
            var existingReaction = _context.MemoryReactions
                .FirstOrDefault(r => r.MemoryId == id && r.UserId == userId);

            if (existingReaction != null)
            {
                if (existingReaction.ReactionType == request.ReactionType)
                {
                    // Same reaction -> toggle off (remove)
                    _context.MemoryReactions.Remove(existingReaction);
                    if (request.ReactionType == "Like") memory.LikesCount--;
                    else if (request.ReactionType == "Heart") memory.HeartsCount--;
                    else if (request.ReactionType == "Sad") memory.SadsCount--;
                    else if (request.ReactionType == "Haha") memory.HahasCount--;
                }
                else
                {
                    // Different reaction -> change reaction
                    // Decrement old
                    if (existingReaction.ReactionType == "Like") memory.LikesCount--;
                    else if (existingReaction.ReactionType == "Heart") memory.HeartsCount--;
                    else if (existingReaction.ReactionType == "Sad") memory.SadsCount--;
                    else if (existingReaction.ReactionType == "Haha") memory.HahasCount--;

                    // Increment new
                    existingReaction.ReactionType = request.ReactionType;
                    if (request.ReactionType == "Like") memory.LikesCount++;
                    else if (request.ReactionType == "Heart") memory.HeartsCount++;
                    else if (request.ReactionType == "Sad") memory.SadsCount++;
                    else if (request.ReactionType == "Haha") memory.HahasCount++;
                }
            }
            else
            {
                // No existing reaction -> add new
                var reaction = new MemoryReaction
                {
                    MemoryId = id,
                    UserId = userId,
                    ReactionType = request.ReactionType
                };
                _context.MemoryReactions.Add(reaction);

                if (request.ReactionType == "Like") memory.LikesCount++;
                else if (request.ReactionType == "Heart") memory.HeartsCount++;
                else if (request.ReactionType == "Sad") memory.SadsCount++;
                else if (request.ReactionType == "Haha") memory.HahasCount++;
            }

            await _context.SaveChangesAsync();

            return Ok(new { 
                likes = memory.LikesCount, 
                hearts = memory.HeartsCount,
                sads = memory.SadsCount,
                hahas = memory.HahasCount
            });
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteMemory(int id)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
                return Unauthorized();

            var memory = await _context.UserMemories.FindAsync(id);
            if (memory == null || memory.UserId != userId)
                return NotFound("Memory not found or you don't own it");

            _context.UserMemories.Remove(memory);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Memory deleted successfully" });
        }

        [HttpGet("{id}/reactions")]
        [AllowAnonymous]
        public async Task<IActionResult> GetMemoryReactions(int id)
        {
            var reactions = await _context.MemoryReactions
                .Include(r => r.User)
                .Where(r => r.MemoryId == id)
                .OrderByDescending(r => r.CreatedAt)
                .Select(r => new {
                    username = r.User.Username,
                    reactionType = r.ReactionType,
                    createdAt = r.CreatedAt
                })
                .ToListAsync();

            return Ok(reactions);
        }
    }
}
