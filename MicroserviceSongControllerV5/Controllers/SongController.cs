using MicroserviceSongControllerV5.Models;
using MicroserviceSongControllerV5.Repositories;
using Microsoft.AspNetCore.Mvc;

namespace MicroserviceSongControllerV5.Controllers;

/// <summary>
/// Controladora REST para el CRUD de canciones sobre [TBL_SONG].
/// Depende únicamente de ISongRepository (inyectado por DI); nunca toca el DbContext.
/// </summary>
[ApiController]
[Route("api/[controller]")] // api/song
public class SongController : ControllerBase
{
    private readonly ISongRepository _songRepository;

    // Inyección de dependencias: ASP.NET Core resuelve ISongRepository -> SongRepository.
    public SongController(ISongRepository songRepository)
    {
        _songRepository = songRepository;
    }

    // GET /api/song -> 200 OK con la lista de canciones.
    [HttpGet]
    [ProducesResponseType(typeof(IEnumerable<Song>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IEnumerable<Song>>> GetAll()
    {
        var songs = await _songRepository.GetAllAsync();
        return Ok(songs); // 200 OK
    }

    // GET /api/song/{id} -> 200 OK con la canción o 404 Not Found si no existe.
    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof(Song), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<Song>> GetById(int id)
    {
        var song = await _songRepository.GetByIdAsync(id);
        if (song is null)
        {
            return NotFound(); // 404 Not Found
        }

        return Ok(song); // 200 OK
    }

    // POST /api/song -> 201 Created con la canción creada (el ID lo genera SQL Server).
    [HttpPost]
    [ProducesResponseType(typeof(Song), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<Song>> Create([FromBody] Song song)
    {
        // Se ignora cualquier ID enviado por el cliente: lo genera la base de datos.
        song.IdSong = 0;

        var created = await _songRepository.AddAsync(song);

        // 201 Created + cabecera Location hacia GET /api/song/{id}.
        return CreatedAtAction(nameof(GetById), new { id = created.IdSong }, created);
    }

    // PUT /api/song/{id} -> 204 No Content; 400 si id != IdSong; 404 si no existe.
    [HttpPut("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Update(int id, [FromBody] Song song)
    {
        // El ID de la ruta debe coincidir con el ID del cuerpo.
        if (id != song.IdSong)
        {
            return BadRequest(); // 400 Bad Request
        }

        var updated = await _songRepository.UpdateAsync(id, song);
        if (!updated)
        {
            return NotFound(); // 404 Not Found
        }

        return NoContent(); // 204 No Content
    }

    // DELETE /api/song/{id} -> 204 No Content o 404 Not Found si no existe.
    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(int id)
    {
        var deleted = await _songRepository.DeleteAsync(id);
        if (!deleted)
        {
            return NotFound(); // 404 Not Found
        }

        return NoContent(); // 204 No Content
    }
}
