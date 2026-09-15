namespace RegistroPresenze.Api.Models.DTO;

public class AssegnazioneDocenteClasseDTO
{
    public long Id { get; set; }

    public long DocenteId { get; set; }
    public string DocenteNomeCompleto { get; set; } = string.Empty;

    public long ClasseId { get; set; }
    public string ClasseNome { get; set; } = string.Empty;

    public long MateriaId { get; set; }
    public string MateriaNome { get; set; } = string.Empty;

    public DateOnly? DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }
    public bool Attiva { get; set; }
}

