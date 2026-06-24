using FoldCraft.API.Data;
using FoldCraft.API.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Collections.Generic;

namespace FoldCraft.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class DbSeedController : ControllerBase
{
    private readonly AppDbContext _context;
    private readonly IWebHostEnvironment _env;

    public DbSeedController(AppDbContext context, IWebHostEnvironment env)
    {
        _context = context;
        _env = env;
    }

    [HttpGet("run")]
    public async Task<IActionResult> SeedDatabase()
    {
        // 1. Ensure basic OrigamiModels exist
        var hasModels = await _context.OrigamiModels.AnyAsync();
        if (!hasModels)
        {
            var defaultModels = new[]
            {
                new OrigamiModel { Title = "Hạc Giấy", Difficulty = "Dễ", Duration = "5 phút", StepsCount = 6, ImageUrl = "/images/models/1.png", Rating = 4.8 },
                new OrigamiModel { Title = "Bướm Giấy", Difficulty = "Dễ", Duration = "7 phút", StepsCount = 5, ImageUrl = "/images/models/2.png", Rating = 4.5 },
                new OrigamiModel { Title = "Cánh Cam", Difficulty = "Trung bình", Duration = "12 phút", StepsCount = 8, ImageUrl = "/images/models/3.png", Rating = 4.7 }
            };
            _context.OrigamiModels.AddRange(defaultModels);
            await _context.SaveChangesAsync();
        }

        var allModels = await _context.OrigamiModels.ToListAsync();
        var report = new List<string>();

        // 2. Scan wwwroot/images/steps/
        var webRoot = _env.WebRootPath ?? Path.Combine(Directory.GetCurrentDirectory(), "wwwroot");
        var stepsDir = Path.Combine(webRoot, "images", "steps");
        
        if (Directory.Exists(stepsDir))
        {
            // Find all image files
            var files = Directory.GetFiles(stepsDir, "*.*")
                .Where(f => f.EndsWith(".png") || f.EndsWith(".jpg") || f.EndsWith(".jpeg"))
                .Select(Path.GetFileName)
                .ToList();

            // Regex pattern: {modelId}_{stepNumber}.{extension}
            // E.g., "1_1.png", "1_2.jpg"
            var regex = new Regex(@"^(\d+)_(\d+)\.(png|jpg|jpeg)$", RegexOptions.IgnoreCase);

            var stepsToProcess = new List<(string FileName, int ModelId, int StepNumber)>();

            foreach (var file in files)
            {
                if (file == null) continue;
                var match = regex.Match(file);
                if (match.Success)
                {
                    int modelId = int.Parse(match.Groups[1].Value);
                    int stepNumber = int.Parse(match.Groups[2].Value);
                    stepsToProcess.Add((file, modelId, stepNumber));
                }
            }

            // Sắp xếp các step theo ModelId rồi tới StepNumber từ bé đến lớn
            var sortedSteps = stepsToProcess
                .OrderBy(s => s.ModelId)
                .ThenBy(s => s.StepNumber)
                .ToList();

            foreach (var item in sortedSteps)
            {
                // Kiểm tra xem ModelId này có tồn tại trong database không để tránh lỗi khóa ngoại
                var modelExists = allModels.Any(m => m.Id == item.ModelId);
                if (!modelExists)
                {
                    report.Add($"Bỏ qua file '{item.FileName}': Model ID {item.ModelId} không tồn tại trong database.");
                    continue;
                }

                // Kiểm tra xem step này đã có trong DB chưa
                var existingStep = await _context.FoldingSteps
                    .FirstOrDefaultAsync(s => s.ModelId == item.ModelId && s.StepNumber == item.StepNumber);

                var relativePath = $"/images/steps/{item.FileName}";

                if (existingStep != null)
                {
                    // Cập nhật ImageUrl nếu đã tồn tại
                    existingStep.ImageUrl = relativePath;
                    _context.FoldingSteps.Update(existingStep);
                    report.Add($"Cập nhật Step {item.StepNumber} cho Model {item.ModelId}: {relativePath}");
                }
                else
                {
                    // Thêm mới
                    var modelTitle = allModels.First(m => m.Id == item.ModelId).Title;
                    var newStep = new FoldingStep
                    {
                        ModelId = item.ModelId,
                        StepNumber = item.StepNumber,
                        Description = $"Hướng dẫn bước {item.StepNumber} cho mẫu gấp {modelTitle}",
                        ImageUrl = relativePath
                    };
                    _context.FoldingSteps.Add(newStep);
                    report.Add($"Thêm mới Step {item.StepNumber} cho Model {item.ModelId}: {relativePath}");
                }
            }

            await _context.SaveChangesAsync();
        }
        else
        {
            report.Add("Thư mục 'wwwroot/images/steps' không tồn tại. Vui lòng tạo thư mục và copy hình ảnh các bước vào.");
        }

        // 3. Scan wwwroot/images/models/ to update OrigamiModel ImageUrls if present
        var modelsDir = Path.Combine(webRoot, "images", "models");
        if (Directory.Exists(modelsDir))
        {
            var modelFiles = Directory.GetFiles(modelsDir, "*.*")
                .Where(f => f.EndsWith(".png") || f.EndsWith(".jpg") || f.EndsWith(".jpeg"))
                .Select(Path.GetFileName)
                .ToList();

            var modelRegex = new Regex(@"^(\d+)\.(png|jpg|jpeg)$", RegexOptions.IgnoreCase);

            foreach (var file in modelFiles)
            {
                if (file == null) continue;
                var match = modelRegex.Match(file);
                if (match.Success)
                {
                    int modelId = int.Parse(match.Groups[1].Value);
                    var model = allModels.FirstOrDefault(m => m.Id == modelId);
                    if (model != null)
                    {
                        model.ImageUrl = $"/images/models/{file}";
                        _context.OrigamiModels.Update(model);
                        report.Add($"Cập nhật ảnh đại diện cho Model {modelId}: {model.ImageUrl}");
                    }
                }
            }
            await _context.SaveChangesAsync();
        }

        // 4. Force update Model 1 to Ếch Xanh and correct StepsCount using Raw SQL
        await _context.Database.ExecuteSqlRawAsync("UPDATE OrigamiModels SET Title = N'Ếch Xanh', Duration = N'15 phút', StepsCount = 25 WHERE Id = 1");
        await _context.Database.ExecuteSqlRawAsync("UPDATE OrigamiModels SET Title = N'Animal Puppets', StepsCount = 14 WHERE Id = 2");
        await _context.Database.ExecuteSqlRawAsync("UPDATE OrigamiModels SET Title = N'Origami Bird', StepsCount = 14 WHERE Id = 3");

        return Ok(new
        {
            message = "Database seeding/update completed.",
            modelsCount = await _context.OrigamiModels.CountAsync(),
            stepsCount = await _context.FoldingSteps.CountAsync(),
            details = report
        });
    }
}
