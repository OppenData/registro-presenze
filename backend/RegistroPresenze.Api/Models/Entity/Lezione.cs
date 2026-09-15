namespace RegistroPresenze.Api.Models.Entity;

public class Lezione : EntityBase
{
    public long AssegnazioneDocenteClasseId { get; set; }
    public AssegnazioneDocenteClasse AssegnazioneDocenteClasse { get; set; } = null!;

    public DateOnly Data { get; set; }
    public TimeOnly OraInizio { get; set; }
    public TimeOnly OraFine { get; set; }

    public string? Argomento { get; set; }
    public string? Aula { get; set; }
    public bool Attiva { get; set; } = true;
}
