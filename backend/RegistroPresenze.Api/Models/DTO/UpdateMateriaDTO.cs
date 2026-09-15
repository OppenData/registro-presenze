namespace RegistroPresenze.Api.Models.DTO;

public class UpdateMateriaDTO
{
    public string Nome { get; set; } = string.Empty;
    public string? Descrizione { get; set; }
    public bool Attiva { get; set; }
}