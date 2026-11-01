<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - songs.asp
'  Catalogo de canciones con busqueda, orden y paginacion.
' ---------------------------------------------------------------------
RequireLogin

PAGE_TITLE  = "Canciones"
PAGE_ACTIVE = "songs"

Const SG_PER_PAGE = 10

Dim SG_q, SG_sort, SG_page, SG_where, SG_params, SG_order, SG_total, SG_pages
Dim SG_rs, SG_offset, SG_baseUrl, SG_sortKey

SG_q    = QStr("q")
SG_sort = LCase(QStr("sort"))
If Len(SG_sort) = 0 Then SG_sort = "plays"
SG_page = QInt("page", 1)
If SG_page < 1 Then SG_page = 1

Select Case SG_sort
    Case "name"   : SG_order = "Q.SONG_NAME ASC"
    Case "artist" : SG_order = "Q.ARTIST_NAME ASC, Q.SONG_NAME ASC"
    Case "album"  : SG_order = "Q.ALBUM_TITLE ASC, Q.SONG_NAME ASC"
    Case "least"  : SG_order = "Q.PLAYS ASC, Q.SONG_NAME ASC"
    Case Else
        SG_sort = "plays"
        SG_order = "Q.PLAYS DESC, Q.SONG_NAME ASC"
End Select

SG_where = ""
SG_params = Null
If Len(SG_q) > 0 Then
    SG_where = " WHERE (Q.SONG_NAME LIKE ? OR Q.ARTIST_NAME LIKE ? OR Q.ALBUM_TITLE LIKE ?)"
    SG_params = Array("%" & SG_q & "%", "%" & SG_q & "%", "%" & SG_q & "%")
End If

SG_total = CIntOr(DbScalar("SELECT COUNT(*) FROM (" & SqlSongs() & ") AS Q" & SG_where, SG_params), 0)
SG_pages = Int((SG_total + SG_PER_PAGE - 1) / SG_PER_PAGE)
If SG_pages < 1 Then SG_pages = 1
If SG_page > SG_pages Then SG_page = SG_pages
SG_offset = (SG_page - 1) * SG_PER_PAGE

Set SG_rs = DbRs("SELECT * FROM (" & SqlSongs() & ") AS Q" & SG_where & _
    " ORDER BY " & SG_order & " OFFSET " & SG_offset & " ROWS FETCH NEXT " & SG_PER_PAGE & " ROWS ONLY", SG_params)

SG_baseUrl = APP_ROOT & "/songs.asp?q=" & UrlEnc(SG_q) & "&sort=" & UrlEnc(SG_sort)
%>
<!--#include file="includes/header.asp"-->

<section class="hero">
    <h1>Catalogo de canciones</h1>
    <p class="hero-sub">
        <% If Len(SG_q) > 0 Then %>
            <b><%=H(SG_total)%></b> resultados para &laquo;<b class="accent"><%=H(SG_q)%></b>&raquo;.
        <% Else %>
            Explora las <b><%=H(SG_total)%></b> canciones disponibles, ordenalas y reproducemelas.
        <% End If %>
    </p>
</section>

<div class="toolbar">
    <form method="get" action="<%=APP_ROOT%>/songs.asp" class="flex flex-wrap" style="gap:10px">
        <div class="search-box" style="margin-left:0;min-width:280px">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
            <input type="search" name="q" value="<%=H(SG_q)%>" placeholder="Cancion, artista o album..." aria-label="Buscar">
        </div>
        <select class="select" name="sort" style="width:auto" aria-label="Ordenar por" onchange="this.form.submit()">
            <%=OptionsFromPairs("plays|name|artist|album|least", "Mas reproducidas|Titulo (A-Z)|Artista (A-Z)|Album (A-Z)|Menos reproducidas", SG_sort)%>
        </select>
        <button class="btn btn-ghost" type="submit">Buscar</button>
        <% If Len(SG_q) > 0 Then %>
        <a class="btn btn-ghost" href="<%=APP_ROOT%>/songs.asp">Limpiar</a>
        <% End If %>
    </form>
    <div class="spacer"></div>
    <button class="btn btn-accent js-play-all" type="button">
        <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
        Reproducir resultados
    </button>
</div>

<div class="table-wrap">
    <table class="tbl" id="songTable" data-player="1">
        <% RenderSongTableHead True, "Acciones" %>
        <tbody>
        <%
        If SG_rs Is Nothing Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo ejecutar la consulta.</td></tr>"
        ElseIf SG_rs.State <> AD_STATE_OPEN Then
            Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudo ejecutar la consulta.</td></tr>"
        ElseIf SG_rs.EOF Then
        %>
            <tr><td colspan="5">
                <div class="empty">
                    <div class="empty-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg></div>
                    <h3>Sin resultados</h3>
                    <p>No encontramos canciones que coincidan con tu busqueda.</p>
                    <a class="btn btn-accent" href="<%=APP_ROOT%>/songs.asp">Ver todo el catalogo</a>
                </div>
            </td></tr>
        <%
        Else
            RenderSongRows SG_rs, SG_offset + 1, True, True, 0
            SG_rs.Close
        End If
        %>
        </tbody>
    </table>
</div>

<% RenderPager SG_baseUrl, SG_page, SG_pages %>

<!--#include file="includes/footer.asp"-->
