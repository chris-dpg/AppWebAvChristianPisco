using MicroserviceSongControllerV5.Models;
using Microsoft.EntityFrameworkCore;

namespace MicroserviceSongControllerV5.Data;

/// <summary>
/// Contexto de EF Core para la base de datos BDD_PoliMusic_Song.
/// Enfoque database-first: la tabla [TBL_SONG] ya existe, por lo que no se usan migraciones
/// ni EnsureCreated; únicamente se mapea la entidad a la tabla existente.
/// </summary>
public class PoliMusicSongDbContext : DbContext
{
    public PoliMusicSongDbContext(DbContextOptions<PoliMusicSongDbContext> options)
        : base(options)
    {
    }

    // DbSet que representa la tabla [TBL_SONG].
    public DbSet<Song> Songs => Set<Song>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Mapeo explícito de Song -> [TBL_SONG] (refuerza los atributos del modelo).
        modelBuilder.Entity<Song>(entity =>
        {
            entity.ToTable("TBL_SONG");
            entity.HasKey(e => e.IdSong).HasName("PK_TBL_SONG");

            // ID_SONG es IDENTITY(1,1): lo genera SQL Server al insertar.
            entity.Property(e => e.IdSong)
                  .HasColumnName("ID_SONG")
                  .ValueGeneratedOnAdd();

            entity.Property(e => e.SongName)
                  .HasColumnName("SONG_NAME")
                  .HasMaxLength(50)
                  .IsRequired();

            entity.Property(e => e.SongPath)
                  .HasColumnName("SONG_PATH")
                  .HasMaxLength(255)
                  .IsRequired();

            entity.Property(e => e.Plays)
                  .HasColumnName("PLAYS");
        });
    }
}
