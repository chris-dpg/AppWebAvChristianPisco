using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MicroserviceSongControllerV5.Models;

/// <summary>
/// Modelo que representa la tabla [TBL_SONG] de SQL Server.
/// El mapeo se declara con atributos (Data Annotations) y se refuerza en el DbContext.
/// </summary>
[Table("TBL_SONG")]
public class Song
{
    // [Key] + [DatabaseGenerated(Identity)]: SQL Server genera el valor (IDENTITY(1,1)).
    [Key]
    [Column("ID_SONG")]
    [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
    public int IdSong { get; set; }

    // [Required] + [StringLength(50)]: columna NOT NULL de varchar(50).
    [Required]
    [Column("SONG_NAME")]
    [StringLength(50)]
    public string SongName { get; set; } = string.Empty;

    // [Required] + [StringLength(255)]: columna NOT NULL de varchar(255).
    [Required]
    [Column("SONG_PATH")]
    [StringLength(255)]
    public string SongPath { get; set; } = string.Empty;

    // int? porque la columna PLAYS es NULL en el esquema.
    [Column("PLAYS")]
    public int? Plays { get; set; }
}
