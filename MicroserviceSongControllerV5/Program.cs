using MicroserviceSongControllerV5.Data;
using MicroserviceSongControllerV5.Repositories;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// 1) Controladores de API (se mantiene AddControllers).
builder.Services.AddControllers();

// 2) DbContext con EF Core + SQL Server.
//    La cadena de conexión "PoliMusicSong" se lee desde appsettings.json.
//    Enfoque database-first: no se usan migraciones ni EnsureCreated.
builder.Services.AddDbContext<PoliMusicSongDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("PoliMusicSong")));

// 3) Inyección de dependencias del repositorio:
//    cada petición HTTP obtiene su propia instancia (Scoped) de SongRepository.
builder.Services.AddScoped<ISongRepository, SongRepository>();

// 4) Swagger / OpenAPI (Swashbuckle.AspNetCore).
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

var app = builder.Build();

// 5) Swagger UI disponible solo en Development: /swagger
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseAuthorization();

// 6) Mapeo de los controladores (se mantiene MapControllers).
app.MapControllers();

app.Run();
