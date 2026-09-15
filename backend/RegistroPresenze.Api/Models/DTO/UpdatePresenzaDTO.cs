using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class UpdatePresenzaDTO
{
    public StatoPresenza Stato { get; set; }
    public string? Nota { get; set; }
}
