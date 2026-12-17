using Microsoft.AspNetCore.Mvc;
using MicroserviceSongV5.Models;
using MicroserviceSongV5.Repositories;

namespace MicroserviceSongV5.Controllers;

/// <summary>
/// Controladora REST para el CRUD de canciones sobre la tabla [TBL_SONG].
/// Ruta base: api/song. No usa el DbContext directamente: todo pasa por ISongRepository.
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class SongController : ControllerBase
{
    private readonly ISongRepository _songRepository;

    // Inyección de dependencias del repositorio por constructor.
    public SongController(ISongRepository songRepository)
    {
        _songRepository = songRepository;
    }

    /// <summary>
    /// GET /api/song
    /// Devuelve 200 OK con la lista completa de canciones.
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(IEnumerable<Song>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IEnumerable<Song>>> GetAll()
    {
        var songs = await _songRepository.GetAllAsync();
        return Ok(songs); // 200 OK
    }

    /// <summary>
    /// GET /api/song/{id}
    /// Devuelve 200 OK con la canción o 404 Not Found si no existe.
    /// </summary>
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

    /// <summary>
    /// POST /api/song
    /// Crea una canción. El ID lo genera SQL Server (IDENTITY), por lo que se ignora
    /// cualquier IdSong enviado por el cliente. Devuelve 201 Created con la canción creada.
    /// </summary>
    [HttpPost]
    [ProducesResponseType(typeof(Song), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<Song>> Create([FromBody] Song song)
    {
        // Se fuerza el ID a 0 para que SQL Server lo genere con IDENTITY.
        song.IdSong = 0;

        var createdSong = await _songRepository.AddAsync(song);

        // 201 Created + cabecera Location hacia GET /api/song/{id}
        return CreatedAtAction(
            actionName: nameof(GetById),
            routeValues: new { id = createdSong.IdSong },
            value: createdSong);
    }

    /// <summary>
    /// PUT /api/song/{id}
    /// Actualiza una canción existente.
    /// 400 Bad Request si el id de la ruta no coincide con el IdSong del cuerpo,
    /// 404 Not Found si la canción no existe, 204 No Content si se actualizó.
    /// </summary>
    [HttpPut("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Update(int id, [FromBody] Song song)
    {
        // Validación de consistencia entre la ruta y el cuerpo.
        if (id != song.IdSong)
        {
            return BadRequest(); // 400 Bad Request
        }

        var updated = await _songRepository.UpdateAsync(song);

        if (!updated)
        {
            return NotFound(); // 404 Not Found
        }

        return NoContent(); // 204 No Content
    }

    /// <summary>
    /// DELETE /api/song/{id}
    /// Elimina una canción. 204 No Content si se eliminó, 404 Not Found si no existe.
    /// </summary>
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
