using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class CreatePresenzaDTO
{
    public long StudenteId { get; set; }
    public long LezioneId { get; set; }
    public StatoPresenza Stato { get; set; }
    public string? Nota { get; set; }
}
