namespace RegistroPresenze.Api.Models.Entity;

public class Classe : EntityBase
{
    public string Nome { get; set; } = string.Empty;
    public string AnnoFormativo { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public bool Attiva { get; set; } = true;
    public long CorsoId { get; set; }
    public Corso? Corso { get; set; }
}