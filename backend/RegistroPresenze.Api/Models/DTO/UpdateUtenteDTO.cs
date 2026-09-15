using RegistroPresenze.Api.Models.Entity;

  namespace RegistroPresenze.Api.Models.DTO;
  public class UpdateUtenteDTO
  {
      public string Email { get; set; } = string.Empty;

      public string? Password { get; set; }

      public RuoloUtente Ruolo { get; set; }

      public bool Attivo { get; set; }

      public long? DocenteId { get; set; }

      public long? StudenteId { get; set; }
  }