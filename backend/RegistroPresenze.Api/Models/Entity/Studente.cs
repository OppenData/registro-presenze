namespace RegistroPresenze.Api.Models.Entity;

public class Studente : EntityBase
{
    public string Nome { get; set; } = string.Empty;
    public string Cognome { get; set; } = string.Empty;

    public string? Email { get; set; }
    public string? Telefono { get; set; }
    public string? Matricola { get; set; }
    public string? CodiceFiscale { get; set; }


    public DateOnly? DataNascita { get; set; }
    public StatoStudente Stato { get; set; } = StatoStudente.Attivo;

    public DateOnly? DataDiploma { get; set; }
    public DateOnly? DataRitiro { get; set; }

}
