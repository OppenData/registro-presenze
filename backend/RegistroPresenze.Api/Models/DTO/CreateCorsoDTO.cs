namespace RegistroPresenze.Api.Models.DTO;

public class CreateCorsoDTO
{
    public string Nome { get; set; } = string.Empty;
    public string? Codice { get; set; }
    public string? Descrizione { get; set; }
}
