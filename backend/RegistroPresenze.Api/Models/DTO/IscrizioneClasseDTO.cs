using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class IscrizioneClasseDTO
{
    public long Id { get; set; }

    public long StudenteId { get; set; }
    public string StudenteNomeCompleto { get; set; } = string.Empty;

    public long ClasseId { get; set; }
    public string ClasseNome { get; set; } = string.Empty;

    public DateOnly DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }
    public MotivoFineIscrizione? MotivoFine { get; set; }
}
