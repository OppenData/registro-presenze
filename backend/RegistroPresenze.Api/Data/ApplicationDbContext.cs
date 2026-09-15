using Microsoft.EntityFrameworkCore;
using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Data;

/// <summary>
/// Contesto del database per l'applicazione Registro Presenze.
/// Gestisce la configurazione di Entity Framework Core e la mappatura tra le entità C# e le tabelle del database.
/// </summary>
public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    // Definizione dei DbSet: ogni DbSet rappresenta una tabella nel database.
    // EF Core mappa automaticamente il nome della proprietà al nome della tabella.
    public DbSet<Studente> Studenti { get; set; }
    public DbSet<Docente> Docenti { get; set; }
    public DbSet<Materia> Materie { get; set; }
    public DbSet<Corso> Corsi { get; set; }
    public DbSet<Classe> Classi { get; set; }
    public DbSet<IscrizioneClasse> IscrizioniClassi { get; set; }
    public DbSet<AssegnazioneDocenteClasse> AssegnazioniDocentiClassi { get; set; }
    public DbSet<Lezione> Lezioni { get; set; }
    public DbSet<Presenza> Presenze { get; set; }
    public DbSet<Utente> Utenti { get; set; }

    /// <summary>
    /// Configurazione avanzata del modello tramite Fluent API.
    /// Viene invocato durante l'inizializzazione del modello per definire relazioni, indici e vincoli.
    /// </summary>
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Configurazione della relazione tra Classe e Corso.
        // Viene impostato DeleteBehavior.Restrict per impedire la cancellazione di un corso
        // se sono presenti classi associate, garantendo l'integrità referenziale.
        modelBuilder.Entity<Classe>()
            .HasOne(c => c.Corso)
            .WithMany(c => c.Classi)
            .HasForeignKey(c => c.CorsoId)
            .OnDelete(DeleteBehavior.Restrict);

        // Definizione di un indice univoco composto sulla tabella Presenze.
        // Questo vincolo garantisce che uno studente non possa avere più di una registrazione
        // di presenza (o assenza) per la stessa lezione.
        modelBuilder.Entity<Presenza>()
            .HasIndex(p => new { p.StudenteId, p.LezioneId })
            .IsUnique();
    }
}
