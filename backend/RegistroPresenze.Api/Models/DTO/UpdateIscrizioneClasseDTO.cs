using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Models.DTO;

public class UpdateIscrizioneClasseDTO
{
    public DateOnly DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }
    public MotivoFineIscrizione? MotivoFine { get; set; }
}

