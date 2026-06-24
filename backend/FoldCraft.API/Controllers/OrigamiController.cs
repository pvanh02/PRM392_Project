using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FoldCraft.API.Data;
using FoldCraft.API.Models;
using FoldCraft.API.Helpers;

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
        var model1 = await _context.OrigamiModels.FindAsync(1);
        if (model1 != null && model1.Title != "Ếch Xanh")
        {
            model1.Title = "Ếch Xanh";
            model1.StepsCount = 25;
            model1.Duration = "15 phút";
            await _context.SaveChangesAsync();
        }

        var models = await _context.OrigamiModels.ToListAsync();
        var host = $"{Request.Scheme}://{Request.Host}";
        foreach (var model in models)
        {
            model.ResolveImageUrls(host);
        }
        return models;
    }

    // GET: api/origami/5
    [HttpGet("{id}")]
    public async Task<ActionResult<OrigamiModel>> GetOrigamiModel(int id)
    {
        if (id == 1)
        {
            var m1 = await _context.OrigamiModels.FindAsync(1);
            if (m1 != null && m1.Title != "Ếch Xanh")
            {
                m1.Title = "Ếch Xanh";
                m1.StepsCount = 25;
                m1.Duration = "15 phút";
                await _context.SaveChangesAsync();
            }
        }

        var origamiModel = await _context.OrigamiModels
            .Include(o => o.Steps)
            .FirstOrDefaultAsync(o => o.Id == id);

        if (origamiModel == null)
        {
            return NotFound(new { message = $"Mẫu gấp giấy với ID {id} không tồn tại." });
        }

        var host = $"{Request.Scheme}://{Request.Host}";
        origamiModel.ResolveImageUrls(host);

        return origamiModel;
    }
}
