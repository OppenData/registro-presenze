using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.Entity;
using RegistroPresenze.Api.Models.DTO;
using Microsoft.AspNetCore.Authorization;

namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Admin")]

public class StudentiController : ControllerBase
{
    private readonly ApplicationDbContext _context;
    public StudentiController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<StudenteDTO>>> GetStudenti()
    {
        var studenti = await _context.Studenti
            .OrderBy(s => s.Cognome)
            .ThenBy(s => s.Nome)
            .ToListAsync();

        return Ok(studenti.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<StudenteDTO>> GetStudente(long id)
    {
        var studente = await _context.Studenti.FindAsync(id);

        if (studente == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(studente));
    }

    [HttpGet("{id:long}/classe-attiva")]
    public async Task<ActionResult<ClasseDTO>> GetClasseAttivaStudente(long id)
    {
        var studenteExists = await _context.Studenti.AnyAsync(s => s.Id == id);

        if (!studenteExists)
        {
            return NotFound("Studente non trovato.");
        }

        var classe = await _context.IscrizioniClassi
            .Include(i => i.Classe)
                .ThenInclude(c => c.Corso)
            .Where(i =>
                i.StudenteId == id &&
                i.DataFine == null)
            .Select(i => i.Classe)
            .FirstOrDefaultAsync();

        if (classe == null)
        {
            return NoContent();
        }

        return Ok(ToClasseDTO(classe));
    }

    [HttpGet("classe/{classeId:long}")]
    public async Task<ActionResult<List<StudenteDTO>>> GetStudentiByClasse(long classeId)
    {
        var classeExists = await _context.Classi.AnyAsync(c => c.Id == classeId);

        if (!classeExists)
        {
            return NotFound("Classe non trovata.");
        }

        var studenti = await _context.IscrizioniClassi
            .Include(i => i.Studente)
            .Where(i =>
                i.ClasseId == classeId &&
                i.DataFine == null)
            .Select(i => i.Studente)
            .OrderBy(s => s.Cognome)
            .ThenBy(s => s.Nome)
            .ToListAsync();

        return Ok(studenti.Select(ToDTO).ToList());
    }

    [HttpPost]
    public async Task<ActionResult<StudenteDTO>> CreateStudente(CreateStudenteDTO dto)
    {
        var studente = new Studente
        {
            Nome = dto.Nome,
            Cognome = dto.Cognome,
            Email = dto.Email,
            Telefono = dto.Telefono,
            Matricola = dto.Matricola,
            CodiceFiscale = dto.CodiceFiscale,
            DataNascita = dto.DataNascita,
            Stato = StatoStudente.Attivo
        };

        _context.Studenti.Add(studente);
        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetStudente),
            new { id = studente.Id },
            ToDTO(studente)
        );
    }

    [HttpPost("classe/{classeId:long}")]
    public async Task<ActionResult<StudenteDTO>> CreateStudenteInClasse(
        long classeId,
        CreateStudenteDTO dto)
    {
        var classeExists = await _context.Classi.AnyAsync(c => c.Id == classeId);

        if (!classeExists)
        {
            return NotFound("Classe non trovata.");
        }
        var studente = new Studente
        {
            Nome = dto.Nome,
            Cognome = dto.Cognome,
            Email = dto.Email,
            Telefono = dto.Telefono,
            Matricola = dto.Matricola,
            CodiceFiscale = dto.CodiceFiscale,
            DataNascita = dto.DataNascita,
            Stato = StatoStudente.Attivo
        };

        var iscrizione = new IscrizioneClasse
        {
            Studente = studente,
            ClasseId = classeId,
            DataInizio = DateOnly.FromDateTime(DateTime.UtcNow)
        };

        _context.Studenti.Add(studente);
        _context.IscrizioniClassi.Add(iscrizione);

        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetStudente),
            new { id = studente.Id },
            ToDTO(studente)
        );
    }

    [HttpPut("{id:long}/stato/{stato:int}")]
    public async Task<IActionResult> CambiaStatoStudente(long id, StatoStudente stato)
    {
        if (!Enum.IsDefined(typeof(StatoStudente), stato))
        {
            return BadRequest("Stato studente non valido.");
        }

        var studente = await _context.Studenti.FindAsync(id);

        if (studente == null)
        {
            return NotFound();
        }

        studente.Stato = stato;
        studente.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpPut("{id:long}")]
    public async Task<IActionResult> UpdateStudente(long id, UpdateStudenteDTO dto)
    {
        var studente = await _context.Studenti.FindAsync(id);

        if (studente == null)
        {
            return NotFound();
        }

        studente.Nome = dto.Nome;
        studente.Cognome = dto.Cognome;
        studente.Email = dto.Email;
        studente.Telefono = dto.Telefono;
        studente.Matricola = dto.Matricola;
        studente.CodiceFiscale = dto.CodiceFiscale;
        studente.DataNascita = dto.DataNascita;
        studente.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpPut("{id:long}/classe/{classeId:long}")]
    public async Task<IActionResult> CambiaClasseStudente(long id, long classeId)
    {
        var studenteExists = await _context.Studenti.AnyAsync(s => s.Id == id);

        if (!studenteExists)
        {
            return NotFound("Studente non trovato.");
        }

        var classeExists = await _context.Classi.AnyAsync(c => c.Id == classeId);

        if (!classeExists)
        {
            return BadRequest("Classe non trovata.");
        }

        var iscrizioneAttiva = await _context.IscrizioniClassi
            .FirstOrDefaultAsync(i =>
                i.StudenteId == id &&
                i.DataFine == null);

        if (iscrizioneAttiva?.ClasseId == classeId)
        {
            return NoContent();
        }

        var oggi = DateOnly.FromDateTime(DateTime.UtcNow);

        if (iscrizioneAttiva != null)
        {
            iscrizioneAttiva.DataFine = oggi;
            iscrizioneAttiva.MotivoFine = MotivoFineIscrizione.CambioClasse;
            iscrizioneAttiva.UpdatedAt = DateTime.UtcNow;
        }

        var nuovaIscrizione = new IscrizioneClasse
        {
            StudenteId = id,
            ClasseId = classeId,
            DataInizio = oggi
        };

        _context.IscrizioniClassi.Add(nuovaIscrizione);
        await _context.SaveChangesAsync();

        return NoContent();
    }

    [HttpDelete("{id:long}")]
    public async Task<IActionResult> DeleteStudente(long id)
    {
        var studente = await _context.Studenti.FindAsync(id);

        if (studente == null)
        {
            return NotFound();
        }

        studente.Stato = StatoStudente.Ritirato;
        studente.DataRitiro ??= DateOnly.FromDateTime(DateTime.UtcNow);
        studente.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }
    private static StudenteDTO ToDTO(Studente studente)
    {
        return new StudenteDTO
        {
            Id = studente.Id,
            Nome = studente.Nome,
            Cognome = studente.Cognome,
            Email = studente.Email,
            Telefono = studente.Telefono,
            Matricola = studente.Matricola,
            CodiceFiscale = studente.CodiceFiscale,
            DataNascita = studente.DataNascita,
            Stato = studente.Stato
        };
    }

    private static ClasseDTO ToClasseDTO(Classe classe)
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
