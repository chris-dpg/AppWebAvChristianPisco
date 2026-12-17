using MicroserviceSongControllerV5.Data;
using MicroserviceSongControllerV5.Models;
using Microsoft.EntityFrameworkCore;

namespace MicroserviceSongControllerV5.Repositories;

/// <summary>
/// Implementación de ISongRepository usando EF Core.
/// Las lecturas usan AsNoTracking (no necesitan seguimiento de cambios);
/// las escrituras persisten con SaveChangesAsync.
/// </summary>
public class SongRepository : ISongRepository
{
    private readonly PoliMusicSongDbContext _context;

    // El DbContext se inyecta por constructor (registrado como Scoped en Program.cs).
    public SongRepository(PoliMusicSongDbContext context)
    {
        _context = context;
    }

    // Lectura sin seguimiento de todas las canciones.
    public async Task<IEnumerable<Song>> GetAllAsync()
    {
        return await _context.Songs
            .AsNoTracking()
            .OrderBy(s => s.IdSong)
            .ToListAsync();
    }

    // Lectura sin seguimiento por ID; devuelve null si no existe.
    public async Task<Song?> GetByIdAsync(int id)
    {
        return await _context.Songs
            .AsNoTracking()
            .FirstOrDefaultAsync(s => s.IdSong == id);
    }

    // Inserción: SQL Server genera ID_SONG por ser IDENTITY(1,1).
    public async Task<Song> AddAsync(Song song)
    {
        // Nos aseguramos de que el ID lo genere la base de datos, no el cliente.
        song.IdSong = 0;

        _context.Songs.Add(song);
        await _context.SaveChangesAsync();

        // Tras SaveChangesAsync, EF Core rellena song.IdSong con el valor generado.
        return song;
    }

    // Actualización: si el registro no existe devuelve false.
    public async Task<bool> UpdateAsync(int id, Song song)
    {
        // Se busca con seguimiento para modificar la entidad cargada.
        var existing = await _context.Songs.FirstOrDefaultAsync(s => s.IdSong == id);
        if (existing is null)
        {
            return false;
        }

        existing.SongName = song.SongName;
        existing.SongPath = song.SongPath;
        existing.Plays = song.Plays;

        await _context.SaveChangesAsync();
        return true;
    }

    // Eliminación: si el registro no existe devuelve false.
    public async Task<bool> DeleteAsync(int id)
    {
        var existing = await _context.Songs.FirstOrDefaultAsync(s => s.IdSong == id);
        if (existing is null)
        {
            return false;
        }

        _context.Songs.Remove(existing);
        await _context.SaveChangesAsync();
        return true;
    }
}
