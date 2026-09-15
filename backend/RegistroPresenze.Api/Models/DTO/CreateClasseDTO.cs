namespace RegistroPresenze.Api.Models.DTO;

public class CreateClasseDTO
{
    public string Nome { get; set; } = string.Empty;
    public string AnnoFormativo { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public long CorsoId { get; set; }

}
