<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<!--#include file="../includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - admin/index.asp
'  Panel de control del administrador.
' ---------------------------------------------------------------------
RequireAdmin

PAGE_TITLE  = "Panel de administracion"
PAGE_ACTIVE = "admin"

Dim AI_nUsers, AI_nAdmins, AI_nSongs, AI_nAlbums, AI_nArtists, AI_nPlaylists, AI_nPlays, AI_nLinks
Dim AI_rs

AI_nUsers     = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER", Null), 0)
AI_nAdmins    = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE USER_TYPE = 1", Null), 0)
AI_nSongs     = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_SONG", Null), 0)
AI_nAlbums    = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ALBUM", Null), 0)
AI_nArtists   = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ARTIST", Null), 0)
AI_nPlaylists = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST", Null), 0)
AI_nPlays     = CIntOr(DbScalar("SELECT ISNULL(SUM(PLAYS), 0) FROM TBL_SONG", Null), 0)
AI_nLinks     = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST_SONG", Null), 0)

Set AI_rs = DbRs("SELECT TOP 8 U.ID_USER, U.USERNAME, U.EMAIL, U.USER_TYPE, U.BIRTHDAY, U.USER_PHOTO, " & _
    "(SELECT COUNT(*) FROM TBL_PLAYLIST P WHERE P.ID_USER = U.ID_USER) AS PLAYLISTS " & _
    "FROM TBL_USER U ORDER BY U.ID_USER DESC", Null)
%>
<!--#include file="../includes/header.asp"-->

<section class="hero">
    <h1>Panel de administracion</h1>
    <p class="hero-sub">
        Gestiona usuarios, canciones, artistas, albumes y playlists del sistema
        <b><%=H(APP_NAME)%></b>. Todas las operaciones se ejecutan sobre SQL Server.
    </p>
    <div class="hero-actions">
        <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/admin/songs.asp?action=new">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
            Nueva cancion
        </a>
        <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/admin/users.asp">Usuarios</a>
        <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/admin/albums.asp">Albumes</a>
    </div>
</section>

<div class="grid grid-stats">
    <a class="stat" href="<%=APP_ROOT%>/admin/users.asp">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/></svg></span>
        <div><div class="stat-val"><%=H(AI_nUsers)%></div><div class="stat-lbl">Usuarios (<%=H(AI_nAdmins)%> admin)</div></div>
    </a>
    <a class="stat" href="<%=APP_ROOT%>/admin/songs.asp">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg></span>
        <div><div class="stat-val"><%=H(AI_nSongs)%></div><div class="stat-lbl">Canciones</div></div>
    </a>
    <a class="stat" href="<%=APP_ROOT%>/admin/artists.asp">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg></span>
        <div><div class="stat-val"><%=H(AI_nArtists)%></div><div class="stat-lbl">Artistas</div></div>
    </a>
    <a class="stat" href="<%=APP_ROOT%>/admin/albums.asp">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2.6"/></svg></span>
        <div><div class="stat-val"><%=H(AI_nAlbums)%></div><div class="stat-lbl">Albumes</div></div>
    </a>
    <a class="stat" href="<%=APP_ROOT%>/admin/playlists.asp">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg></span>
        <div><div class="stat-val"><%=H(AI_nPlaylists)%></div><div class="stat-lbl">Playlists (<%=H(AI_nLinks)%> asignaciones)</div></div>
    </a>
    <div class="stat">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 17l6-6 4 4 8-8"/><path d="M21 7v5h-5"/></svg></span>
        <div><div class="stat-val"><%=H(AI_nPlays)%></div><div class="stat-lbl">Reproducciones</div></div>
    </div>
</div>

<div class="section-title">
    <h2>Modulos de gestion</h2>
</div>

<div class="grid grid-3">
    <a class="card" href="<%=APP_ROOT%>/admin/users.asp">
        <div class="flex" style="gap:14px">
            <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/></svg></span>
            <div><h3 style="margin:0">Usuarios</h3><div class="card-sub">Crear, editar y eliminar cuentas</div></div>
        </div>
    </a>
    <a class="card" href="<%=APP_ROOT%>/admin/songs.asp">
        <div class="flex" style="gap:14px">
            <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg></span>
            <div><h3 style="margin:0">Canciones</h3><div class="card-sub">Catalogo, artista y album</div></div>
        </div>
    </a>
    <a class="card" href="<%=APP_ROOT%>/admin/artists.asp">
        <div class="flex" style="gap:14px">
            <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg></span>
            <div><h3 style="margin:0">Artistas</h3><div class="card-sub">Nombres, apellidos e imagen</div></div>
        </div>
    </a>
    <a class="card" href="<%=APP_ROOT%>/admin/albums.asp">
        <div class="flex" style="gap:14px">
            <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2.6"/></svg></span>
            <div><h3 style="margin:0">Albumes</h3><div class="card-sub">Titulo, ano y tracklist</div></div>
        </div>
    </a>
    <a class="card" href="<%=APP_ROOT%>/admin/playlists.asp">
        <div class="flex" style="gap:14px">
            <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg></span>
            <div><h3 style="margin:0">Playlists</h3><div class="card-sub">Todas las playlists del sistema</div></div>
        </div>
    </a>
    <a class="card" href="<%=APP_ROOT%>/home.asp">
        <div class="flex" style="gap:14px">
            <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10.5 12 3l9 7.5"/><path d="M5 9.5V21h14V9.5"/></svg></span>
            <div><h3 style="margin:0">Vista de usuario</h3><div class="card-sub">Volver al reproductor</div></div>
        </div>
    </a>
</div>

<div class="section-title">
    <h2>Usuarios recientes</h2>
    <a href="<%=APP_ROOT%>/admin/users.asp">Gestionar usuarios &rarr;</a>
</div>

<div class="table-wrap">
    <table class="tbl">
        <thead>
            <tr>
                <th>#</th>
                <th>Usuario</th>
                <th>Correo</th>
                <th>Rol</th>
                <th class="col-plays">Playlists</th>
                <th class="col-act">Acciones</th>
            </tr>
        </thead>
        <tbody>
        <%
        If AI_rs Is Nothing Then
            Response.Write "<tr><td colspan=""6"" class=""muted"">No se pudieron cargar los usuarios.</td></tr>"
        ElseIf AI_rs.State <> AD_STATE_OPEN Then
            Response.Write "<tr><td colspan=""6"" class=""muted"">No se pudieron cargar los usuarios.</td></tr>"
        ElseIf AI_rs.EOF Then
            Response.Write "<tr><td colspan=""6"" class=""muted"">No hay usuarios registrados.</td></tr>"
        Else
            Do While Not AI_rs.EOF
        %>
        <tr class="data-row">
            <td class="col-num"><%=AI_rs("ID_USER")%></td>
            <td>
                <div class="song-cell">
                    <img class="song-cover" style="border-radius:50%" src="<%=H(ImgUrl(AI_rs("USER_PHOTO"), CFG_DIR_USERS & "/default.jpg"))%>" alt="">
                    <div class="song-meta"><div class="song-title"><%=H(AI_rs("USERNAME"))%></div></div>
                </div>
            </td>
            <td class="muted"><%=H(AI_rs("EMAIL"))%></td>
            <td>
                <% If CIntOr(AI_rs("USER_TYPE"), 0) = CFG_USER_ADMIN Then %>
                    <span class="badge badge-accent">Administrador</span>
                <% Else %>
                    <span class="badge badge-muted">Usuario</span>
                <% End If %>
            </td>
            <td class="col-plays"><%=H(Nz(AI_rs("PLAYLISTS"), 0))%></td>
            <td class="col-act">
                <div class="actions-cell">
                    <a class="btn-icon" href="<%=APP_ROOT%>/admin/users.asp?action=edit&id=<%=AI_rs("ID_USER")%>" title="Editar"><%=IcoEdit()%></a>
                </div>
            </td>
        </tr>
        <%
                AI_rs.MoveNext
            Loop
            AI_rs.Close
        End If
        %>
        </tbody>
    </table>
</div>

<!--#include file="../includes/footer.asp"-->
