using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;
using Microsoft.AspNetCore.Authorization;

namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Admin")]

public class MaterieController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public MaterieController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<MateriaDTO>>> GetMaterie()
    {
        var materie = await _context.Materie
            .OrderBy(m => m.Nome)
            .ToListAsync();

        return Ok(materie.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<MateriaDTO>> GetMateria(long id)
    {
        var materia = await _context.Materie.FindAsync(id);

        if (materia == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(materia));
    }

    [HttpPost]
    public async Task<ActionResult<MateriaDTO>> CreateMateria(CreateMateriaDTO dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Nome))
        {
            return BadRequest("Il nome della materia è obbligatorio.");
        }

        var materiaExists = await _context.Materie
            .AnyAsync(m => m.Nome.ToLower() == dto.Nome.ToLower());

        if (materiaExists)
        {
            return BadRequest("Esiste già una materia con questo nome.");
        }

        var materia = new Materia
        {
            Nome = dto.Nome,
            Descrizione = dto.Descrizione,
            Attiva = true
        };

        _context.Materie.Add(materia);
        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetMateria),
            new { id = materia.Id },
            ToDTO(materia)
        );
    }

    [HttpPut("{id:long}")]
    public async Task<IActionResult> UpdateMateria(long id, UpdateMateriaDTO dto)
    {
        var materia = await _context.Materie.FindAsync(id);

        if (materia == null)
        {
            return NotFound();
        }

        if (string.IsNullOrWhiteSpace(dto.Nome))
        {
            return BadRequest("Il nome della materia è obbligatorio.");
        }

        var materiaExists = await _context.Materie
            .AnyAsync(m =>
                m.Id != id &&
                m.Nome.ToLower() == dto.Nome.ToLower());

        if (materiaExists)
        {
            return BadRequest("Esiste già una materia con questo nome.");
        }

        materia.Nome = dto.Nome;
        materia.Descrizione = dto.Descrizione;
        materia.Attiva = dto.Attiva;
        materia.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    public async Task<IActionResult> DeleteMateria(long id)
    {
        var materia = await _context.Materie.FindAsync(id);

        if (materia == null)
        {
            return NotFound();
        }

        materia.Attiva = false;
        materia.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    private static MateriaDTO ToDTO(Materia materia)
    {
        return new MateriaDTO
        {
            Id = materia.Id,
            Nome = materia.Nome,
            Descrizione = materia.Descrizione,
            Attiva = materia.Attiva
        };
    }
}
