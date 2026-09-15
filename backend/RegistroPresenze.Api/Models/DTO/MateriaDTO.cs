namespace RegistroPresenze.Api.Models.DTO;

public class MateriaDTO
{
    public long Id { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public bool Attiva { get; set; }
}
