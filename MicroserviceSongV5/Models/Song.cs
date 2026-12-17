using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MicroserviceSongV5.Models;

/// <summary>
/// Clase modelo que representa la tabla [TBL_SONG] de SQL Server.
/// El mapeo se declara con atributos (Data Annotations) y se refuerza en el DbContext.
/// </summary>
[Table("TBL_SONG")]
public class Song
{
    /// <summary>
    /// Clave primaria [ID_SONG]. Es IDENTITY(1,1): SQL Server genera el valor al insertar.
    /// </summary>
    [Key]
    [Column("ID_SONG")]
    [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
    public int IdSong { get; set; }

    /// <summary>
    /// Nombre de la canción [SONG_NAME] varchar(50) NOT NULL.
    /// </summary>
    [Required]
    [StringLength(50)]
    [Column("SONG_NAME")]
    public string SongName { get; set; } = string.Empty;

    /// <summary>
    /// Ruta/ubicación del archivo de la canción [SONG_PATH] varchar(255) NOT NULL.
    /// </summary>
    [Required]
    [StringLength(255)]
    [Column("SONG_PATH")]
    public string SongPath { get; set; } = string.Empty;

    /// <summary>
    /// Número de reproducciones [PLAYS] int NULL.
    /// </summary>
    [Column("PLAYS")]
    public int? Plays { get; set; }
}
