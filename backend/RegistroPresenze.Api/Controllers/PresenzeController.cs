using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;
using Microsoft.AspNetCore.Authorization;


namespace RegistroPresenze.Api.Controllers;

/// <summary>
/// Controller per la gestione delle presenze degli studenti alle lezioni.
/// Gestisce la registrazione, la consultazione e la modifica del registro presenze.
/// </summary>
[ApiController]
[Route("api/[controller]")]
[Authorize] // Richiede l'autenticazione JWT per tutti gli endpoint del controller
public class PresenzeController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public PresenzeController(ApplicationDbContext context)
    {
        _context = context;
    }

    /// <summary>
    /// Recupera l'ID del docente dal token JWT dell'utente autenticato.
    /// Utilizzato per applicare filtri di sicurezza basati sull'identità del docente.
    /// </summary>
    private long? GetDocenteIdFromToken()
    {
        var docenteIdValue = User.FindFirst("DocenteId")?.Value;

        if (long.TryParse(docenteIdValue, out var docenteId))
        {
            return docenteId;
        }

        return null;
    }

    /// <summary>
    /// Recupera l'ID dello studente dal token JWT dell'utente autenticato.
    /// Garantisce che uno studente possa visualizzare solo le proprie presenze.
    /// </summary>
    private long? GetStudenteIdFromToken()
    {
        var studenteIdValue = User.FindFirst("StudenteId")?.Value;

        if (long.TryParse(studenteIdValue, out var studenteId))
        {
            return studenteId;
        }

        return null;
    }

    /// <summary>
    /// Verifica se il docente autenticato ha il permesso di accedere (o modificare) una specifica lezione.
    /// Regola di business: un docente può gestire solo le presenze delle lezioni a lui assegnate.
    /// </summary>
    private async Task<bool> DocenteCanAccessLezione(long lezioneId)
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return false;
        }

        // Utilizza AnyAsync per una verifica efficiente dell'esistenza del legame tra lezione e docente
        return await _context.Lezioni
            .AnyAsync(l =>
                l.Id == lezioneId &&
                l.AssegnazioneDocenteClasse.DocenteId == docenteId);
    }

    /// <summary>
    /// Endpoint riservato all'Admin per ottenere l'elenco completo di tutte le presenze nel sistema.
    /// </summary>
    [HttpGet]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<List<PresenzaDTO>>> GetPresenze()
    {
        // Utilizzo intensivo di .Include() e .ThenInclude() per caricare l'intero grafo delle entità correlate
        // evitando il problema delle query N+1 (Eager Loading).
        var presenze = await _context.Presenze
            .Include(p => p.Studente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Classe)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Docente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Materia)
            .OrderBy(p => p.Lezione.Data)
            .ThenBy(p => p.Lezione.OraInizio)
            .ThenBy(p => p.Studente.Cognome)
            .ThenBy(p => p.Studente.Nome)
            .ToListAsync();

        return Ok(presenze.Select(ToDTO).ToList());
    }

    /// <summary>
    /// Recupera i dettagli di una singola registrazione di presenza tramite il suo ID.
    /// </summary>
    [HttpGet("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<PresenzaDTO>> GetPresenza(long id)
    {
        var presenza = await _context.Presenze
            .Include(p => p.Studente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Classe)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Docente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Materia)
            .FirstOrDefaultAsync(p => p.Id == id);

        if (presenza == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(presenza));
    }

    /// <summary>
    /// Ottiene l'elenco delle presenze registrate per una specifica lezione.
    /// Accessibile sia da Admin che da Docenti (previa verifica di titolarità della lezione).
    /// </summary>
    [HttpGet("lezione/{lezioneId:long}")]
    [Authorize(Roles = "Admin,Docente")]
    public async Task<ActionResult<List<PresenzaDTO>>> GetPresenzeByLezione(long lezioneId)
    {
        // Controllo di sicurezza: se l'utente è un docente, può vedere solo le presenze delle sue lezioni
        if (User.IsInRole("Docente") && !await DocenteCanAccessLezione(lezioneId))
        {
            return NotFound("Lezione non trovata.");
        }

        var lezioneExists = await _context.Lezioni
            .AnyAsync(l => l.Id == lezioneId);

        if (!lezioneExists)
        {
            return NotFound("Lezione non trovata.");
        }

        var presenze = await _context.Presenze
            .Include(p => p.Studente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Classe)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Docente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Materia)
            .Where(p => p.LezioneId == lezioneId)
            .OrderBy(p => p.Studente.Cognome)
            .ThenBy(p => p.Studente.Nome)
            .ToListAsync();

        return Ok(presenze.Select(ToDTO).ToList());
    }

    /// <summary>
    /// Genera la vista "Registro" per una lezione, includendo tutti gli studenti iscritti alla classe,
    /// indipendentemente dal fatto che abbiano già una presenza registrata o meno.
    /// </summary>
    [HttpGet("lezione/{lezioneId:long}/registro")]
    [Authorize(Roles = "Admin,Docente")]
    public async Task<ActionResult<List<RegistroLezioneStudenteDTO>>> GetRegistroLezione(long lezioneId)
    {
        var lezione = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
            .FirstOrDefaultAsync(l => l.Id == lezioneId);

        if (lezione == null)
        {
            return NotFound("Lezione non trovata.");
        }

        if (User.IsInRole("Docente") && !await DocenteCanAccessLezione(lezioneId))
        {
            return NotFound("Lezione non trovata.");
        }

        var classeId = lezione.AssegnazioneDocenteClasse.ClasseId;

        // Recupera gli studenti attualmente iscritti alla classe (DataFine == null indica iscrizione attiva)
        var studentiIscritti = await _context.IscrizioniClassi
            .Include(i => i.Studente)
            .Where(i =>
                i.ClasseId == classeId &&
                i.DataFine == null)
            .OrderBy(i => i.Studente.Cognome)
            .ThenBy(i => i.Studente.Nome)
            .ToListAsync();

        // Recupera le presenze già inserite per questa lezione
        var presenze = await _context.Presenze
            .Where(p => p.LezioneId == lezioneId)
            .ToListAsync();

        // Logica di aggregazione (Join in memoria) tra studenti iscritti e presenze registrate.
        // Se un'iscrizione non ha una presenza corrispondente, viene marcata come non registrata.
        var registro = studentiIscritti
            .Select(i =>
            {
                var presenza = presenze
                    .FirstOrDefault(p => p.StudenteId == i.StudenteId);

                return new RegistroLezioneStudenteDTO
                {
                    StudenteId = i.StudenteId,
                    StudenteNomeCompleto = $"{i.Studente.Cognome} {i.Studente.Nome}",

                    PresenzaId = presenza?.Id,
                    Stato = presenza?.Stato,
                    Nota = presenza?.Nota,

                    PresenzaRegistrata = presenza != null
                };
            })
            .ToList();

        return Ok(registro);
    }

    /// <summary>
    /// Salva in blocco lo stato del registro per un'intera lezione (Insert or Update).
    /// </summary>
    [HttpPost("lezione/{lezioneId:long}/registro")]
    [Authorize(Roles = "Admin,Docente")]
    public async Task<IActionResult> SalvaRegistroLezione(
        long lezioneId,
        List<SalvaPresenzaRegistroDTO> dto)
    {
        var lezione = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
            .FirstOrDefaultAsync(l => l.Id == lezioneId);

        if (lezione == null)
        {
            return NotFound("Lezione non trovata.");
        }

        if (User.IsInRole("Docente") && !await DocenteCanAccessLezione(lezioneId))
        {
            return NotFound("Lezione non trovata.");
        }

        // Regola di business: non è possibile modificare le presenze di una lezione terminata/disattivata
        if (!lezione.Attiva)
        {
            return BadRequest("La lezione non è attiva.");
        }

        var classeId = lezione.AssegnazioneDocenteClasse.ClasseId;

        // Validazione: controlla che non ci siano ID duplicati nella richiesta
        var studentiDuplicatiIds = dto
            .GroupBy(p => p.StudenteId)
            .Where(g => g.Count() > 1)
            .Select(g => g.Key)
            .ToList();

        if (studentiDuplicatiIds.Count > 0)
        {
            return BadRequest(
                $"Studenti duplicati nel registro: {string.Join(", ", studentiDuplicatiIds)}."
            );
        }

        var studentiIds = dto
            .Select(p => p.StudenteId)
            .ToList();

        // Verifica che tutti gli studenti per cui si sta salvando la presenza siano effettivamente iscritti alla classe
        var studentiIscrittiIds = await _context.IscrizioniClassi
            .Where(i =>
                i.ClasseId == classeId &&
                i.DataFine == null &&
                studentiIds.Contains(i.StudenteId))
            .Select(i => i.StudenteId)
            .ToListAsync();

        var studentiNonIscritti = studentiIds
            .Except(studentiIscrittiIds)
            .ToList();

        if (studentiNonIscritti.Count > 0)
        {
            return BadRequest("Uno o più studenti non sono iscritti alla classe della lezione.");
        }

        // Recupera le presenze esistenti per gestire l'aggiornamento
        var presenzeEsistenti = await _context.Presenze
            .Where(p =>
                p.LezioneId == lezioneId &&
                studentiIds.Contains(p.StudenteId))
            .ToListAsync();

        foreach (var item in dto)
        {
            var presenza = presenzeEsistenti
                .FirstOrDefault(p => p.StudenteId == item.StudenteId);

            if (presenza == null)
            {
                // Inserimento nuova presenza (C)
                presenza = new Presenza
                {
                    StudenteId = item.StudenteId,
                    LezioneId = lezioneId,
                    Stato = item.Stato,
                    Nota = item.Nota
                };

                _context.Presenze.Add(presenza);
            }
            else
            {
                // Aggiornamento presenza esistente (U)
                presenza.Stato = item.Stato;
                presenza.Nota = item.Nota;
                presenza.UpdatedAt = DateTime.UtcNow;
            }
        }

        // Effettua il commit di tutte le modifiche in una singola transazione database
        await _context.SaveChangesAsync();

        return NoContent();
    }

    /// <summary>
    /// Ottiene lo storico delle presenze per uno specifico studente.
    /// Se l'utente è uno studente, può vedere solo i propri dati.
    /// </summary>
    [HttpGet("studente/{studenteId:long}")]
    [Authorize(Roles = "Admin,Studente")]
    public async Task<ActionResult<List<PresenzaDTO>>> GetPresenzeByStudente(long studenteId)
    {
        // Controllo di sicurezza basato su JWT: lo studente non può vedere i dati di altri studenti
        if (User.IsInRole("Studente") && GetStudenteIdFromToken() != studenteId)
        {
            return NotFound("Studente non trovato.");
        }

        var studenteExists = await _context.Studenti
            .AnyAsync(s => s.Id == studenteId);

        if (!studenteExists)
        {
            return NotFound("Studente non trovato.");
        }

        var presenze = await _context.Presenze
            .Include(p => p.Studente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Classe)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Docente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Materia)
            .Where(p => p.StudenteId == studenteId)
            .OrderBy(p => p.Lezione.Data)
            .ThenBy(p => p.Lezione.OraInizio)
            .ToListAsync();

        return Ok(presenze.Select(ToDTO).ToList());
    }

    /// <summary>
    /// Crea manualmente una singola registrazione di presenza (solo Admin).
    /// </summary>
    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<PresenzaDTO>> CreatePresenza(CreatePresenzaDTO dto)
    {
        var studenteExists = await _context.Studenti
            .AnyAsync(s => s.Id == dto.StudenteId);

        if (!studenteExists)
        {
            return BadRequest("Studente non trovato.");
        }

        var lezione = await _context.Lezioni
            .Include(l => l.AssegnazioneDocenteClasse)
            .FirstOrDefaultAsync(l => l.Id == dto.LezioneId);

        if (lezione == null)
        {
            return BadRequest("Lezione non trovata.");
        }

        if (!lezione.Attiva)
        {
            return BadRequest("La lezione non è attiva.");
        }

        var classeId = lezione.AssegnazioneDocenteClasse.ClasseId;

        // Validazione incrociata: lo studente deve essere iscritto alla classe della lezione selezionata
        var iscrizioneAttivaExists = await _context.IscrizioniClassi
            .AnyAsync(i =>
                i.StudenteId == dto.StudenteId &&
                i.ClasseId == classeId &&
                i.DataFine == null);

        if (!iscrizioneAttivaExists)
        {
            return BadRequest("Lo studente non è iscritto alla classe della lezione.");
        }

        // Vincolo di unicità: non possono esserci due registrazioni per lo stesso studente nella stessa lezione
        var presenzaExists = await _context.Presenze
            .AnyAsync(p =>
                p.StudenteId == dto.StudenteId &&
                p.LezioneId == dto.LezioneId);

        if (presenzaExists)
        {
            return BadRequest("Esiste già una presenza per questo studente e questa lezione.");
        }

        var presenza = new Presenza
        {
            StudenteId = dto.StudenteId,
            LezioneId = dto.LezioneId,
            Stato = dto.Stato,
            Nota = dto.Nota
        };

        _context.Presenze.Add(presenza);
        await _context.SaveChangesAsync();

        // Ricarica l'entità completa per restituire il DTO con tutti i nomi (studente, docente, materia, classe)
        var presenzaCreata = await _context.Presenze
            .Include(p => p.Studente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Classe)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Docente)
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Materia)
            .FirstAsync(p => p.Id == presenza.Id);

        return CreatedAtAction(
            nameof(GetPresenza),
            new { id = presenza.Id },
            ToDTO(presenzaCreata)
        );
    }

    /// <summary>
    /// Aggiorna lo stato o la nota di una presenza esistente.
    /// </summary>
    [HttpPut("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdatePresenza(long id, UpdatePresenzaDTO dto)
    {
        var presenza = await _context.Presenze.FindAsync(id);

        if (presenza == null)
        {
            return NotFound();
        }

        presenza.Stato = dto.Stato;
        presenza.Nota = dto.Nota;
        presenza.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();

        return NoContent();
    }

    /// <summary>
    /// Elimina una registrazione di presenza.
    /// </summary>
    [HttpDelete("{id:long}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> DeletePresenza(long id)
    {
        var presenza = await _context.Presenze.FindAsync(id);

        if (presenza == null)
        {
            return NotFound();
        }

        _context.Presenze.Remove(presenza);
        await _context.SaveChangesAsync();

        return NoContent();
    }

    /// <summary>
    /// Metodo helper per mappare l'entità di dominio Presenza nel Data Transfer Object (DTO).
    /// Isola il modello del database dalla rappresentazione JSON restituita al client (API Contract).
    /// </summary>
    private static PresenzaDTO ToDTO(Presenza presenza)
    {
        var lezione = presenza.Lezione;
        var assegnazione = lezione.AssegnazioneDocenteClasse;

        return new PresenzaDTO
        {
            Id = presenza.Id,

            StudenteId = presenza.StudenteId,
            StudenteNomeCompleto = $"{presenza.Studente.Cognome} {presenza.Studente.Nome}",

            LezioneId = presenza.LezioneId,

            DataLezione = lezione.Data,
            OraInizio = lezione.OraInizio,
            OraFine = lezione.OraFine,

            ClasseNome = assegnazione.Classe.Nome,
            DocenteNomeCompleto = $"{assegnazione.Docente.Cognome} {assegnazione.Docente.Nome}",
            MateriaNome = assegnazione.Materia.Nome,

            Stato = presenza.Stato,
            Nota = presenza.Nota
        };
    }

}
