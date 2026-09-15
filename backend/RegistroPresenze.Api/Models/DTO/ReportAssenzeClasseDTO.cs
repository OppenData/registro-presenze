namespace RegistroPresenze.Api.Models.DTO;

public class ReportAssenzeClasseDTO
{
    public long ClasseId { get; set; }
    public string ClasseNome { get; set; } = string.Empty;

    public int TotaleStudenti { get; set; }
    public int TotaleLezioni { get; set; }
    public int TotalePresenze { get; set; }
    public int TotaleAssenze { get; set; }
    public int TotaleRitardi { get; set; }
    public int TotaleUsciteAnticipate { get; set; }
    public int TotaleGiustificate { get; set; }

    public decimal PercentualeAssenze { get; set; }

    public List<ReportAssenzeStudenteDTO> Studenti { get; set; } = new();
}
