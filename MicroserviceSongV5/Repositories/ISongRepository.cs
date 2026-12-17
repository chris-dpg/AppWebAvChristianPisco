using MicroserviceSongV5.Models;

namespace MicroserviceSongV5.Repositories;

/// <summary>
/// Contrato del repositorio de canciones.
/// La controladora depende de esta interfaz (no del DbContext) para cumplir
/// con la separación de responsabilidades y facilitar las pruebas.
/// </summary>
public interface ISongRepository
{
    /// <summary>Devuelve todas las canciones (lectura sin tracking).</summary>
    Task<IEnumerable<Song>> GetAllAsync();

    /// <summary>Devuelve la canción con el ID indicado o null si no existe.</summary>
    Task<Song?> GetByIdAsync(int id);

    /// <summary>Inserta una canción y devuelve la entidad con el ID generado por SQL Server.</summary>
    Task<Song> AddAsync(Song song);

    /// <summary>Actualiza una canción existente. Devuelve false si el registro no existe.</summary>
    Task<bool> UpdateAsync(Song song);

    /// <summary>Elimina la canción con el ID indicado. Devuelve false si el registro no existe.</summary>
    Task<bool> DeleteAsync(int id);
}
