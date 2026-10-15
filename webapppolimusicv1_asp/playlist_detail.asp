<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - playlist_detail.asp
'  Contenido de una playlist: canciones, agregar y quitar.
' ---------------------------------------------------------------------
RequireLogin

Dim PD_id, PD_rs, PD_own, PD_isPublic, PD_canEdit, PD_songs, PD_available
Dim PD_action, PD_songId, PD_name, PD_total

PD_id = QInt("id", 0)
' Los formularios de esta pagina envian el id por POST, no por la URL.
If PD_id <= 0 Then PD_id = FInt("id", 0)

Set PD_rs = DbRs("SELECT P.ID_PLAYLIST, P.ID_USER, P.TITLE, P.TYPE, P.PHOTO, P.CREATION_DATE, U.USERNAME " & _
    "FROM TBL_PLAYLIST P INNER JOIN TBL_USER U ON U.ID_USER = P.ID_USER WHERE P.ID_PLAYLIST = ?", Array(CStr(PD_id)))

If PD_rs Is Nothing Then RedirectTo APP_ROOT & "/playlists.asp?err=" & UrlEnc("No se pudo consultar la playlist.")
If PD_rs.State <> AD_STATE_OPEN Then RedirectTo APP_ROOT & "/playlists.asp?err=" & UrlEnc("No se pudo consultar la playlist.")
If PD_rs.EOF Then
    PD_rs.Close
    RedirectTo APP_ROOT & "/playlists.asp?err=" & UrlEnc("La playlist solicitada no existe.")
End If

PD_own      = (CIntOr(PD_rs("ID_USER"), 0) = CurrentUserId())
PD_isPublic = (CIntOr(PD_rs("TYPE"), 0) = CFG_PLAYLIST_PUBLIC)
PD_canEdit  = (PD_own Or IsAdmin())

If Not PD_canEdit And Not PD_isPublic Then
    PD_rs.Close
    RedirectTo APP_ROOT & "/playlists.asp?err=" & UrlEnc("Esa playlist es privada.")
End If

PAGE_TITLE  = PD_rs("TITLE") & ""
PAGE_ACTIVE = "playlists"

' ---------- Acciones (solo POST) ----------
If IsPost() And PD_canEdit Then
    PD_action = LCase(FStr("action"))
    PD_songId = FInt("song_id", 0)

    If PD_action = "add_song" And PD_songId > 0 Then
        If CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ? AND ID_SONG = ?", Array(CStr(PD_id), CStr(PD_songId))), 0) = 0 Then
            DbExec "INSERT INTO TBL_PLAYLIST_SONG (ID_PLAYLIST, ID_SONG) VALUES (?, ?)", Array(CStr(PD_id), CStr(PD_songId))
            SetFlash "ok", "Cancion agregada a la playlist."
        Else
            SetFlash "warn", "Esa cancion ya estaba en la playlist."
        End If
    ElseIf PD_action = "remove_song" And PD_songId > 0 Then
        DbExec "DELETE FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ? AND ID_SONG = ?", Array(CStr(PD_id), CStr(PD_songId))
        SetFlash "ok", "Cancion quitada de la playlist."
    End If
    RedirectTo APP_ROOT & "/playlist_detail.asp?id=" & PD_id
End If

Set PD_songs = DbRs(SqlSongs() & _
    " WHERE S.ID_SONG IN (SELECT PS.ID_SONG FROM TBL_PLAYLIST_SONG PS WHERE PS.ID_PLAYLIST = ?) " & _
    "ORDER BY S.SONG_NAME", Array(CStr(PD_id)))

PD_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ?", Array(CStr(PD_id))), 0)

If PD_canEdit Then
    Set PD_available = DbRs(SqlSongs() & _
        " WHERE S.ID_SONG NOT IN (SELECT PS.ID_SONG FROM TBL_PLAYLIST_SONG PS WHERE PS.ID_PLAYLIST = ?) " & _
        "ORDER BY S.SONG_NAME", Array(CStr(PD_id)))
End If
%>
<!--#include file="includes/header.asp"-->

<div class="crumbs">
    <a href="<%=APP_ROOT%>/playlists.asp">Mis playlists</a><span>/</span><%=H(PD_rs("TITLE"))%>
</div>

<section class="detail-head">
    <img class="detail-art" src="<%=H(ImgUrl(PD_rs("PHOTO"), "assets/img/cover-default.png"))%>" alt="<%=H(PD_rs("TITLE"))%>">
    <div class="detail-info">
        <div class="kicker">Playlist <% If PD_isPublic Then %>publica<% Else %>privada<% End If %></div>
        <h1><%=H(PD_rs("TITLE"))%></h1>
        <div class="meta">
            <span class="badge badge-muted">Creada por <b>&nbsp;<%=H(PD_rs("USERNAME"))%></b></span>
            <span class="badge badge-muted"><%=H(FmtDate(PD_rs("CREATION_DATE")))%></span>
            <span class="badge badge-accent"><%=H(Pluralize(PD_total, "cancion", "canciones"))%></span>
        </div>
        <div class="hero-actions">
            <button class="btn btn-accent btn-lg js-play-all" type="button">
                <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                Reproducir playlist
            </button>
            <% If PD_canEdit Then %>
            <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/playlists.asp?action=edit&id=<%=PD_id%>">Editar datos</a>
            <% End If %>
            <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/playlists.asp">Volver</a>
        </div>
    </div>
</section>

<div class="table-wrap">
    <table class="tbl" id="songTable" data-player="1">
        <% RenderSongTableHead True, "Acciones" %>
        <tbody>
        <%
        If PD_songs Is Nothing Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo cargar la lista.</td></tr>"
        ElseIf PD_songs.State <> AD_STATE_OPEN Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo cargar la lista.</td></tr>"
        ElseIf PD_songs.EOF Then
        %>
            <tr><td colspan="5">
                <div class="empty">
                    <div class="empty-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg></div>
                    <h3>Playlist vacia</h3>
                    <p>Agrega canciones desde el catalogo para empezar a escuchar.</p>
                    <a class="btn btn-accent" href="<%=APP_ROOT%>/songs.asp">Ir al catalogo</a>
                </div>
            </td></tr>
        <%
        Else
            If PD_canEdit Then
                RenderSongRows PD_songs, 1, True, False, PD_id
            Else
                RenderSongRows PD_songs, 1, True, False, 0
            End If
            PD_songs.Close
        End If
        %>
        </tbody>
    </table>
</div>

<% If PD_canEdit Then %>
<div class="section-title">
    <h2>Agregar canciones</h2>
    <span class="muted" style="font-size:13px">Haz clic en &laquo;+&raquo; para anadir la cancion a esta playlist.</span>
</div>

<%
If PD_available Is Nothing Then
    Response.Write "<div class=""empty""><h3>No se pudo cargar el catalogo.</h3></div>"
ElseIf PD_available.State <> AD_STATE_OPEN Then
    Response.Write "<div class=""empty""><h3>No se pudo cargar el catalogo.</h3></div>"
ElseIf PD_available.EOF Then
    Response.Write "<div class=""empty""><h3>Ya tienes todas las canciones del catalogo en esta playlist.</h3></div>"
Else
%>
<div class="table-wrap">
    <table class="tbl">
        <% RenderSongTableHead True, "Agregar" %>
        <tbody>
        <%
        Dim PD_n
        PD_n = 1
        Do While Not PD_available.EOF
        %>
        <tr class="data-row">
            <td class="col-num"><%=PD_n%></td>
            <td>
                <div class="song-cell">
                    <img class="song-cover" src="<%=H(ImgUrl(PD_available("ALBUM_IMAGE"), "assets/img/cover-default.png"))%>" alt="" loading="lazy">
                    <div class="song-meta">
                        <div class="song-title"><%=H(PD_available("SONG_NAME"))%></div>
                        <div class="song-artist"><%=H(Nz(PD_available("ARTIST_NAME"), "Artista desconocido"))%></div>
                    </div>
                </div>
            </td>
            <td class="col-album muted"><%=H(Nz(PD_available("ALBUM_TITLE"), "Sin album"))%></td>
            <td class="col-plays"><%=H(Nz(PD_available("PLAYS"), 0))%></td>
            <td class="col-act">
                <div class="actions-cell">
                    <form action="<%=APP_ROOT%>/playlist_detail.asp" method="post" style="display:inline">
                        <input type="hidden" name="action" value="add_song">
                        <input type="hidden" name="id" value="<%=PD_id%>">
                        <input type="hidden" name="song_id" value="<%=PD_available("ID_SONG")%>">
                        <button class="btn-icon" type="submit" title="Agregar a la playlist"><%=IcoPlus()%></button>
                    </form>
                </div>
            </td>
        </tr>
        <%
            PD_n = PD_n + 1
            PD_available.MoveNext
        Loop
        PD_available.Close
        %>
        </tbody>
    </table>
</div>
<%
End If
End If

If Not (PD_rs Is Nothing) Then
    If PD_rs.State = AD_STATE_OPEN Then PD_rs.Close
End If
%>

<!--#include file="includes/footer.asp"-->
