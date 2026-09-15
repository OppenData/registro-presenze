using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class CreateUtenteDTO
{
    public string Email { get; set; } = string.Empty;

    public string Password { get; set; } = string.Empty;

    public RuoloUtente Ruolo { get; set; }

    public long? DocenteId { get; set; }

    public long? StudenteId { get; set; }
}