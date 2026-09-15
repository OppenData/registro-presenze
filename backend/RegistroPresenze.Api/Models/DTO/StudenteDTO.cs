using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class StudenteDTO
{
    public long Id { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string Cognome { get; set; } = string.Empty;

    public string? Email { get; set; }
    public string? Telefono { get; set; }
    public string? Matricola { get; set; }
    public string? CodiceFiscale { get; set; }


    public DateOnly? DataNascita { get; set; }
    public StatoStudente Stato { get; set; }
}
