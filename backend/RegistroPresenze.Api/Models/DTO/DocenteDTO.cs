namespace RegistroPresenze.Api.Models.DTO;

public class DocenteDTO
{
    public long Id { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string Cognome { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public bool Attivo { get; set; }
}
