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

public class IscrizioniClassiController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public IscrizioniClassiController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<IscrizioneClasseDTO>>> GetIscrizioni()
    {
        var iscrizioni = await _context.IscrizioniClassi
            .Include(i => i.Studente)
            .Include(i => i.Classe)
            .OrderBy(i => i.Classe.Nome)
            .ThenBy(i => i.Studente.Cognome)
            .ThenBy(i => i.Studente.Nome)
            .ToListAsync();

        return Ok(iscrizioni.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<IscrizioneClasseDTO>> GetIscrizione(long id)
    {
        var iscrizione = await _context.IscrizioniClassi
            .Include(i => i.Studente)
            .Include(i => i.Classe)
            .FirstOrDefaultAsync(i => i.Id == id);

        if (iscrizione == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(iscrizione));
    }

    [HttpGet("classe/{classeId:long}")]
    public async Task<ActionResult<List<IscrizioneClasseDTO>>> GetIscrizioniByClasse(long classeId)
    {
        var iscrizioni = await _context.IscrizioniClassi
            .Include(i => i.Studente)
            .Include(i => i.Classe)
            .Where(i => i.ClasseId == classeId)
            .OrderBy(i => i.Studente.Cognome)
            .ThenBy(i => i.Studente.Nome)
            .ToListAsync();

        return Ok(iscrizioni.Select(ToDTO).ToList());
    }

    [HttpPost]
    public async Task<ActionResult<IscrizioneClasseDTO>> CreateIscrizione(CreateIscrizioneClasseDTO dto)
    {
        var studenteExists = await _context.Studenti.AnyAsync(s => s.Id == dto.StudenteId);
        if (!studenteExists)
        {
            return BadRequest("Studente non trovato.");
        }

        var classeExists = await _context.Classi.AnyAsync(c => c.Id == dto.ClasseId);
        if (!classeExists)
        {
            return BadRequest("Classe non trovata.");
        }

        var iscrizioneAttivaExists = await _context.IscrizioniClassi
            .AnyAsync(i =>
                i.StudenteId == dto.StudenteId &&
                i.DataFine == null);

        if (iscrizioneAttivaExists)
        {
            return BadRequest("Lo studente ha già un'iscrizione attiva.");
        }

        var iscrizione = new IscrizioneClasse
        {
            StudenteId = dto.StudenteId,
            ClasseId = dto.ClasseId,
            DataInizio = dto.DataInizio
        };

        _context.IscrizioniClassi.Add(iscrizione);
        await _context.SaveChangesAsync();

        var iscrizioneCreata = await _context.IscrizioniClassi
            .Include(i => i.Studente)
            .Include(i => i.Classe)
            .FirstAsync(i => i.Id == iscrizione.Id);

        return CreatedAtAction(
            nameof(GetIscrizione),
            new { id = iscrizione.Id },
            ToDTO(iscrizioneCreata)
        );
    }

    [HttpPut("{id:long}")]
    public async Task<IActionResult> UpdateIscrizione(long id, UpdateIscrizioneClasseDTO dto)
    {
        var iscrizione = await _context.IscrizioniClassi.FindAsync(id);

        if (iscrizione == null)
        {
            return NotFound();
        }

        if (dto.DataFine.HasValue && dto.DataFine.Value < dto.DataInizio)
        {
            return BadRequest("La data di fine non può essere precedente alla data di inizio.");
        }

        if (dto.DataFine == null && dto.MotivoFine != null)
        {
            return BadRequest("Il motivo di fine può essere indicato solo se è presente una data di fine.");
        }

        if (dto.DataFine != null && dto.MotivoFine == null)
        {
            return BadRequest("Il motivo di fine è obbligatorio quando è presente una data di fine.");
        }


        iscrizione.DataInizio = dto.DataInizio;
        iscrizione.DataFine = dto.DataFine;
        iscrizione.MotivoFine = dto.MotivoFine;
        iscrizione.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    public async Task<IActionResult> DeleteIscrizione(long id)
    {
        var iscrizione = await _context.IscrizioniClassi.FindAsync(id);

        if (iscrizione == null)
        {
            return NotFound();
        }

        _context.IscrizioniClassi.Remove(iscrizione);
        await _context.SaveChangesAsync();

        return NoContent();
    }

    private static IscrizioneClasseDTO ToDTO(IscrizioneClasse iscrizione)
    {
        return new IscrizioneClasseDTO
        {
            Id = iscrizione.Id,
            StudenteId = iscrizione.StudenteId,
            StudenteNomeCompleto = $"{iscrizione.Studente.Cognome} {iscrizione.Studente.Nome}",
            ClasseId = iscrizione.ClasseId,
            ClasseNome = iscrizione.Classe.Nome,
            DataInizio = iscrizione.DataInizio,
            DataFine = iscrizione.DataFine,
            MotivoFine = iscrizione.MotivoFine
        };
    }
}
