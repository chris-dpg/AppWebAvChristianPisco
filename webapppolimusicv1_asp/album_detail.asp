<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - album_detail.asp
'  Detalle de un album y su lista de canciones.
' ---------------------------------------------------------------------
RequireLogin

Dim AD_id, AD_rs, AD_songs, AD_title
AD_id = QInt("id", 0)

Set AD_rs = DbRs("SELECT AL.ID_ALBUM, AL.TITLE_ALBUM, AL.RELEASE_YEAR, AL.ALBUM_IMAGE_PATH, " & _
    "(SELECT COUNT(*) FROM TBL_TRACKLIST T WHERE T.ID_ALBUM = AL.ID_ALBUM) AS TRACKS, " & _
    "(SELECT ISNULL(SUM(S.PLAYS), 0) FROM TBL_TRACKLIST T INNER JOIN TBL_SONG S ON S.ID_SONG = T.ID_SONG WHERE T.ID_ALBUM = AL.ID_ALBUM) AS TOTAL_PLAYS " & _
    "FROM TBL_ALBUM AL WHERE AL.ID_ALBUM = ?", Array(CStr(AD_id)))

If AD_rs Is Nothing Then RedirectTo APP_ROOT & "/albums.asp?err=" & UrlEnc("No se pudo consultar el album.")
If AD_rs.State <> AD_STATE_OPEN Then RedirectTo APP_ROOT & "/albums.asp?err=" & UrlEnc("No se pudo consultar el album.")
If AD_rs.EOF Then
    AD_rs.Close
    RedirectTo APP_ROOT & "/albums.asp?err=" & UrlEnc("El album solicitado no existe.")
End If

AD_title = AD_rs("TITLE_ALBUM") & ""
PAGE_TITLE  = AD_title
PAGE_ACTIVE = "albums"

Set AD_songs = DbRs(SqlSongs() & _
    " WHERE S.ID_SONG IN (SELECT T.ID_SONG FROM TBL_TRACKLIST T WHERE T.ID_ALBUM = ?) " & _
    "ORDER BY S.SONG_NAME", Array(CStr(AD_id)))
%>
<!--#include file="includes/header.asp"-->

<div class="crumbs">
    <a href="<%=APP_ROOT%>/albums.asp">Albumes</a><span>/</span><%=H(AD_title)%>
</div>

<section class="detail-head">
    <img class="detail-art" src="<%=H(ImgUrl(AD_rs("ALBUM_IMAGE_PATH"), "assets/img/cover-default.png"))%>" alt="<%=H(AD_title)%>">
    <div class="detail-info">
        <div class="kicker">Album</div>
        <h1><%=H(AD_title)%></h1>
        <div class="meta">
            <span class="badge badge-muted"><%=H(Nz(AD_rs("RELEASE_YEAR"), "Ano desconocido"))%></span>
            <span class="badge badge-muted"><%=H(Pluralize(AD_rs("TRACKS"), "cancion", "canciones"))%></span>
            <span class="badge badge-accent"><%=H(Nz(AD_rs("TOTAL_PLAYS"), 0))%> reproducciones</span>
        </div>
        <div class="hero-actions">
            <button class="btn btn-accent btn-lg js-play-all" type="button">
                <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                Reproducir album
            </button>
            <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/albums.asp">Volver</a>
        </div>
    </div>
</section>

<div class="table-wrap">
    <table class="tbl" id="songTable" data-player="1">
        <% RenderSongTableHead False, "Acciones" %>
        <tbody>
        <%
        If AD_songs Is Nothing Then
            Response.Write "<tr><td colspan=""4"" class=""muted"">No se pudo cargar la lista.</td></tr>"
        ElseIf AD_songs.State <> AD_STATE_OPEN Then
            Response.Write "<tr><td colspan=""4"" class=""muted"">No se pudo cargar la lista.</td></tr>"
        ElseIf AD_songs.EOF Then
            Response.Write "<tr><td colspan=""4"" class=""muted"">Este album no tiene canciones asignadas.</td></tr>"
        Else
            RenderSongRows AD_songs, 1, False, True, 0
            AD_songs.Close
        End If
        %>
        </tbody>
    </table>
</div>

<%
If Not (AD_rs Is Nothing) Then
    If AD_rs.State = AD_STATE_OPEN Then AD_rs.Close
End If
%>

<!--#include file="includes/footer.asp"-->
