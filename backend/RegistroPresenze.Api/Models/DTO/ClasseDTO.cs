
namespace RegistroPresenze.Api.Models.DTO;

public class ClasseDTO
{
    public long Id { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string AnnoFormativo { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public bool Attiva { get; set; }

    public long CorsoId { get; set; }
    public string CorsoNome { get; set; } = string.Empty;

}

