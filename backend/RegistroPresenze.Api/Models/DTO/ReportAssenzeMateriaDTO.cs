namespace RegistroPresenze.Api.Models.DTO;

public class ReportAssenzeMateriaDTO
{
    public long MateriaId { get; set; }
    public string MateriaNome { get; set; } = string.Empty;

    public int TotaleLezioni { get; set; }
    public int TotalePresenze { get; set; }
    public int TotaleAssenze { get; set; }
    public int TotaleRitardi { get; set; }
    public int TotaleUsciteAnticipate { get; set; }
    public int TotaleGiustificate { get; set; }

    public decimal PercentualeAssenze { get; set; }
}
