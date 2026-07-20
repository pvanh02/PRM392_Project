using FoldCraft.API.Data;
using FoldCraft.API.Models;
using FoldCraft.API.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace FoldCraft.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class UserController : ControllerBase
    {
        private readonly AppDbContext _context;

        public UserController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet("me")]
        public IActionResult GetCurrentUser()
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var userId))
            {
                return Unauthorized();
            }

            var user = _context.Users.Find(userId);
            if (user == null)
            {
                return NotFound("User not found");
            }

            return Ok(new
            {
                user.Id,
                user.Username,
                user.Email,
                user.Role,
                user.CreatedAt
            });
        }

        [HttpGet("{username}/profile")]
        public async Task<IActionResult> GetUserProfile(string username)
        {
            var userIdStr = User.FindFirstValue("UserId");
            int.TryParse(userIdStr, out var currentUserId);

            var user = await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
            if (user == null)
            {
                return NotFound("Không tìm thấy người dùng.");
            }

            var followersCount = await _context.Follows.CountAsync(f => f.FollowingId == user.Id);
            var followingCount = await _context.Follows.CountAsync(f => f.FollowerId == user.Id);
            var postsCount = await _context.UserMemories.CountAsync(m => m.UserId == user.Id && m.IsPublic);
            var isFollowing = currentUserId > 0
                ? await _context.Follows.AnyAsync(f => f.FollowerId == currentUserId && f.FollowingId == user.Id)
                : false;

            return Ok(new
            {
                user.Id,
                user.Username,
                user.CreatedAt,
                followersCount,
                followingCount,
                postsCount,
                isFollowing,
                isOwnProfile = currentUserId == user.Id
            });
        }

        [HttpGet("{username}/posts")]
        public async Task<IActionResult> GetUserPosts(string username)
        {
            var user = await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
            if (user == null)
            {
                return NotFound("Không tìm thấy người dùng.");
            }

            var host = $"{Request.Scheme}://{Request.Host}";

            var memories = await _context.UserMemories
                .Include(m => m.OrigamiModel)
                .Where(m => m.UserId == user.Id && m.IsPublic)
                .OrderByDescending(m => m.CreatedAt)
                .ToListAsync();

            foreach (var memory in memories)
            {
                if (memory.OrigamiModel != null)
                {
                    memory.OrigamiModel.ResolveImageUrls(host);
                }
            }

            var result = memories.Select(m => new
            {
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
                modelId = m.ModelId,
                origamiModel = m.OrigamiModel,
                user = new { username = user.Username }
            });

            return Ok(result);
        }

        [HttpPost("{username}/follow")]
        public async Task<IActionResult> FollowUser(string username)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var currentUserId))
            {
                return Unauthorized();
            }

            var targetUser = await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
            if (targetUser == null)
            {
                return NotFound("Không tìm thấy người dùng.");
            }

            if (targetUser.Id == currentUserId)
            {
                return BadRequest("Bạn không thể tự theo dõi chính mình.");
            }

            var existingFollow = await _context.Follows
                .FirstOrDefaultAsync(f => f.FollowerId == currentUserId && f.FollowingId == targetUser.Id);

            if (existingFollow != null)
            {
                return BadRequest("Bạn đã theo dõi người dùng này rồi.");
            }

            var follow = new Follow
            {
                FollowerId = currentUserId,
                FollowingId = targetUser.Id,
                CreatedAt = DateTime.UtcNow
            };

            _context.Follows.Add(follow);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Đã theo dõi thành công!" });
        }

        [HttpDelete("{username}/unfollow")]
        public async Task<IActionResult> UnfollowUser(string username)
        {
            var userIdStr = User.FindFirstValue("UserId");
            if (string.IsNullOrEmpty(userIdStr) || !int.TryParse(userIdStr, out var currentUserId))
            {
                return Unauthorized();
            }

            var targetUser = await _context.Users.FirstOrDefaultAsync(u => u.Username == username);
            if (targetUser == null)
            {
                return NotFound("Không tìm thấy người dùng.");
            }

            var follow = await _context.Follows
                .FirstOrDefaultAsync(f => f.FollowerId == currentUserId && f.FollowingId == targetUser.Id);

            if (follow == null)
            {
                return BadRequest("Bạn chưa theo dõi người dùng này.");
            }

            _context.Follows.Remove(follow);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Đã hủy theo dõi." });
        }
    }
}
