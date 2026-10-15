<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - artists.asp
'  Consulta de artistas (vista de usuario).
' ---------------------------------------------------------------------
RequireLogin

PAGE_TITLE  = "Artistas"
PAGE_ACTIVE = "artists"

Dim AR_q, AR_rs, AR_total, AR_params, AR_where

AR_q = QStr("q")
AR_where = ""
AR_params = Null
If Len(AR_q) > 0 Then
    AR_where = " WHERE (A.ARTIST_NAME LIKE ? OR A.ARTIST_LASTNAME LIKE ?)"
    AR_params = Array("%" & AR_q & "%", "%" & AR_q & "%")
End If

AR_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ARTIST A" & AR_where, AR_params), 0)

Set AR_rs = DbRs("SELECT A.ID_ARTIST, A.ARTIST_NAME, A.ARTIST_LASTNAME, A.ARTIST_IMAGE, " & _
    "(SELECT COUNT(*) FROM TBL_PLAYER P WHERE P.ID_ARTIST = A.ID_ARTIST) AS SONGS " & _
    "FROM TBL_ARTIST A" & AR_where & " ORDER BY A.ARTIST_NAME, A.ARTIST_LASTNAME", AR_params)
%>
<!--#include file="includes/header.asp"-->

<section class="hero">
    <h1>Artistas</h1>
    <p class="hero-sub">Conoce a los artistas del catalogo y escucha todas sus canciones.</p>
</section>

<div class="toolbar">
    <form method="get" action="<%=APP_ROOT%>/artists.asp">
        <div class="search-box" style="margin-left:0;min-width:280px">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
            <input type="search" name="q" value="<%=H(AR_q)%>" placeholder="Buscar artista..." aria-label="Buscar artista">
        </div>
    </form>
    <span class="badge badge-accent"><%=H(AR_total)%> artistas</span>
</div>

<%
If AR_rs Is Nothing Then
    Response.Write "<div class=""empty""><h3>No se pudieron cargar los artistas.</h3></div>"
ElseIf AR_rs.State <> AD_STATE_OPEN Then
    Response.Write "<div class=""empty""><h3>No se pudieron cargar los artistas.</h3></div>"
ElseIf AR_rs.EOF Then
    Response.Write "<div class=""empty""><h3>Sin resultados</h3><p>No hay artistas que coincidan con la busqueda.</p></div>"
Else
%>
<div class="grid grid-4">
<%
    Do While Not AR_rs.EOF
%>
    <a class="tile round" href="<%=APP_ROOT%>/artist_detail.asp?id=<%=AR_rs("ID_ARTIST")%>">
        <div class="tile-art">
            <img src="<%=H(ImgUrl(AR_rs("ARTIST_IMAGE"), "assets/img/avatar-default.png"))%>" alt="<%=H(AR_rs("ARTIST_NAME"))%>" loading="lazy">
            <span class="tile-play"><%=IcoPlay()%></span>
        </div>
        <div class="tile-title"><%=H(AR_rs("ARTIST_NAME"))%> <%=H(Nz(AR_rs("ARTIST_LASTNAME"), ""))%></div>
        <div class="tile-sub"><%=H(Pluralize(AR_rs("SONGS"), "cancion", "canciones"))%></div>
    </a>
<%
        AR_rs.MoveNext
    Loop
    AR_rs.Close
%>
</div>
<%
End If
%>

<!--#include file="includes/footer.asp"-->
