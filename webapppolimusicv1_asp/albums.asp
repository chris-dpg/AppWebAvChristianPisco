<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - albums.asp
'  Consulta de albumes (vista de usuario).
' ---------------------------------------------------------------------
RequireLogin

PAGE_TITLE  = "Albumes"
PAGE_ACTIVE = "albums"

Dim AB_q, AB_rs, AB_total, AB_params, AB_where

AB_q = QStr("q")
AB_where = ""
AB_params = Null
If Len(AB_q) > 0 Then
    AB_where = " WHERE AL.TITLE_ALBUM LIKE ?"
    AB_params = Array("%" & AB_q & "%")
End If

AB_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ALBUM AL" & AB_where, AB_params), 0)

Set AB_rs = DbRs("SELECT AL.ID_ALBUM, AL.TITLE_ALBUM, AL.RELEASE_YEAR, AL.ALBUM_IMAGE_PATH, " & _
    "(SELECT COUNT(*) FROM TBL_TRACKLIST T WHERE T.ID_ALBUM = AL.ID_ALBUM) AS TRACKS " & _
    "FROM TBL_ALBUM AL" & AB_where & " ORDER BY AL.TITLE_ALBUM", AB_params)
%>
<!--#include file="includes/header.asp"-->

<section class="hero">
    <h1>Albumes</h1>
    <p class="hero-sub">Selecciona un album para ver su lista de canciones y reproducirlas.</p>
</section>

<div class="toolbar">
    <form method="get" action="<%=APP_ROOT%>/albums.asp">
        <div class="search-box" style="margin-left:0;min-width:280px">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
            <input type="search" name="q" value="<%=H(AB_q)%>" placeholder="Buscar album..." aria-label="Buscar album">
        </div>
    </form>
    <span class="badge badge-accent"><%=H(AB_total)%> albumes</span>
</div>

<%
If AB_rs Is Nothing Then
    Response.Write "<div class=""empty""><h3>No se pudieron cargar los albumes.</h3></div>"
ElseIf AB_rs.State <> AD_STATE_OPEN Then
    Response.Write "<div class=""empty""><h3>No se pudieron cargar los albumes.</h3></div>"
ElseIf AB_rs.EOF Then
    Response.Write "<div class=""empty""><h3>Sin resultados</h3><p>No hay albumes que coincidan con la busqueda.</p></div>"
Else
%>
<div class="grid grid-4">
<%
    Do While Not AB_rs.EOF
%>
    <a class="tile" href="<%=APP_ROOT%>/album_detail.asp?id=<%=AB_rs("ID_ALBUM")%>">
        <div class="tile-art">
            <img src="<%=H(ImgUrl(AB_rs("ALBUM_IMAGE_PATH"), "assets/img/cover-default.png"))%>" alt="<%=H(AB_rs("TITLE_ALBUM"))%>" loading="lazy">
            <span class="tile-play"><%=IcoPlay()%></span>
        </div>
        <div class="tile-title"><%=H(AB_rs("TITLE_ALBUM"))%></div>
        <div class="tile-sub"><%=H(Nz(AB_rs("RELEASE_YEAR"), "-"))%> &middot; <%=H(Pluralize(AB_rs("TRACKS"), "cancion", "canciones"))%></div>
    </a>
<%
        AB_rs.MoveNext
    Loop
    AB_rs.Close
%>
</div>
<%
End If
%>

<!--#include file="includes/footer.asp"-->
