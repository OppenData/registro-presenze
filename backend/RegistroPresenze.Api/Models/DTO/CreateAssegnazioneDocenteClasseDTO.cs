namespace RegistroPresenze.Api.Models.DTO;

public class CreateAssegnazioneDocenteClasseDTO
{
    public long DocenteId { get; set; }
    public long ClasseId { get; set; }
    public long MateriaId { get; set; }
    public DateOnly? DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }
}
