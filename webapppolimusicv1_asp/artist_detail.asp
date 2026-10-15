<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - artist_detail.asp
'  Detalle de un artista y todas sus canciones.
' ---------------------------------------------------------------------
RequireLogin

Dim AT_id, AT_rs, AT_songs, AT_name
AT_id = QInt("id", 0)

Set AT_rs = DbRs("SELECT A.ID_ARTIST, A.ARTIST_NAME, A.ARTIST_LASTNAME, A.ARTIST_IMAGE, " & _
    "(SELECT COUNT(*) FROM TBL_PLAYER P WHERE P.ID_ARTIST = A.ID_ARTIST) AS SONGS " & _
    "FROM TBL_ARTIST A WHERE A.ID_ARTIST = ?", Array(CStr(AT_id)))

If AT_rs Is Nothing Then RedirectTo APP_ROOT & "/artists.asp?err=" & UrlEnc("No se pudo consultar el artista.")
If AT_rs.State <> AD_STATE_OPEN Then RedirectTo APP_ROOT & "/artists.asp?err=" & UrlEnc("No se pudo consultar el artista.")
If AT_rs.EOF Then
    AT_rs.Close
    RedirectTo APP_ROOT & "/artists.asp?err=" & UrlEnc("El artista solicitado no existe.")
End If

AT_name = Trim((AT_rs("ARTIST_NAME") & "") & " " & (Nz(AT_rs("ARTIST_LASTNAME"), "")))
PAGE_TITLE  = AT_name
PAGE_ACTIVE = "artists"

Set AT_songs = DbRs(SqlSongs() & _
    " WHERE S.ID_SONG IN (SELECT P.ID_SONG FROM TBL_PLAYER P WHERE P.ID_ARTIST = ?) " & _
    "ORDER BY S.SONG_NAME", Array(CStr(AT_id)))
%>
<!--#include file="includes/header.asp"-->

<div class="crumbs">
    <a href="<%=APP_ROOT%>/artists.asp">Artistas</a><span>/</span><%=H(AT_name)%>
</div>

<section class="detail-head">
    <img class="detail-art round" src="<%=H(ImgUrl(AT_rs("ARTIST_IMAGE"), "assets/img/avatar-default.png"))%>" alt="<%=H(AT_name)%>">
    <div class="detail-info">
        <div class="kicker">Artista</div>
        <h1><%=H(AT_name)%></h1>
        <div class="meta">
            <span class="badge badge-accent"><%=H(Pluralize(AT_rs("SONGS"), "cancion", "canciones"))%> en el catalogo</span>
        </div>
        <div class="hero-actions">
            <button class="btn btn-accent btn-lg js-play-all" type="button">
                <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                Reproducir todo
            </button>
            <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/artists.asp">Volver</a>
        </div>
    </div>
</section>

<div class="table-wrap">
    <table class="tbl" id="songTable" data-player="1">
        <% RenderSongTableHead True, "Acciones" %>
        <tbody>
        <%
        If AT_songs Is Nothing Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo cargar la lista.</td></tr>"
        ElseIf AT_songs.State <> AD_STATE_OPEN Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo cargar la lista.</td></tr>"
        ElseIf AT_songs.EOF Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">Este artista no tiene canciones asignadas.</td></tr>"
        Else
            RenderSongRows AT_songs, 1, True, True, 0
            AT_songs.Close
        End If
        %>
        </tbody>
    </table>
</div>

<%
If Not (AT_rs Is Nothing) Then
    If AT_rs.State = AD_STATE_OPEN Then AT_rs.Close
End If
%>

<!--#include file="includes/footer.asp"-->
