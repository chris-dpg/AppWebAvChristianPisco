using Microsoft.EntityFrameworkCore;
using MicroserviceSongV5.Data;
using MicroserviceSongV5.Repositories;

var builder = WebApplication.CreateBuilder(args);

// ---------------------------------------------------------------------------
// 1. Controladores (API REST con atributos [ApiController] / [Route])
// ---------------------------------------------------------------------------
builder.Services.AddControllers();

// ---------------------------------------------------------------------------
// 2. Swagger / OpenAPI (Swashbuckle) para documentar y probar los endpoints
// ---------------------------------------------------------------------------
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// ---------------------------------------------------------------------------
// 3. DbContext de EF Core apuntando a SQL Server.
//    La cadena de conexión se lee de appsettings.json -> ConnectionStrings:PoliMusicSong.
//    Enfoque database-first: no se usan migraciones ni EnsureCreated.
// ---------------------------------------------------------------------------
var connectionString = builder.Configuration.GetConnectionString("PoliMusicSong")
    ?? throw new InvalidOperationException(
        "No se encontró la cadena de conexión 'PoliMusicSong' en ConnectionStrings de appsettings.json.");

builder.Services.AddDbContext<PoliMusicSongDbContext>(options =>
    options.UseSqlServer(connectionString));

// ---------------------------------------------------------------------------
// 4. Inyección de dependencias: controladora -> interfaz -> implementación.
//    AddScoped: una instancia del repositorio (y su DbContext) por petición HTTP.
// ---------------------------------------------------------------------------
builder.Services.AddScoped<ISongRepository, SongRepository>();

var app = builder.Build();

// ---------------------------------------------------------------------------
// 5. Pipeline HTTP: Swagger solo en Development (/swagger)
// ---------------------------------------------------------------------------
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

// Mapea los endpoints definidos en los controladores (SongController -> api/song)
app.MapControllers();

app.Run();
