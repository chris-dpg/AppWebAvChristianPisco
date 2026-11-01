# PoliMusic

Aplicación web de música estilo Spotify desarrollada en **ASP Clásico (VBScript)** con **SQL Server**.
El color de acento es el **amarillo** (`#FFD400`) en lugar del verde.

## Estado: desplegado y verificado

La aplicación está **desplegada y funcionando** en IIS:

```
http://localhost/webapppolimusicv1_asp/
```

| Pantalla | Captura |
|---|---|
| Inicio de sesión | ![Login](docs/app/login.png) |
| Inicio (bienvenida + Song List) | ![Inicio](docs/app/home.png) |
| Catálogo con el reproductor sonando | ![Reproductor](docs/app/reproductor.png) |
| Panel de administración | ![Administración](docs/app/admin.png) |
| Diagnóstico del entorno | ![Diagnóstico](docs/app/diagnostico.png) |

También puedes ver el diseño sin desplegar nada abriendo **`preview-diseno.html`**
en el navegador: usa la misma hoja de estilos y el mismo JavaScript que la
aplicación real, con datos de ejemplo.

---

## 1. Requisitos

| Componente | Versión / detalle |
|---|---|
| Windows | 10 / 11 / Server con **IIS** y la característica **ASP** habilitada |
| SQL Server | 2012 o superior (probado en SQL Server 2025 Express) |
| Navegador | Chrome, Edge o Firefox actuales |

### Habilitar ASP en IIS

`Panel de control → Programas → Activar o desactivar características de Windows →`
`Internet Information Services → Servicios World Wide Web → Características de desarrollo → ASP`

---

## 2. Despliegue en IIS

La aplicación debe quedar en `C:\inetpub\wwwroot\webapppolimusicv1_asp`.

### Opción A — script automático (recomendado)

1. Haz clic derecho sobre **`deploy.bat`** → **Ejecutar como administrador**.
2. El script:
   - comprueba privilegios y detecta IIS;
   - habilita la característica **ASP** si hace falta;
   - **habilita las rutas primarias** (`enableParentPaths`), necesarias porque las
     páginas de `/admin` usan `<!--#include file="../includes/...`-->`;
   - copia los archivos a `C:\inetpub\wwwroot\webapppolimusicv1_asp`;
   - aplica permisos de lectura a `IIS_IUSRS`;
   - crea el grupo de aplicaciones `PoliMusicPool` y registra la aplicación;
   - reinicia IIS y comprueba la respuesta HTTP.

> **Importante — error ASP 0131.** IIS rechaza por defecto los `#include` con `..`.
> Si despliegas la aplicación **sin** usar `deploy.bat`, ejecuta antes (como administrador):
>
> ```bat
> %SystemRoot%\System32\inetsrv\appcmd.exe set config /section:asp /enableParentPaths:true
> ```
>
> Sin este ajuste, la portada y el área de usuario funcionan pero **todas las páginas
> de `/admin` devuelven «Ruta de directorio primario no autorizada»**.

### Opción B — copia manual

```bat
xcopy /E /I /Y "C:\ruta\WebAppPoliMusicV1" "C:\inetpub\wwwroot\webapppolimusicv1_asp"
icacls "C:\inetpub\wwwroot\webapppolimusicv1_asp" /grant "IIS_IUSRS:(OI)(CI)(RX)" /T
%SystemRoot%\System32\inetsrv\appcmd.exe set config /section:asp /enableParentPaths:true
iisreset
```

### Verificación

Ejecuta **`verificar.bat`** (no necesita administrador) o abre directamente:

```
http://localhost/webapppolimusicv1_asp/diagnostico.asp
```

La página `diagnostico.asp` comprueba IIS/ASP, los proveedores de datos, la conexión
con SQL Server, las tablas, las carpetas de recursos y las cuentas registradas.

---

## 3. Cuentas de prueba

| Usuario | Contraseña | Rol | Alcance |
|---|---|---|---|
| `userAdmin` | `12345678` | Administrador | CRUD de usuarios, canciones, artistas, álbumes y playlists |
| `epn.fis` | `12345678` | Usuario normal | Escuchar canciones, consultar álbumes/artistas, gestionar sus playlists |
| `userNormal` | `12345678` | Usuario normal | Igual que `epn.fis` |
| `username1` | `12345678` | Usuario normal | Contraseña almacenada como SHA-1 (datos originales) |

La página de registro permite crear cuentas nuevas; siempre se crean con rol **Usuario**.

---

## 4. Funcionalidades

### Sesión
- `login.asp` — inicio de sesión contra `TBL_USER`.
- `logout.asp` — cierre de sesión (`Session.Abandon`).
- `register.asp` — registro de usuarios nuevos.
- `default.asp` — punto de entrada; redirige según la sesión.
- `home.asp` — página principal con **mensaje de bienvenida** que incluye el nombre del usuario autenticado.

### Sección «Song List» (`home.asp`, `songs.asp`)
Tabla de canciones construida con HTML, CSS y JavaScript con:
- reproducción individual y «Reproducir todo»;
- reproductor persistente inferior (play/pausa, anterior/siguiente, aleatorio, repetir,
  barra de progreso arrastrable, control de volumen, atajos de teclado);
- contador de reproducciones que se incrementa vía `api/play.asp` (AJAX);
- búsqueda, ordenación (más/menos reproducidas, título, artista, álbum) y paginación;
- filtro rápido en el cliente e indicador «sin audio» cuando falta el archivo.

### Área de usuario
- `songs.asp` — catálogo completo con búsqueda y paginación.
- `albums.asp` / `album_detail.asp` — álbumes y su tracklist.
- `artists.asp` / `artist_detail.asp` — artistas y sus canciones.
- `playlists.asp` — crear, consultar, modificar y eliminar **las propias playlists**.
- `playlist_detail.asp` — añadir/quitar canciones de la playlist.
- `profile.asp` — edición del perfil y cambio de contraseña.

### Área de administración (`/admin`)
| Página | CRUD |
|---|---|
| `admin/index.asp` | Panel de control con métricas y accesos |
| `admin/users.asp` | Usuarios (crear, editar, eliminar, cambiar rol) |
| `admin/songs.asp` | Canciones + asignación a artistas (`TBL_PLAYER`) y álbumes (`TBL_TRACKLIST`) |
| `admin/artists.asp` | Artistas |
| `admin/albums.asp` | Álbumes + tracklist |
| `admin/playlists.asp` | Todas las playlists del sistema + sus canciones |

---

## 5. Base de datos

Base: **`BDD_PoliMusic`** (esquema original `BBD_PoliMusic.sql`).

| Tabla | Descripción |
|---|---|
| `TBL_USER` | Usuarios. `USER_TYPE`: `0` = USER, `1` = ADMIN |
| `TBL_SONG` | Canciones (`SONG_PATH`, `PLAYS`) |
| `TBL_ARTIST` | Artistas |
| `TBL_ALBUM` | Álbumes |
| `TBL_TRACKLIST` | Relación **álbum ↔ canción** |
| `TBL_PLAYER` | Relación **canción ↔ artista** |
| `TBL_PLAYLIST` | Playlists. `TYPE`: `0` = Pública, `1` = Privada |
| `TBL_PLAYLIST_SONG` | Relación **playlist ↔ canción** |
| `TBL_CATALOG` | Catálogos (tipos de usuario y de playlist) |

### Cadena de conexión

```
Server=localhost; Database=BDD_PoliMusic; User Id=usr_polimusic; Password=Politecnica1;
Encrypt=true; TrustServerCertificate=true
```

Se configura en `includes/config.asp`. `includes/db.asp` prueba en orden cuatro
proveedores y usa el primero disponible, por lo que la aplicación funciona aunque
el equipo solo tenga uno instalado:

1. `ODBC Driver 18 for SQL Server` ← **el que usa por defecto**
2. `ODBC Driver 17 for SQL Server`
3. `Microsoft OLE DB Driver for SQL Server` (`MSOLEDBSQL`)
4. `SQL Server` (proveedor heredado)

### Cuenta `epn.fis`

Si no existe, créala con:

```bat
sqlcmd -S localhost -U usr_polimusic -P Politecnica1 -d BDD_PoliMusic -C -i db\01_usuario_epn_fis.sql
```

---

## 6. Estructura del proyecto

```
webapppolimusicv1_asp/
├── default.asp                 Punto de entrada
├── login.asp  logout.asp  register.asp
├── home.asp                    Bienvenida + Song List
├── songs.asp  albums.asp  album_detail.asp
├── artists.asp  artist_detail.asp
├── playlists.asp  playlist_detail.asp  playlist_add.asp
├── profile.asp
├── diagnostico.asp             Autocomprobación del entorno
├── includes/
│   ├── config.asp              Constantes y detección de la raíz virtual
│   ├── db.asp                  Conexión ADO + consultas parametrizadas
│   ├── functions.asp           Utilidades (escape HTML, rutas, fechas, ...)
│   ├── auth.asp                Sesión y roles
│   ├── queries.asp             SQL reutilizable + render de la tabla de canciones
│   ├── header.asp  footer.asp  Plantilla y reproductor global
│   └── auth_top.asp  auth_bottom.asp
├── admin/                      Panel de administración (CRUD)
├── api/play.asp                Endpoint JSON del contador de reproducciones
├── assets/css/style.css        Tema oscuro con acento amarillo
├── assets/js/app.js            Reproductor y lógica de interfaz
├── assets/img/                 favicon y portadas por defecto
├── songFiles/                  Archivos de audio
├── userImages/  playlistImages/  albumImages/  artistImages/
├── db/01_usuario_epn_fis.sql   Alta idempotente de la cuenta epn.fis
├── docs/app/                   Capturas de la app desplegada
├── docs/preview-*.png          Capturas de la vista previa de diseño
├── preview-diseno.html         Vista previa estática del diseño (no se despliega)
├── deploy.bat                  Despliegue en IIS (requiere administrador)
└── verificar.bat               Comprobación HTTP posterior al despliegue
```

---

## 7. Seguridad implementada

- **Consultas parametrizadas** con `ADODB.Command` y marcadores `?` en toda la
  aplicación: no hay concatenación de valores de usuario en SQL.
- **Contraseñas con SHA-1** calculado por SQL Server (`HASHBYTES`), en el mismo
  formato que los datos originales. El inicio de sesión también admite las
  contraseñas en texto plano heredadas de `TBL_USER`, por lo que ninguna cuenta
  existente queda bloqueada.
- **Escape HTML** (`Server.HTMLEncode`) en todas las salidas.
- **Control de sesión y roles**: `RequireLogin`, `RequireAdmin` y `RequireGuest`
  en cada página; los datos del usuario se revalidan contra la base en cada petición.
- **Autorización por propietario**: un usuario solo puede modificar o eliminar sus
  propias playlists (`WHERE ID_PLAYLIST = ? AND ID_USER = ?`).
- **Protecciones del panel**: no se puede eliminar la propia cuenta, ni degradar
  o eliminar al último administrador.
- **Borrado en cascada controlado** de las relaciones antes de eliminar entidades.

---

## 8. Solución de problemas

| Síntoma | Causa y solución |
|---|---|
| **HTTP 404.3** al pedir un `.asp` | La característica **ASP** de IIS no está instalada. Actívala o ejecuta `deploy.bat` como administrador. |
| **ASP 0131 — «Ruta de directorio primario no autorizada»** en `/admin` | IIS bloquea los `#include` con `..`. Ejecuta `appcmd set config /section:asp /enableParentPaths:true` (lo hace `deploy.bat`). |
| **HTTP 500.19** | Hay un `web.config` con secciones bloqueadas. Este proyecto no incluye `web.config`, así que elimina cualquier archivo de ese tipo en la carpeta. |
| **HTTP 500** con error de conexión | SQL Server detenido o login sin permisos. Abre `diagnostico.asp`. |
| «No se pudo conectar con SQL Server» en el login | Verifica el servicio `SQL Server (MSSQLSERVER)` y que el login `usr_polimusic` exista con acceso a `BDD_PoliMusic`. |
| Las portadas de álbum o las fotos de artista no aparecen | Faltan los archivos en `albumImages/` o `artistImages/`. La aplicación muestra una imagen por defecto. |
| Una canción muestra la etiqueta «sin audio» | El archivo indicado en `SONG_PATH` no existe en `songFiles/`. En el enunciado solo se entrega `bensound-adventure.mp3`; el resto puede añadirse desde el panel de administración. |
| El reproductor no suena automáticamente | Los navegadores bloquean el autoplay; pulsa el botón de reproducción. |

---

## 9. Verificación realizada

### Sobre la base de datos real (SQL Server 2025 Express)

- Conexión correcta con la cadena del enunciado usando **ODBC Driver 18** y
  **ODBC Driver 17** (comprobado con `pyodbc`), y también desde la propia
  aplicación con los **4 proveedores** (`diagnostico.asp`).
- Las consultas principales (listado con artista/álbum/portada por subconsultas,
  búsqueda por `LIKE`, orden y `OFFSET/FETCH`) se ejecutaron contra la base real.
- `HASHBYTES('SHA1','12345678')` devuelve `7C222FB2927D828AF22F592134E8932480637C0D`,
  idéntico al hash almacenado en la fila original `username1`.

### Sobre la aplicación desplegada (peticiones HTTP reales)

| Prueba | Resultado |
|---|---|
| `default.asp` sin sesión | `302 → login.asp` |
| Login `userAdmin` / `12345678` | `302 → home.asp` + cookie `ASPSESSIONID` |
| Login `epn.fis` / `12345678` | `302 → home.asp`, rol **Usuario** |
| Login `username1` (contraseña en SHA-1) | `302 → home.asp` |
| Login con contraseña incorrecta | `200` + «Usuario o contrasena incorrectos» |
| Bienvenida en `home.asp` | «Bienvenido, **userAdmin**» + 5 filas de canciones |
| 23 páginas de usuario y administración | todas `200` |
| `/admin/*` con rol Usuario | `302 → home.asp?err=No tienes permisos…` |
| `playlist_detail.asp?id=1` (playlist privada de otro usuario) | `302` (acceso denegado) |
| `api/play.asp?id=1` | `{"ok":true,"plays":1}` y `PLAYS` incrementado en la BD |
| Reproductor en navegador real | `Adventure` sonando (`currentTime` 3.2 s de 187 s), fila resaltada |
| Registro de usuario nuevo | `302 → login.asp?ok=Cuenta creada…`, contraseña guardada en SHA-1 |
| Registro con usuario duplicado | `200` + «Ese nombre de usuario ya esta en uso» |
| Logout | `302 → login.asp?ok=Tu sesion se cerro…`; `home.asp` vuelve a pedir login |

### CRUD completo (verificado contra la base y limpiado después)

| Entidad | Crear | Editar | Eliminar |
|---|---|---|---|
| Playlist (usuario) | ✔ `ID 6` y `ID 7` | ✔ título, tipo y portada | ✔ y sus enlaces en `TBL_PLAYLIST_SONG` |
| Canciones en playlist | ✔ añadir / duplicado rechazado | — | ✔ quitar de la playlist |
| Usuario (admin) | ✔ con SHA-1 | ✔ correo, foto y rol (sin tocar la contraseña) | ✔ |
| Canción (admin) | ✔ con artistas y álbumes | ✔ `PLAYS` y relaciones `TBL_PLAYER` / `TBL_TRACKLIST` | ✔ sin dejar huérfanos |
| Artista (admin) | ✔ | ✔ | ✔ |
| Álbum (admin) | ✔ con tracklist | ✔ y su tracklist | ✔ sin dejar huérfanos |
| Playlist (admin) | ✔ asignada a otro usuario | ✔ | ✔ |

**Protecciones comprobadas:** el administrador no puede eliminarse a sí mismo
(`userAdmin` seguía existiendo tras el intento) y no se puede crear un usuario
con nombre duplicado.

### Análisis estático del código

- **31 páginas ASP** con bloques VBScript balanceados (`If/End If`, `For/Next`,
  `Do/Loop`, `Select Case`, `Sub`/`Function`) y sin definiciones duplicadas de
  `Function`/`Sub`/`Const`/`Dim` global tras resolver los `#include`.

### Estado final de la base

Tras las pruebas, la base quedó **igual que al inicio**: 5 usuarios, 5 canciones,
5 artistas, 5 álbumes, 5 playlists, 13 filas en `TBL_PLAYLIST_SONG`, 14 en
`TBL_TRACKLIST` y 10 en `TBL_PLAYER`, con los `PLAYS` originales (0, 1, 2, 3, 4).
El único dato añadido de forma permanente es el usuario **`epn.fis`**.

La carpeta del código fuente en este repositorio es `WebAppPoliMusicV1/`. El alias y la carpeta de despliegue IIS `webapppolimusicv1_asp` de los ejemplos pueden conservarse.
