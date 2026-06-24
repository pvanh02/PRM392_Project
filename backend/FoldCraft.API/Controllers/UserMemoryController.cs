using FoldCraft.API.Data;
using FoldCraft.API.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace FoldCraft.API.Controllers
{
    public class UserMemoryRequest
    {
        public int? ModelId { get; set; }
        public string Title { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
        public string ImageUrl { get; set; } = string.Empty;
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
                ImageUrl = request.ImageUrl,
                Month = "Tháng " + DateTime.Now.Month,
                CreatedAt = DateTime.UtcNow
            };

            _context.UserMemories.Add(memory);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Memory saved successfully", memoryId = memory.Id });
        }
    }
}
