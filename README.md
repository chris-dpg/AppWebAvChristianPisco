# AppWebAvChristianPisco

Repositorio con tres versiones de PoliMusic:

- `WebAppPoliMusicV1/`: aplicación ASP clásico. Las instrucciones de IIS y base de datos están en su README.
- `WebAppPoliMusicV2/`: aplicación ASP.NET Web Forms sobre .NET Framework 2.0.
- `WebAppPoliMusicV3/`: aplicación ASP.NET Web Forms sobre .NET Framework 4.8 con arquitectura en capas:
  - `Web/`: proyecto web, configuración y recursos multimedia.
  - `BLL.PoliMusicV3/`: lógica de negocio.
  - `DAL.PoliMusicV3/`: acceso a datos.
  - `EntityLayer.PoliMusicV3/`: entidades y utilidades compartidas.
- `SlnAppPoliMusic.slnx`: solución con V2 y los cuatro proyectos de V3.

## Abrir y ejecutar

Abrir `SlnAppPoliMusic.slnx` en una versión de Visual Studio compatible con el formato SLNX y con las herramientas de ASP.NET y .NET Framework instaladas. Restaurar los paquetes NuGet antes de compilar; la carpeta `packages/` se genera en la raíz de la solución y está excluida de Git.

Seleccionar V2 o el proyecto web de V3 como proyecto de inicio. La raíz del sitio de V3 es `WebAppPoliMusicV3/Web/`. Si existe una configuración local previa de IIS o IIS Express, actualizar su ruta física a esta ubicación. Configurar las conexiones a las bases de datos correspondientes antes de usar las aplicaciones.

V1 se aloja directamente en IIS con ASP clásico, siguiendo su README; no requiere un proyecto C# en la solución.

Los recursos de imágenes y música se conservan dentro de cada aplicación. Las cachés de Visual Studio, salidas de compilación, verificaciones temporales y notas de herramientas locales quedan excluidas mediante `.gitignore`.
