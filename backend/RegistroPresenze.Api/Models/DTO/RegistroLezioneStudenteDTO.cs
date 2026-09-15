using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class RegistroLezioneStudenteDTO
{
    public long StudenteId { get; set; }
    public string StudenteNomeCompleto { get; set; } = string.Empty;

    public long? PresenzaId { get; set; }

    public StatoPresenza? Stato { get; set; }
    public string? Nota { get; set; }

    public bool PresenzaRegistrata { get; set; }
}

