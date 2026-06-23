using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FoldCraft.API.Data;
using FoldCraft.API.Models;

namespace FoldCraft.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OrigamiController : ControllerBase
{
    private readonly AppDbContext _context;

    public OrigamiController(AppDbContext context)
    {
        _context = context;
    }

    // GET: api/origami
    [HttpGet]
    public async Task<ActionResult<IEnumerable<OrigamiModel>>> GetOrigamiModels()
    {
        return await _context.OrigamiModels.ToListAsync();
    }

    // GET: api/origami/5
    [HttpGet("{id}")]
    public async Task<ActionResult<OrigamiModel>> GetOrigamiModel(int id)
    {
        var origamiModel = await _context.OrigamiModels
            .Include(o => o.Steps)
            .FirstOrDefaultAsync(o => o.Id == id);

        if (origamiModel == null)
        {
            return NotFound(new { message = $"Mẫu gấp giấy với ID {id} không tồn tại." });
        }

        return origamiModel;
    }
}
