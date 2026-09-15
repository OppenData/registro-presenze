namespace RegistroPresenze.Api.Models.Entity;

public class Corso : EntityBase
{
    public string Nome { get; set; } = string.Empty;
    public string? Codice { get; set; }
    public string? Descrizione { get; set; }
    public bool Attivo { get; set; } = true;

    public ICollection<Classe> Classi { get; set; } = new List<Classe>();
}
