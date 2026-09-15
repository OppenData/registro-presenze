using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class UtenteDTO
{
    public long Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public RuoloUtente Ruolo { get; set; }
    public bool Attivo { get; set; }
    public long? DocenteId { get; set; }
    public long? StudenteId { get; set; }
    public string? DocenteNomeCompleto { get; set; }
    public string? StudenteNomeCompleto { get; set; }

}