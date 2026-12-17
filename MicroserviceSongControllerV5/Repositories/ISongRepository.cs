using MicroserviceSongControllerV5.Models;

namespace MicroserviceSongControllerV5.Repositories;

/// <summary>
/// Contrato de acceso a datos para las canciones (tabla [TBL_SONG]).
/// La controladora depende de esta interfaz, nunca del DbContext directamente.
/// </summary>
public interface ISongRepository
{
    /// <summary>Devuelve todas las canciones.</summary>
    Task<IEnumerable<Song>> GetAllAsync();

    /// <summary>Devuelve una canción por su ID o null si no existe.</summary>
    Task<Song?> GetByIdAsync(int id);

    /// <summary>Inserta una canción y devuelve la entidad con el ID generado por SQL Server.</summary>
    Task<Song> AddAsync(Song song);

    /// <summary>Actualiza una canción existente. Devuelve false si el registro no existe.</summary>
    Task<bool> UpdateAsync(int id, Song song);

    /// <summary>Elimina una canción. Devuelve false si el registro no existe.</summary>
    Task<bool> DeleteAsync(int id);
}
