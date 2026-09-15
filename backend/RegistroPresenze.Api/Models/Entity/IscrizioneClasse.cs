
namespace RegistroPresenze.Api.Models.Entity;

public class IscrizioneClasse : EntityBase
{
    public long StudenteId { get; set; }
    public Studente Studente { get; set; } = null!;

    public long ClasseId { get; set; }
    public Classe Classe { get; set; } = null!;

    public DateOnly DataInizio { get; set; }
    public DateOnly? DataFine { get; set; }

    public MotivoFineIscrizione? MotivoFine { get; set; }
}
