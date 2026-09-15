namespace RegistroPresenze.Api.Models.Entity;

public class Presenza : EntityBase
{
    public long StudenteId { get; set; }
    public Studente Studente { get; set; } = null!;

    public long LezioneId { get; set; }
    public Lezione Lezione { get; set; } = null!;

    public StatoPresenza Stato { get; set; } = StatoPresenza.Presente;
    public string? Nota { get; set; }
}
