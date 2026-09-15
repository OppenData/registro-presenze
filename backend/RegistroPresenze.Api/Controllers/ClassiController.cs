using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;



namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ClassiController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public ClassiController(ApplicationDbContext context)
    {
        _context = context;
    }
    private long? GetDocenteIdFromToken()
    {
        var docenteIdValue = User.FindFirst("DocenteId")?.Value;

        if (long.TryParse(docenteIdValue, out var docenteId))
        {
            return docenteId;
        }

        return null;
    }



    [HttpGet]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<List<ClasseDTO>>> GetClassi()
    {
        var classi = await _context.Classi
            .Include(c => c.Corso)
            .OrderBy(c => c.Corso!.Nome)
            .ThenBy(c => c.AnnoFormativo)
            .ThenBy(c => c.Nome)
            .ToListAsync();

        return Ok(classi.Select(ToDTO).ToList());
    }

    [HttpGet("mie")]
    [Authorize(Roles = "Docente")]
    public async Task<ActionResult<List<ClasseDTO>>> GetMieClassi()
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return Forbid();
        }

        var classi = await _context.AssegnazioniDocentiClassi
            .Include(a => a.Classe)
                .ThenInclude(c => c.Corso)

            .Where(a =>
                a.DocenteId == docenteId &&
                a.Attiva)
            .Select(a => a.Classe)
            .Distinct()
            .OrderBy(c => c.Corso!.Nome)
            .ThenBy(c => c.AnnoFormativo)
            .ThenBy(c => c.Nome)
            .ToListAsync();

        return Ok(classi.Select(ToDTO).ToList());
    }


    [HttpGet("{id:long}")]
    [Authorize(Roles = "Admin,Docente")]
    public async Task<ActionResult<ClasseDTO>> GetClasse(long id)
    {
        if (User.IsInRole("Docente"))
        {
            var docenteId = GetDocenteIdFromToken();

            if (docenteId == null)
            {
                return Forbid();
            }

            var classeAccessibile = await _context.AssegnazioniDocentiClassi
                .AnyAsync(a =>
                    a.DocenteId == docenteId &&
                    a.Attiva &&
                    a.ClasseId == id);

            if (!classeAccessibile)
            {
                return NotFound();
            }
        }

        var classe = await _context.Classi
            .Include(c => c.Corso)
            .FirstOrDefaultAsync(c => c.Id == id);


        if (classe == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(classe));
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<ClasseDTO>> CreateClasse(CreateClasseDTO dto)
    {
        var corsoExists = await _context.Corsi.AnyAsync(c => c.Id == dto.CorsoId);

        if (!corsoExists)
        {
            return BadRequest("Corso non valido.");
        }


        var classe = new Classe
        {
            Nome = dto.Nome,
            AnnoFormativo = dto.AnnoFormativo,
            Descrizione = dto.Descrizione,
            CorsoId = dto.CorsoId,
            Attiva = true
        };

        _context.Classi.Add(classe);
        await _context.SaveChangesAsync();
        await _context.Entry(classe)
            .Reference(c => c.Corso)
            .LoadAsync();


        return CreatedAtAction(
            nameof(GetClasse),
            new { id = classe.Id },
            ToDTO(classe)
        );
    }

    [HttpPut("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdateClasse(long id, UpdateClasseDTO dto)
    {
        var corsoExists = await _context.Corsi.AnyAsync(c => c.Id == dto.CorsoId);

        if (!corsoExists)
        {
            return BadRequest("Corso non valido.");
        }

        var classe = await _context.Classi.FindAsync(id);

        if (classe == null)
        {
            return NotFound();
        }

        classe.Nome = dto.Nome;
        classe.AnnoFormativo = dto.AnnoFormativo;
        classe.Descrizione = dto.Descrizione;
        classe.Attiva = dto.Attiva;
        classe.CorsoId = dto.CorsoId;
        classe.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> DeleteClasse(long id)
    {
        var classe = await _context.Classi.FindAsync(id);

        if (classe == null)
        {
            return NotFound();
        }

        classe.Attiva = false;
        classe.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }


    private static ClasseDTO ToDTO(Classe classe)
    {
        return new ClasseDTO
        {
            Id = classe.Id,
            Nome = classe.Nome,
            AnnoFormativo = classe.AnnoFormativo,
            Descrizione = classe.Descrizione,
            Attiva = classe.Attiva,
            CorsoId = classe.CorsoId,
            CorsoNome = classe.Corso?.Nome ?? string.Empty

        };
    }
}
