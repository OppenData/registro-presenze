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

public class LezioniController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public LezioniController(ApplicationDbContext context)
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

    private long? GetStudenteIdFromToken()
    {
        var studenteIdValue = User.FindFirst("StudenteId")?.Value;

        if (long.TryParse(studenteIdValue, out var studenteId))
        {
            return studenteId;
        }

        return null;
    }

    private async Task<bool> DocenteCanAccessLezione(long lezioneId)
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return false;
        }

        return await _context.Lezioni
            .AnyAsync(l =>
                l.Id == lezioneId &&
                l.AssegnazioneDocenteClasse.DocenteId == docenteId);
    }

    private async Task<bool> StudenteCanAccessLezione(long lezioneId)
    {
        var studenteId = GetStudenteIdFromToken();

        if (studenteId == null)
        {
            return false;
        }

        return await _context.Lezioni
            .AnyAsync(l =>
                l.Id == lezioneId &&
                _context.IscrizioniClassi.Any(i =>
                    i.StudenteId == studenteId &&
                    i.ClasseId == l.AssegnazioneDocenteClasse.ClasseId &&
                    i.DataFine == null));
    }


    [HttpGet]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<List<LezioneDTO>>> GetLezioni()
    {
        var lezioni = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .OrderBy(l => l.Data)
            .ThenBy(l => l.OraInizio)
            .ToListAsync();

        return Ok(lezioni.Select(ToDTO).ToList());
    }

    [HttpGet("mie")]
    [Authorize(Roles = "Docente")]
    public async Task<ActionResult<List<LezioneDTO>>> GetMieLezioni()
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return Forbid();
        }

        var lezioni = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .Where(l => l.AssegnazioneDocenteClasse.DocenteId == docenteId)
            .OrderBy(l => l.Data)
            .ThenBy(l => l.OraInizio)
            .ToListAsync();

        return Ok(lezioni.Select(ToDTO).ToList());
    }

    [HttpGet("mie/classe/{classeId:long}")]
    [Authorize(Roles = "Docente")]
    public async Task<ActionResult<List<LezioneDTO>>> GetMieLezioniByClasse(long classeId)
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return Forbid();
        }

        var classeAssegnata = await _context.AssegnazioniDocentiClassi
            .AnyAsync(a =>
                a.DocenteId == docenteId &&
                a.ClasseId == classeId &&
                a.Attiva);

        if (!classeAssegnata)
        {
            return NotFound("Classe non trovata.");
        }

        var lezioni = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .Where(l =>
                l.AssegnazioneDocenteClasse.DocenteId == docenteId &&
                l.AssegnazioneDocenteClasse.ClasseId == classeId)
            .OrderBy(l => l.Data)
            .ThenBy(l => l.OraInizio)
            .ToListAsync();

        return Ok(lezioni.Select(ToDTO).ToList());
    }

    [HttpGet("studente/mie")]
    [Authorize(Roles = "Studente")]
    public async Task<ActionResult<List<LezioneDTO>>> GetMieLezioniStudente()
    {
        var studenteId = GetStudenteIdFromToken();

        if (studenteId == null)
        {
            return Forbid();
        }

        var classeIds = await _context.IscrizioniClassi
            .Where(i =>
                i.StudenteId == studenteId &&
                i.DataFine == null)
            .Select(i => i.ClasseId)
            .ToListAsync();

        if (classeIds.Count == 0)
        {
            return Ok(new List<LezioneDTO>());
        }

        var lezioni = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .Where(l => classeIds.Contains(l.AssegnazioneDocenteClasse.ClasseId))
            .OrderBy(l => l.Data)
            .ThenBy(l => l.OraInizio)
            .ToListAsync();

        return Ok(lezioni.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    [Authorize(Roles = "Admin,Docente,Studente")]
    public async Task<ActionResult<LezioneDTO>> GetLezione(long id)
    {
        if (User.IsInRole("Docente") && !await DocenteCanAccessLezione(id))
        {
            return NotFound();
        }

        if (User.IsInRole("Studente") && !await StudenteCanAccessLezione(id))
        {
            return NotFound();
        }

        var lezione = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .FirstOrDefaultAsync(l => l.Id == id);

        if (lezione == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(lezione));
    }

    [HttpGet("classe/{classeId:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<List<LezioneDTO>>> GetLezioniByClasse(long classeId)
    {
        var classeExists = await _context.Classi.AnyAsync(c => c.Id == classeId);

        if (!classeExists)
        {
            return NotFound("Classe non trovata.");
        }

        var lezioni = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .Where(l => l.AssegnazioneDocenteClasse.ClasseId == classeId)
            .OrderBy(l => l.Data)
            .ThenBy(l => l.OraInizio)
            .ToListAsync();

        return Ok(lezioni.Select(ToDTO).ToList());
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<LezioneDTO>> CreateLezione(CreateLezioneDTO dto)
    {
        if (dto.OraFine <= dto.OraInizio)
        {
            return BadRequest("L'ora di fine deve essere successiva all'ora di inizio.");
        }

        var assegnazioneExists = await _context.AssegnazioniDocentiClassi
            .AnyAsync(a =>
                a.Id == dto.AssegnazioneDocenteClasseId &&
                a.Attiva);

        if (!assegnazioneExists)
        {
            return BadRequest("Assegnazione docente-classe non trovata o non attiva.");
        }

        var lezione = new Lezione
        {
            AssegnazioneDocenteClasseId = dto.AssegnazioneDocenteClasseId,
            Data = dto.Data,
            OraInizio = dto.OraInizio,
            OraFine = dto.OraFine,
            Argomento = dto.Argomento,
            Aula = dto.Aula,
            Attiva = true
        };

        _context.Lezioni.Add(lezione);
        await _context.SaveChangesAsync();

        var lezioneCreata = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Docente)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Classe)
            .Include(l => l.AssegnazioneDocenteClasse)
                .ThenInclude(a => a.Materia)
            .FirstAsync(l => l.Id == lezione.Id);

        return CreatedAtAction(
            nameof(GetLezione),
            new { id = lezione.Id },
            ToDTO(lezioneCreata)
        );
    }

    [HttpPut("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdateLezione(long id, UpdateLezioneDTO dto)
    {
        var lezione = await _context.Lezioni.FindAsync(id);

        if (lezione == null)
        {
            return NotFound();
        }

        if (dto.OraFine <= dto.OraInizio)
        {
            return BadRequest("L'ora di fine deve essere successiva all'ora di inizio.");
        }

        var assegnazioneExists = await _context.AssegnazioniDocentiClassi
            .AnyAsync(a =>
                a.Id == dto.AssegnazioneDocenteClasseId &&
                a.Attiva);

        if (!assegnazioneExists)
        {
            return BadRequest("Assegnazione docente-classe non trovata o non attiva.");
        }

        lezione.AssegnazioneDocenteClasseId = dto.AssegnazioneDocenteClasseId;
        lezione.Data = dto.Data;
        lezione.OraInizio = dto.OraInizio;
        lezione.OraFine = dto.OraFine;
        lezione.Argomento = dto.Argomento;
        lezione.Aula = dto.Aula;
        lezione.Attiva = dto.Attiva;
        lezione.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> DeleteLezione(long id)
    {
        var lezione = await _context.Lezioni.FindAsync(id);

        if (lezione == null)
        {
            return NotFound();
        }

        lezione.Attiva = false;
        lezione.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    private static LezioneDTO ToDTO(Lezione lezione)
    {
        var assegnazione = lezione.AssegnazioneDocenteClasse;

        return new LezioneDTO
        {
            Id = lezione.Id,
            AssegnazioneDocenteClasseId = lezione.AssegnazioneDocenteClasseId,
            ClasseId = assegnazione.ClasseId,
            DocenteNomeCompleto = $"{assegnazione.Docente.Cognome} {assegnazione.Docente.Nome}",
            ClasseNome = assegnazione.Classe.Nome,
            MateriaNome = assegnazione.Materia.Nome,
            Data = lezione.Data,
            OraInizio = lezione.OraInizio,
            OraFine = lezione.OraFine,
            Argomento = lezione.Argomento,
            Aula = lezione.Aula,
            Attiva = lezione.Attiva
        };
    }
}
