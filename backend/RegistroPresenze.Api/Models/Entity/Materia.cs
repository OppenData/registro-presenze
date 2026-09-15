namespace RegistroPresenze.Api.Models.Entity;

public class Materia : EntityBase
{
    public string Nome { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public bool Attiva { get; set; } = true;
}
