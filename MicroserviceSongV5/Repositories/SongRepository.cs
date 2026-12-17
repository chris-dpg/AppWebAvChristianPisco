using Microsoft.EntityFrameworkCore;
using MicroserviceSongV5.Data;
using MicroserviceSongV5.Models;

namespace MicroserviceSongV5.Repositories;

/// <summary>
/// Implementación del repositorio de canciones sobre Entity Framework Core.
/// Es la única clase que utiliza PoliMusicSongDbContext directamente.
/// </summary>
public class SongRepository : ISongRepository
{
    private readonly PoliMusicSongDbContext _context;

    public SongRepository(PoliMusicSongDbContext context)
    {
        _context = context;
    }

    /// <summary>
    /// GET: devuelve todas las canciones.
    /// AsNoTracking porque son lecturas de solo consulta (no se van a modificar).
    /// </summary>
    public async Task<IEnumerable<Song>> GetAllAsync()
    {
        return await _context.Songs
            .AsNoTracking()
            .OrderBy(s => s.IdSong)
            .ToListAsync();
    }

    /// <summary>
    /// GET por ID: devuelve la canción o null si no existe.
    /// AsNoTracking porque no se va a modificar la entidad.
    /// </summary>
    public async Task<Song?> GetByIdAsync(int id)
    {
        return await _context.Songs
            .AsNoTracking()
            .FirstOrDefaultAsync(s => s.IdSong == id);
    }

    /// <summary>
    /// POST: inserta una nueva canción.
    /// El ID lo genera SQL Server (IDENTITY) al ejecutar SaveChangesAsync.
    /// </summary>
    public async Task<Song> AddAsync(Song song)
    {
        // Se agrega la entidad al contexto y se persiste con SaveChangesAsync.
        await _context.Songs.AddAsync(song);
        await _context.SaveChangesAsync();

        // Tras el INSERT, EF Core rellena song.IdSong con el valor generado por SQL Server.
        return song;
    }

    /// <summary>
    /// PUT: actualiza una canción existente.
    /// Devuelve false si el registro no existe (el controlador responderá 404).
    /// </summary>
    public async Task<bool> UpdateAsync(Song song)
    {
        // Se busca la entidad rastreada (sin AsNoTracking) para poder modificarla.
        var existingSong = await _context.Songs
            .FirstOrDefaultAsync(s => s.IdSong == song.IdSong);

        if (existingSong is null)
        {
            return false;
        }

        // Se copian solo los campos editables; el ID no se modifica.
        existingSong.SongName = song.SongName;
        existingSong.SongPath = song.SongPath;
        existingSong.Plays = song.Plays;

        await _context.SaveChangesAsync();
        return true;
    }

    /// <summary>
    /// DELETE: elimina la canción por ID.
    /// Devuelve false si el registro no existe (el controlador responderá 404).
    /// </summary>
    public async Task<bool> DeleteAsync(int id)
    {
        // Se busca la entidad rastreada para poder eliminarla.
        var existingSong = await _context.Songs
            .FirstOrDefaultAsync(s => s.IdSong == id);

        if (existingSong is null)
        {
            return false;
        }

        _context.Songs.Remove(existingSong);
        await _context.SaveChangesAsync();
        return true;
    }
}
