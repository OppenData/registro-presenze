using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;
using System.Security.Claims;

namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Admin")]
public class UtentiController : ControllerBase
{
    private readonly ApplicationDbContext _context;
    private readonly PasswordHasher<Utente> _passwordHasher = new();

    public UtentiController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<UtenteDTO>>> GetUtenti()
    {
        var utenti = await _context.Utenti
            .Include(u => u.Docente)
            .Include(u => u.Studente)
            .OrderBy(u => u.Email)
            .ToListAsync();

        return Ok(utenti.Select(ToDTO).ToList());
    }

    [HttpGet("{id:long}")]
    public async Task<ActionResult<UtenteDTO>> GetUtente(long id)
    {
        var utente = await _context.Utenti
            .Include(u => u.Docente)
            .Include(u => u.Studente)
            .FirstOrDefaultAsync(u => u.Id == id);


        if (utente == null)
        {
            return NotFound();
        }

        return Ok(ToDTO(utente));
    }

    [HttpPost]
    public async Task<ActionResult<UtenteDTO>> CreateUtente(CreateUtenteDTO dto)
    {
        var email = dto.Email.Trim().ToLower();

        if (string.IsNullOrWhiteSpace(email))
        {
            return BadRequest("Email obbligatoria.");
        }

        if (string.IsNullOrWhiteSpace(dto.Password))
        {
            return BadRequest("Password obbligatoria.");
        }

        if (!Enum.IsDefined(typeof(RuoloUtente), dto.Ruolo))
        {
            return BadRequest("Ruolo non valido.");
        }

        var emailExists = await _context.Utenti
            .AnyAsync(u => u.Email.ToLower() == email);

        if (emailExists)
        {
            return BadRequest("Email gia utilizzata.");
        }

        var validazioneCollegamenti = await ValidaCollegamentiRuolo(
            dto.Ruolo,
            dto.DocenteId,
            dto.StudenteId
        );

        if (validazioneCollegamenti != null)
        {
            return BadRequest(validazioneCollegamenti);
        }

        var utente = new Utente
        {
            Email = email,
            Ruolo = dto.Ruolo,
            Attivo = true,
            DocenteId = dto.Ruolo == RuoloUtente.Docente ? dto.DocenteId : null,
            StudenteId = dto.Ruolo == RuoloUtente.Studente ? dto.StudenteId : null
        };

        utente.PasswordHash = _passwordHasher.HashPassword(utente, dto.Password);

        _context.Utenti.Add(utente);
        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetUtente),
            new { id = utente.Id },
            ToDTO(utente)
        );
    }

    private long? GetCurrentUserId()
    {
        var userIdValue = User.FindFirstValue(ClaimTypes.NameIdentifier);

        if (long.TryParse(userIdValue, out var userId))
        {
            return userId;
        }

        return null;
    }


    [HttpPut("{id:long}")]
    public async Task<IActionResult> UpdateUtente(long id, UpdateUtenteDTO dto)
    {
        var utente = await _context.Utenti.FindAsync(id);

        if (utente == null)
        {
            return NotFound();
        }

        var currentUserId = GetCurrentUserId();

        if (currentUserId == id && !dto.Attivo)
        {
            return BadRequest("Non puoi disattivare il tuo account.");
        }

        if (currentUserId == id && dto.Ruolo != RuoloUtente.Admin)
        {
            return BadRequest("Non puoi rimuovere il ruolo Admin dal tuo account.");
        }

        if (utente.Ruolo == RuoloUtente.Admin && !dto.Attivo)
        {
            var altriAdminAttivi = await _context.Utenti.AnyAsync(u =>
                u.Id != id &&
                u.Ruolo == RuoloUtente.Admin &&
                u.Attivo);

            if (!altriAdminAttivi)
            {
                return BadRequest("Deve rimanere almeno un amministratore attivo.");
            }
        }



        var email = dto.Email.Trim().ToLower();

        if (string.IsNullOrWhiteSpace(email))
        {
            return BadRequest("Email obbligatoria.");
        }

        if (!Enum.IsDefined(typeof(RuoloUtente), dto.Ruolo))
        {
            return BadRequest("Ruolo non valido.");
        }

        var emailExists = await _context.Utenti
            .AnyAsync(u => u.Id != id && u.Email.ToLower() == email);

        if (emailExists)
        {
            return BadRequest("Email gia utilizzata.");
        }

        var validazioneCollegamenti = await ValidaCollegamentiRuolo(
            dto.Ruolo,
            dto.DocenteId,
            dto.StudenteId
        );

        if (validazioneCollegamenti != null)
        {
            return BadRequest(validazioneCollegamenti);
        }

        utente.Email = email;
        utente.Ruolo = dto.Ruolo;
        utente.Attivo = dto.Attivo;
        utente.DocenteId = dto.Ruolo == RuoloUtente.Docente ? dto.DocenteId : null;
        utente.StudenteId = dto.Ruolo == RuoloUtente.Studente ? dto.StudenteId : null;
        utente.UpdatedAt = DateTime.UtcNow;

        if (!string.IsNullOrWhiteSpace(dto.Password))
        {
            utente.PasswordHash = _passwordHasher.HashPassword(utente, dto.Password);
        }

        await _context.SaveChangesAsync();

        return NoContent();
    }

    private async Task<string?> ValidaCollegamentiRuolo(
        RuoloUtente ruolo,
        long? docenteId,
        long? studenteId)
    {
        if (ruolo == RuoloUtente.Admin)
        {
            return null;
        }

        if (ruolo == RuoloUtente.Docente)
        {
            if (docenteId == null)
            {
                return "Per un utente docente serve DocenteId.";
            }

            var docenteExists = await _context.Docenti.AnyAsync(d => d.Id == docenteId);

            if (!docenteExists)
            {
                return "Docente non trovato.";
            }

            return null;
        }

        if (ruolo == RuoloUtente.Studente)
        {
            if (studenteId == null)
            {
                return "Per un utente studente serve StudenteId.";
            }

            var studenteExists = await _context.Studenti.AnyAsync(s => s.Id == studenteId);

            if (!studenteExists)
            {
                return "Studente non trovato.";
            }

            return null;
        }

        return "Ruolo non valido.";
    }

    private static UtenteDTO ToDTO(Utente utente)
    {
        return new UtenteDTO
        {
            Id = utente.Id,
            Email = utente.Email,
            Ruolo = utente.Ruolo,
            Attivo = utente.Attivo,
            DocenteId = utente.DocenteId,
            StudenteId = utente.StudenteId,
            DocenteNomeCompleto = utente.Docente != null
              ? $"{utente.Docente.Nome} {utente.Docente.Cognome}"
              : null,
          StudenteNomeCompleto = utente.Studente != null
              ? $"{utente.Studente.Nome} {utente.Studente.Cognome}"
              : null,
        };
    }
}
