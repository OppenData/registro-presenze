namespace RegistroPresenze.Api.Models.Entity;

public class AssegnazioneDocenteClasse : EntityBase
{
    public long DocenteId { get; set; }
    public Docente Docente { get; set; } = null!;

    public long ClasseId { get; set; }
    public Classe Classe { get; set; } = null!;

    public long MateriaId { get; set; }
    public Materia Materia { get; set; } = null!;

    public DateOnly? DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }

    public bool Attiva { get; set; } = true;
}
