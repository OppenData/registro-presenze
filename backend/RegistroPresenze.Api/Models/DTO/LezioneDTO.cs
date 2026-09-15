namespace RegistroPresenze.Api.Models.DTO;

public class LezioneDTO
{
    public long Id { get; set; }

    public long AssegnazioneDocenteClasseId { get; set; }
    public long ClasseId { get; set; }


    public string DocenteNomeCompleto { get; set; } = string.Empty;
    public string ClasseNome { get; set; } = string.Empty;
    public string MateriaNome { get; set; } = string.Empty;

    public DateOnly Data { get; set; }
    public TimeOnly OraInizio { get; set; }
    public TimeOnly OraFine { get; set; }

    public string? Argomento { get; set; }
    public string? Aula { get; set; }
    public bool Attiva { get; set; }
}