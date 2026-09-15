namespace RegistroPresenze.Api.Models.DTO;

public class UpdateCorsoDTO
{
    public string Nome { get; set; } = string.Empty;
    public string? Codice { get; set; }
    public string? Descrizione { get; set; }
    public bool Attivo { get; set; } = true;
}
