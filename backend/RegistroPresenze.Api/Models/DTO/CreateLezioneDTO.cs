namespace RegistroPresenze.Api.Models.DTO;

public class CreateLezioneDTO
{
    public long AssegnazioneDocenteClasseId { get; set; }
    public DateOnly Data { get; set; }
    public TimeOnly OraInizio { get; set; }
    public TimeOnly OraFine { get; set; }
    public string? Argomento { get; set; }
    public string? Aula { get; set; }
}
