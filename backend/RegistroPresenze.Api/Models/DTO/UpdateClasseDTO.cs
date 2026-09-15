namespace RegistroPresenze.Api.Models.DTO;

public class UpdateClasseDTO
{
    public string Nome { get; set; } = string.Empty;
    public string AnnoFormativo { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public bool Attiva { get; set; } = true;
    public long CorsoId { get; set; }
}

