namespace RegistroPresenze.Api.Models.DTO;

public class CreateIscrizioneClasseDTO
{
    public long StudenteId { get; set; }
    public long ClasseId { get; set; }
    public DateOnly DataInizio { get; set; }
}
