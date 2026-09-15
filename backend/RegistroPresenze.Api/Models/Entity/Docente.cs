namespace RegistroPresenze.Api.Models.Entity;

public class Docente : EntityBase
{
    public string Nome { get; set; } = string.Empty;
    public string Cognome { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public bool Attivo { get; set; } = true;
}