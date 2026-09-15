namespace RegistroPresenze.Api.Models.DTO;

public class UpdateAssegnazioneDocenteClasseDTO
{
    public long MateriaId { get; set; }
    public DateOnly? DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }
    public bool Attiva { get; set; }
}
