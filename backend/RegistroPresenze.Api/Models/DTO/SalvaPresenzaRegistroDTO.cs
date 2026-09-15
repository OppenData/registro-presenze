using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class SalvaPresenzaRegistroDTO
{
    public long StudenteId { get; set; }
    public StatoPresenza Stato { get; set; }
    public string? Nota { get; set; }
}

