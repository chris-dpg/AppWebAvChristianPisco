using Microsoft.EntityFrameworkCore;
using MicroserviceSongV5.Models;

namespace MicroserviceSongV5.Data;

/// <summary>
/// Contexto de Entity Framework Core para la base de datos BDD_PoliMusic_Song.
/// Enfoque database-first: la tabla [TBL_SONG] ya existe, por lo que no se usan
/// migraciones ni Database.EnsureCreated().
/// </summary>
public class PoliMusicSongDbContext : DbContext
{
    public PoliMusicSongDbContext(DbContextOptions<PoliMusicSongDbContext> options)
        : base(options)
    {
    }

    /// <summary>
    /// DbSet que representa la tabla [TBL_SONG].
    /// </summary>
    public DbSet<Song> Songs => Set<Song>();

    /// <summary>
    /// Configuración explícita del mapeo entidad -> tabla [TBL_SONG].
    /// Se complementa con los atributos de Models/Song.cs para dejar el mapeo
    /// documentado en un solo lugar (tabla, columnas, longitudes, varchar y nulabilidad).
    /// </summary>
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Song>(entity =>
        {
            // Tabla destino en SQL Server
            entity.ToTable("TBL_SONG");

            // Clave primaria [ID_SONG] generada por SQL Server (IDENTITY)
            entity.HasKey(e => e.IdSong);
            entity.Property(e => e.IdSong)
                  .HasColumnName("ID_SONG")
                  .ValueGeneratedOnAdd();

            // [SONG_NAME] varchar(50) NOT NULL
            entity.Property(e => e.SongName)
                  .HasColumnName("SONG_NAME")
                  .HasMaxLength(50)
                  .IsUnicode(false)   // varchar en lugar de nvarchar
                  .IsRequired();

            // [SONG_PATH] varchar(255) NOT NULL
            entity.Property(e => e.SongPath)
                  .HasColumnName("SONG_PATH")
                  .HasMaxLength(255)
                  .IsUnicode(false)   // varchar en lugar de nvarchar
                  .IsRequired();

            // [PLAYS] int NULL
            entity.Property(e => e.Plays)
                  .HasColumnName("PLAYS")
                  .IsRequired(false);
        });
    }
}
