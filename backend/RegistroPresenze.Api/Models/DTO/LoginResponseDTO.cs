namespace RegistroPresenze.Api.Models.DTO;

public class LoginResponseDTO
{
    public string Token { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Ruolo { get; set; } = string.Empty;

    public long? DocenteId { get; set; }
    public long? StudenteId { get; set; }

    public string? DocenteNomeCompleto { get; set; }
    public string? StudenteNomeCompleto { get; set; }
}
