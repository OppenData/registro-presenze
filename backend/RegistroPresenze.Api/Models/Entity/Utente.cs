namespace RegistroPresenze.Api.Models.Entity;

public class Utente : EntityBase
{
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;

    public RuoloUtente Ruolo { get; set; }

    public bool Attivo { get; set; } = true;

    public long? DocenteId { get; set; }
    public Docente? Docente { get; set; }

    public long? StudenteId { get; set; }
    public Studente? Studente { get; set; }
}
