using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;
using Microsoft.AspNetCore.Authorization;

namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ReportController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public ReportController(ApplicationDbContext context)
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

    private async Task<bool> DocenteCanAccessClasse(long classeId)
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return false;
        }

        return await _context.AssegnazioniDocentiClassi
            .AnyAsync(a =>
                a.DocenteId == docenteId &&
                a.ClasseId == classeId &&
                a.Attiva);
    }

    private async Task<bool> DocenteCanAccessStudente(long studenteId)
    {
        var docenteId = GetDocenteIdFromToken();

        if (docenteId == null)
        {
            return false;
        }

        return await _context.IscrizioniClassi
            .AnyAsync(i =>
                i.StudenteId == studenteId &&
                i.DataFine == null &&
                _context.AssegnazioniDocentiClassi.Any(a =>
                    a.DocenteId == docenteId &&
                    a.ClasseId == i.ClasseId &&
                    a.Attiva));
    }

    [HttpGet("studenti/{studenteId:long}/assenze")]
    [Authorize(Roles = "Admin,Docente,Studente")]
    public async Task<ActionResult<ReportAssenzeStudenteDTO>> GetReportAssenzeStudente(long studenteId)
    {
        if (User.IsInRole("Studente") && GetStudenteIdFromToken() != studenteId)
        {
            return NotFound("Studente non trovato.");
        }

        if (User.IsInRole("Docente") && !await DocenteCanAccessStudente(studenteId))
        {
            return NotFound("Studente non trovato.");
        }

        var studente = await _context.Studenti
            .FirstOrDefaultAsync(s => s.Id == studenteId);

        if (studente == null)
        {
            return NotFound("Studente non trovato.");
        }

        var presenze = await _context.Presenze
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
                    .ThenInclude(a => a.Materia)
            .Where(p => p.StudenteId == studenteId)
            .ToListAsync();

        var totaleLezioni = presenze
            .Select(p => p.LezioneId)
            .Distinct()
            .Count();

        var totalePresenze = presenze.Count(p => p.Stato == StatoPresenza.Presente);
        var totaleAssenze = presenze.Count(p => p.Stato == StatoPresenza.Assente);
        var totaleRitardi = presenze.Count(p => p.Stato == StatoPresenza.Ritardo);
        var totaleUsciteAnticipate = presenze.Count(p => p.Stato == StatoPresenza.UscitaAnticipata);
        var totaleGiustificate = presenze.Count(p => p.Stato == StatoPresenza.Giustificato);

        var percentualeAssenze = totaleLezioni == 0
            ? 0
            : (decimal)totaleAssenze / totaleLezioni * 100;

        var reportMaterie = presenze
            .GroupBy(p => new
            {
                p.Lezione.AssegnazioneDocenteClasse.MateriaId,
                p.Lezione.AssegnazioneDocenteClasse.Materia.Nome
            })
            .Select(gruppo =>
            {
                var presenzeMateria = gruppo.ToList();

                var totaleLezioniMateria = presenzeMateria
                    .Select(p => p.LezioneId)
                    .Distinct()
                    .Count();

                var totalePresenzeMateria = presenzeMateria.Count(p => p.Stato == StatoPresenza.Presente);
                var totaleAssenzeMateria = presenzeMateria.Count(p => p.Stato == StatoPresenza.Assente);
                var totaleRitardiMateria = presenzeMateria.Count(p => p.Stato == StatoPresenza.Ritardo);
                var totaleUsciteAnticipateMateria = presenzeMateria.Count(p => p.Stato == StatoPresenza.UscitaAnticipata);
                var totaleGiustificateMateria = presenzeMateria.Count(p => p.Stato == StatoPresenza.Giustificato);

                return new ReportAssenzeMateriaDTO
                {
                    MateriaId = gruppo.Key.MateriaId,
                    MateriaNome = gruppo.Key.Nome,
                    TotaleLezioni = totaleLezioniMateria,
                    TotalePresenze = totalePresenzeMateria,
                    TotaleAssenze = totaleAssenzeMateria,
                    TotaleRitardi = totaleRitardiMateria,
                    TotaleUsciteAnticipate = totaleUsciteAnticipateMateria,
                    TotaleGiustificate = totaleGiustificateMateria,
                    PercentualeAssenze = totaleLezioniMateria == 0
                        ? 0
                        : (decimal)totaleAssenzeMateria / totaleLezioniMateria * 100
                };
            })
            .OrderBy(r => r.MateriaNome)
            .ToList();

        var report = new ReportAssenzeStudenteDTO
        {
            StudenteId = studente.Id,
            StudenteNomeCompleto = $"{studente.Cognome} {studente.Nome}",
            TotaleLezioni = totaleLezioni,
            TotalePresenze = totalePresenze,
            TotaleAssenze = totaleAssenze,
            TotaleRitardi = totaleRitardi,
            TotaleUsciteAnticipate = totaleUsciteAnticipate,
            TotaleGiustificate = totaleGiustificate,
            PercentualeAssenze = percentualeAssenze,
            Materie = reportMaterie
        };

        return Ok(report);
    }

    [HttpGet("classi/{classeId:long}/assenze")]
    [Authorize(Roles = "Admin,Docente")]
    public async Task<ActionResult<ReportAssenzeClasseDTO>> GetReportAssenzeClasse(long classeId)
    {
        if (User.IsInRole("Docente") && !await DocenteCanAccessClasse(classeId))
        {
            return NotFound("Classe non trovata.");
        }

        var classe = await _context.Classi
            .FirstOrDefaultAsync(c => c.Id == classeId);

        if (classe == null)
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

        var studentiIds = studenti
            .Select(s => s.Id)
            .ToList();

        var presenze = await _context.Presenze
            .Include(p => p.Lezione)
                .ThenInclude(l => l.AssegnazioneDocenteClasse)
            .Where(p =>
                studentiIds.Contains(p.StudenteId) &&
                p.Lezione.AssegnazioneDocenteClasse.ClasseId == classeId)
            .ToListAsync();

        var reportStudenti = studenti
            .Select(studente =>
            {
                var presenzeStudente = presenze
                    .Where(p => p.StudenteId == studente.Id)
                    .ToList();

                var totaleLezioni = presenzeStudente
                    .Select(p => p.LezioneId)
                    .Distinct()
                    .Count();
                var totalePresenze = presenzeStudente.Count(p => p.Stato == StatoPresenza.Presente);
                var totaleAssenze = presenzeStudente.Count(p => p.Stato == StatoPresenza.Assente);
                var totaleRitardi = presenzeStudente.Count(p => p.Stato == StatoPresenza.Ritardo);
                var totaleUsciteAnticipate = presenzeStudente.Count(p => p.Stato == StatoPresenza.UscitaAnticipata);
                var totaleGiustificate = presenzeStudente.Count(p => p.Stato == StatoPresenza.Giustificato);

                return new ReportAssenzeStudenteDTO
                {
                    StudenteId = studente.Id,
                    StudenteNomeCompleto = $"{studente.Cognome} {studente.Nome}",
                    TotaleLezioni = totaleLezioni,
                    TotalePresenze = totalePresenze,
                    TotaleAssenze = totaleAssenze,
                    TotaleRitardi = totaleRitardi,
                    TotaleUsciteAnticipate = totaleUsciteAnticipate,
                    TotaleGiustificate = totaleGiustificate,
                    PercentualeAssenze = totaleLezioni == 0
                        ? 0
                        : (decimal)totaleAssenze / totaleLezioni * 100
                };
            })
            .ToList();

        var totaleLezioniClasse = presenze
            .Select(p => p.LezioneId)
            .Distinct()
            .Count();
        var totaleAssenzeClasse = reportStudenti.Sum(r => r.TotaleAssenze);

        var totaleRegistrazioniClasse = reportStudenti.Sum(r => r.TotalePresenze)
            + reportStudenti.Sum(r => r.TotaleAssenze)
            + reportStudenti.Sum(r => r.TotaleRitardi)
            + reportStudenti.Sum(r => r.TotaleUsciteAnticipate)
            + reportStudenti.Sum(r => r.TotaleGiustificate);

        var report = new ReportAssenzeClasseDTO
        {
            ClasseId = classe.Id,
            ClasseNome = classe.Nome,
            TotaleStudenti = reportStudenti.Count,
            TotaleLezioni = totaleLezioniClasse,
            TotalePresenze = reportStudenti.Sum(r => r.TotalePresenze),
            TotaleAssenze = totaleAssenzeClasse,
            TotaleRitardi = reportStudenti.Sum(r => r.TotaleRitardi),
            TotaleUsciteAnticipate = reportStudenti.Sum(r => r.TotaleUsciteAnticipate),
            TotaleGiustificate = reportStudenti.Sum(r => r.TotaleGiustificate),
            PercentualeAssenze = totaleRegistrazioniClasse == 0
                ? 0
                : (decimal)totaleAssenzeClasse / totaleRegistrazioniClasse * 100,
            Studenti = reportStudenti
        };

        return Ok(report);
    }
}
