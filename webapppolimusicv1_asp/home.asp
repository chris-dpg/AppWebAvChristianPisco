<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - home.asp
'  Pagina principal: bienvenida + resumen + Song List reproducible.
' ---------------------------------------------------------------------
RequireLogin

PAGE_TITLE  = "Inicio"
PAGE_ACTIVE = "home"

Dim HM_rs, HM_nSongs, HM_nAlbums, HM_nArtists, HM_nPl, HM_nPlays, HM_nUsers
Dim HM_albums, HM_artists

HM_nSongs   = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_SONG", Null), 0)
HM_nAlbums  = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ALBUM", Null), 0)
HM_nArtists = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ARTIST", Null), 0)
HM_nPlays   = CIntOr(DbScalar("SELECT ISNULL(SUM(PLAYS), 0) FROM TBL_SONG", Null), 0)
HM_nPl      = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST WHERE ID_USER = ?", Array(CStr(CurrentUserId()))), 0)
HM_nUsers   = 0
If IsAdmin() Then
    HM_nUsers = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER", Null), 0)
End If

Set HM_rs = DbRs(SqlSongs() & " ORDER BY S.PLAYS DESC, S.SONG_NAME", Null)

Set HM_albums = DbRs("SELECT TOP 6 AL.ID_ALBUM, AL.TITLE_ALBUM, AL.RELEASE_YEAR, AL.ALBUM_IMAGE_PATH, " & _
    "(SELECT COUNT(*) FROM TBL_TRACKLIST T WHERE T.ID_ALBUM = AL.ID_ALBUM) AS TRACKS " & _
    "FROM TBL_ALBUM AL ORDER BY AL.ID_ALBUM", Null)

Set HM_artists = DbRs("SELECT TOP 6 A.ID_ARTIST, A.ARTIST_NAME, A.ARTIST_LASTNAME, A.ARTIST_IMAGE, " & _
    "(SELECT COUNT(*) FROM TBL_PLAYER P WHERE P.ID_ARTIST = A.ID_ARTIST) AS SONGS " & _
    "FROM TBL_ARTIST A ORDER BY A.ARTIST_NAME", Null)
%>
<!--#include file="includes/header.asp"-->

<section class="hero">
    <h1>Bienvenido, <span class="hero-name"><%=H(CurrentUserName())%></span> &#128075;</h1>
    <p class="hero-sub">
        Nos alegra verte de nuevo en <b><%=H(APP_NAME)%></b>. Tienes
        <b><%=H(HM_nSongs)%></b> canciones en el catalogo y <b><%=H(HM_nPl)%></b> playlists propias.
        <% If IsAdmin() Then %>Como administrador puedes gestionar todo el contenido del sistema.<% End If %>
    </p>
    <div class="hero-actions">
        <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/songs.asp">
            <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
            Explorar canciones
        </a>
        <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/playlists.asp?action=new">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
            Nueva playlist
        </a>
        <% If IsAdmin() Then %>
        <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/admin/index.asp">Panel de administracion</a>
        <% End If %>
    </div>
</section>

<div class="grid grid-stats">
    <div class="stat">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg></span>
        <div><div class="stat-val"><%=H(HM_nSongs)%></div><div class="stat-lbl">Canciones</div></div>
    </div>
    <div class="stat">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2.6"/></svg></span>
        <div><div class="stat-val"><%=H(HM_nAlbums)%></div><div class="stat-lbl">Albumes</div></div>
    </div>
    <div class="stat">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg></span>
        <div><div class="stat-val"><%=H(HM_nArtists)%></div><div class="stat-lbl">Artistas</div></div>
    </div>
    <div class="stat">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg></span>
        <div><div class="stat-val"><%=H(HM_nPl)%></div><div class="stat-lbl">Mis playlists</div></div>
    </div>
    <% If IsAdmin() Then %>
    <div class="stat">
        <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/></svg></span>
        <div><div class="stat-val"><%=H(HM_nUsers)%></div><div class="stat-lbl">Usuarios</div></div>
    </div>
    <% End If %>
</div>

<div class="section-title">
    <h2>Song List</h2>
    <span class="badge badge-accent"><%=H(HM_nPlays)%> reproducciones totales</span>
    <a href="<%=APP_ROOT%>/songs.asp">Ver catalogo completo &rarr;</a>
</div>

<div class="toolbar">
    <button class="btn btn-accent js-play-all" type="button">
        <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
        Reproducir todo
    </button>
    <div class="search-box" style="margin-left:0;min-width:240px">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
        <input type="search" data-filter-input="#songTable" placeholder="Filtrar la lista..." aria-label="Filtrar canciones">
    </div>
</div>

<div class="table-wrap">
    <table class="tbl" id="songTable" data-player="1">
        <% RenderSongTableHead True, "Acciones" %>
        <tbody>
        <%
        If HM_rs Is Nothing Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo cargar la lista de canciones.</td></tr>"
        ElseIf HM_rs.State <> AD_STATE_OPEN Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo cargar la lista de canciones.</td></tr>"
        ElseIf HM_rs.EOF Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">Todavia no hay canciones registradas.</td></tr>"
        Else
            RenderSongRows HM_rs, 1, True, True, 0
            HM_rs.Close
        End If
        %>
        </tbody>
    </table>
</div>

<div class="section-title">
    <h2>Albumes destacados</h2>
    <a href="<%=APP_ROOT%>/albums.asp">Ver todos &rarr;</a>
</div>

<div class="grid grid-4">
<%
If Not (HM_albums Is Nothing) Then
    If HM_albums.State = AD_STATE_OPEN Then
        Do While Not HM_albums.EOF
%>
    <a class="tile" href="<%=APP_ROOT%>/album_detail.asp?id=<%=HM_albums("ID_ALBUM")%>">
        <div class="tile-art">
            <img src="<%=H(ImgUrl(HM_albums("ALBUM_IMAGE_PATH"), "assets/img/cover-default.png"))%>" alt="<%=H(HM_albums("TITLE_ALBUM"))%>" loading="lazy">
        </div>
        <div class="tile-title"><%=H(HM_albums("TITLE_ALBUM"))%></div>
        <div class="tile-sub"><%=H(Nz(HM_albums("RELEASE_YEAR"), "-"))%> &middot; <%=H(Pluralize(HM_albums("TRACKS"), "cancion", "canciones"))%></div>
    </a>
<%
        HM_albums.MoveNext
        Loop
        HM_albums.Close
    End If
End If
%>
</div>

<div class="section-title">
    <h2>Artistas</h2>
    <a href="<%=APP_ROOT%>/artists.asp">Ver todos &rarr;</a>
</div>

<div class="grid grid-4">
<%
If Not (HM_artists Is Nothing) Then
    If HM_artists.State = AD_STATE_OPEN Then
        Do While Not HM_artists.EOF
%>
    <a class="tile round" href="<%=APP_ROOT%>/artist_detail.asp?id=<%=HM_artists("ID_ARTIST")%>">
        <div class="tile-art">
            <img src="<%=H(ImgUrl(HM_artists("ARTIST_IMAGE"), "assets/img/avatar-default.png"))%>" alt="<%=H(HM_artists("ARTIST_NAME"))%>" loading="lazy">
        </div>
        <div class="tile-title"><%=H(HM_artists("ARTIST_NAME"))%> <%=H(Nz(HM_artists("ARTIST_LASTNAME"), ""))%></div>
        <div class="tile-sub"><%=H(Pluralize(HM_artists("SONGS"), "cancion", "canciones"))%></div>
    </a>
<%
        HM_artists.MoveNext
        Loop
        HM_artists.Close
    End If
End If
%>
</div>

<!--#include file="includes/footer.asp"-->
