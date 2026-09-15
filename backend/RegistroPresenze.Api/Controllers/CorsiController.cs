using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class CorsiController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public CorsiController(ApplicationDbContext context)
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
    public async Task<ActionResult<List<CorsoDTO>>> GetCorsi()
    {
        var corsi = await _context.Corsi
            .OrderBy(c => c.Nome)
            .ToListAsync();

        return Ok(corsi.Select(ToDTO).ToList());
    }

    [HttpGet("miei")]
    [Authorize(Roles = "Docente")]
    public async Task<ActionResult<List<CorsoDTO>>> GetMieiCorsi()
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return Forbid();
        }

        var corsoIds = await _context.AssegnazioniDocentiClassi
            .Where(a =>
                a.DocenteId == docenteId &&
                a.Attiva)
            .Select(a => a.Classe.CorsoId)
            .Distinct()
            .ToListAsync();

        var corsi = await _context.Corsi
            .Where(c => corsoIds.Contains(c.Id))
            .OrderBy(c => c.Nome)
            .ToListAsync();

        return Ok(corsi.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    [Authorize(Roles = "Admin,Docente")]
    public async Task<ActionResult<CorsoDTO>> GetCorso(long id)
    {
        Corso? corso;

        if (User.IsInRole("Admin"))
        {
            corso = await _context.Corsi.FindAsync(id);
        }
        else
        {
            var docenteId = GetDocenteIdFromToken();

            if (docenteId == null)
            {
                return Forbid();
            }

            var corsoAccessibile = await _context.AssegnazioniDocentiClassi
                .AnyAsync(a =>
                    a.DocenteId == docenteId &&
                    a.Attiva &&
                    a.Classe.CorsoId == id);

            if (!corsoAccessibile)
            {
                return NotFound();
            }

            corso = await _context.Corsi.FindAsync(id);
        }

        if (corso == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(corso));
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<CorsoDTO>> CreateCorso(CreateCorsoDTO dto)
    {
        var corso = new Corso
        {
            Nome = dto.Nome,
            Codice = dto.Codice,
            Descrizione = dto.Descrizione,
            Attivo = true
        };

        _context.Corsi.Add(corso);
        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetCorso),
            new { id = corso.Id },
            ToDTO(corso)
        );
    }

    [HttpPut("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdateCorso(long id, UpdateCorsoDTO dto)
    {
        var corso = await _context.Corsi.FindAsync(id);

        if (corso == null)
        {
            return NotFound();
        }

        corso.Nome = dto.Nome;
        corso.Codice = dto.Codice;
        corso.Descrizione = dto.Descrizione;
        corso.Attivo = dto.Attivo;
        corso.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> DeleteCorso(long id)
    {
        var corso = await _context.Corsi
            .Include(c => c.Classi)
            .FirstOrDefaultAsync(c => c.Id == id);

        if (corso == null)
        {
            return NotFound();
        }

        if (corso.Classi.Any())
        {
            return BadRequest(
                "Non puoi eliminare un corso collegato a una o piu classi. Disattivalo invece di cancellarlo."
            );
        }

        _context.Corsi.Remove(corso);
        await _context.SaveChangesAsync();

        return NoContent();
    }

    private static CorsoDTO ToDTO(Corso corso)
    {
        return new CorsoDTO
        {
            Id = corso.Id,
            Nome = corso.Nome,
            Codice = corso.Codice,
            Descrizione = corso.Descrizione,
            Attivo = corso.Attivo
        };
    }
}
