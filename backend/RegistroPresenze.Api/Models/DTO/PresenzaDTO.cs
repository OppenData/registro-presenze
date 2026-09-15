using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class PresenzaDTO
{
    public long Id { get; set; }

    public long StudenteId { get; set; }
    public string StudenteNomeCompleto { get; set; } = string.Empty;

    public long LezioneId { get; set; }

    public DateOnly DataLezione { get; set; }
    public TimeOnly OraInizio { get; set; }
    public TimeOnly OraFine { get; set; }

    public string ClasseNome { get; set; } = string.Empty;
    public string DocenteNomeCompleto { get; set; } = string.Empty;
    public string MateriaNome { get; set; } = string.Empty;

    public StatoPresenza Stato { get; set; }
    public string? Nota { get; set; }
}

