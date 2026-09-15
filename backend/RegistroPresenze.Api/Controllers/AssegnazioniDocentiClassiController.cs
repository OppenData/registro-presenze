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
public class AssegnazioniDocentiClassiController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public AssegnazioniDocentiClassiController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<AssegnazioneDocenteClasseDTO>>> GetAssegnazioni()
    {
        var assegnazioni = await _context.AssegnazioniDocentiClassi
            .Include(a => a.Docente)
            .Include(a => a.Classe)
            .Include(a => a.Materia)
            .OrderBy(a => a.Classe.Nome)
            .ThenBy(a => a.Materia.Nome)
            .ThenBy(a => a.Docente.Cognome)
            .ThenBy(a => a.Docente.Nome)
            .ToListAsync();

        return Ok(assegnazioni.Select(ToDTO).ToList());
    }

    [HttpGet("classe/{classeId:long}")]
    public async Task<ActionResult<List<AssegnazioneDocenteClasseDTO>>> GetAssegnazioniByClasse(long classeId)
    {
        var classeExists = await _context.Classi.AnyAsync(c => c.Id == classeId);

        if (!classeExists)
        {
            return NotFound("Classe non trovata.");
        }

        var assegnazioni = await _context.AssegnazioniDocentiClassi
            .Include(a => a.Docente)
            .Include(a => a.Classe)
            .Include(a => a.Materia)
            .Where(a => a.ClasseId == classeId)
            .OrderBy(a => a.Materia.Nome)
            .ThenBy(a => a.Docente.Cognome)
            .ThenBy(a => a.Docente.Nome)
            .ToListAsync();

        return Ok(assegnazioni.Select(ToDTO).ToList());
    }


    [HttpGet("{id:long}")]
    public async Task<ActionResult<AssegnazioneDocenteClasseDTO>> GetAssegnazione(long id)
    {
        var assegnazione = await _context.AssegnazioniDocentiClassi
            .Include(a => a.Docente)
            .Include(a => a.Classe)
            .Include(a => a.Materia)
            .FirstOrDefaultAsync(a => a.Id == id);

        if (assegnazione == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(assegnazione));
    }

    [HttpPost]
    public async Task<ActionResult<AssegnazioneDocenteClasseDTO>> CreateAssegnazione(CreateAssegnazioneDocenteClasseDTO dto)
    {
        if (dto.DataFine.HasValue && dto.DataInizio.HasValue && dto.DataFine.Value < dto.DataInizio.Value)
        {
            return BadRequest("La data di fine non può essere precedente alla data di inizio.");
        }

        var docenteExists = await _context.Docenti.AnyAsync(d => d.Id == dto.DocenteId);
        if (!docenteExists)
        {
            return BadRequest("Docente non trovato.");
        }

        var classeExists = await _context.Classi.AnyAsync(c => c.Id == dto.ClasseId);
        if (!classeExists)
        {
            return BadRequest("Classe non trovata.");
        }

        var materiaExists = await _context.Materie.AnyAsync(m => m.Id == dto.MateriaId);
        if (!materiaExists)
        {
            return BadRequest("Materia non trovata.");
        }


        var assegnazioneAttivaExists = await _context.AssegnazioniDocentiClassi
            .AnyAsync(a =>
                a.DocenteId == dto.DocenteId &&
                a.ClasseId == dto.ClasseId &&
                a.MateriaId == dto.MateriaId &&
                a.Attiva);

        if (assegnazioneAttivaExists)
        {
            return BadRequest("Esiste già un'assegnazione attiva per questo docente, classe e materia.");
        }

        var assegnazione = new AssegnazioneDocenteClasse
        {
            DocenteId = dto.DocenteId,
            ClasseId = dto.ClasseId,
            MateriaId = dto.MateriaId,
            DataInizio = dto.DataInizio,
            DataFine = dto.DataFine,
            Attiva = true
        };

        _context.AssegnazioniDocentiClassi.Add(assegnazione);
        await _context.SaveChangesAsync();

        var assegnazioneCreata = await _context.AssegnazioniDocentiClassi
            .Include(a => a.Docente)
            .Include(a => a.Classe)
            .Include(a => a.Materia)
            .FirstAsync(a => a.Id == assegnazione.Id);

        return CreatedAtAction(
            nameof(GetAssegnazione),
            new { id = assegnazione.Id },
            ToDTO(assegnazioneCreata)
        );
    }

    [HttpPut("{id:long}")]
    public async Task<IActionResult> UpdateAssegnazione(long id, UpdateAssegnazioneDocenteClasseDTO dto)
    {
        var assegnazione = await _context.AssegnazioniDocentiClassi.FindAsync(id);

        if (assegnazione == null)
        {
            return NotFound();
        }

        var materiaExists = await _context.Materie.AnyAsync(m => m.Id == dto.MateriaId);
        if (!materiaExists)
        {
            return BadRequest("Materia non trovata.");
        }

        if (dto.DataFine.HasValue && dto.DataInizio.HasValue && dto.DataFine.Value < dto.DataInizio.Value)
        {
            return BadRequest("La data di fine non può essere precedente alla data di inizio.");
        }

        var assegnazioneAttivaExists = await _context.AssegnazioniDocentiClassi
            .AnyAsync(a =>
                a.Id != id &&
                a.DocenteId == assegnazione.DocenteId &&
                a.ClasseId == assegnazione.ClasseId &&
                a.MateriaId == dto.MateriaId &&
                a.Attiva);

        if (assegnazioneAttivaExists)
        {
            return BadRequest("Esiste già un'assegnazione attiva per questo docente, classe e materia.");
        }

        assegnazione.MateriaId = dto.MateriaId;
        assegnazione.DataInizio = dto.DataInizio;
        assegnazione.DataFine = dto.DataFine;
        assegnazione.Attiva = dto.Attiva;
        assegnazione.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    public async Task<IActionResult> DeleteAssegnazione(long id)
    {
        var assegnazione = await _context.AssegnazioniDocentiClassi.FindAsync(id);

        if (assegnazione == null)
        {
            return NotFound();
        }

        assegnazione.Attiva = false;

        if (assegnazione.DataFine == null)
        {
            assegnazione.DataFine = DateOnly.FromDateTime(DateTime.UtcNow);
        }

        assegnazione.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    private static AssegnazioneDocenteClasseDTO ToDTO(AssegnazioneDocenteClasse assegnazione)
    {
        return new AssegnazioneDocenteClasseDTO
        {
            Id = assegnazione.Id,
            DocenteId = assegnazione.DocenteId,
            DocenteNomeCompleto = $"{assegnazione.Docente.Cognome} {assegnazione.Docente.Nome}",
            ClasseId = assegnazione.ClasseId,
            ClasseNome = assegnazione.Classe.Nome,
            MateriaId = assegnazione.MateriaId,
            MateriaNome = assegnazione.Materia.Nome,
            DataInizio = assegnazione.DataInizio,
            DataFine = assegnazione.DataFine,
            Attiva = assegnazione.Attiva
        };
    }
}
