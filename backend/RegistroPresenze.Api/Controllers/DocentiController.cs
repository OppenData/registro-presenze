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

public class DocentiController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public DocentiController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<DocenteDTO>>> GetDocenti()
    {
        var docenti = await _context.Docenti
            .OrderBy(d => d.Cognome)
            .ThenBy(d => d.Nome)
            .ToListAsync();

        return Ok(docenti.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<DocenteDTO>> GetDocente(long id)
    {
        var docente = await _context.Docenti.FindAsync(id);

        if (docente == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(docente));
    }

    [HttpPost]
    public async Task<ActionResult<DocenteDTO>> CreateDocente(CreateDocenteDTO dto)
    {
        var docente = new Docente
        {
            Nome = dto.Nome,
            Cognome = dto.Cognome,
            Email = dto.Email,
            Attivo = true
        };

        _context.Docenti.Add(docente);
        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetDocente),
            new { id = docente.Id },
            ToDTO(docente)
        );
    }

    [HttpPut("{id:long}")]
    public async Task<IActionResult> UpdateDocente(long id, UpdateDocenteDTO dto)
    {
        var docente = await _context.Docenti.FindAsync(id);

        if (docente == null)
        {
            return NotFound();
        }

        docente.Nome = dto.Nome;
        docente.Cognome = dto.Cognome;
        docente.Email = dto.Email;
        docente.Attivo = dto.Attivo;
        docente.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    public async Task<IActionResult> DeleteDocente(long id)
    {
        var docente = await _context.Docenti.FindAsync(id);

        if (docente == null)
        {
            return NotFound();
        }

        docente.Attivo = false;
        docente.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    private static DocenteDTO ToDTO(Docente docente)
    {
        return new DocenteDTO
        {
            Id = docente.Id,
            Nome = docente.Nome,
            Cognome = docente.Cognome,
            Email = docente.Email,
            Attivo = docente.Attivo
        };
    }
}
