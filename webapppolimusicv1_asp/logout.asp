<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - logout.asp
'  Cierra la sesion del usuario y vuelve al login.
' ---------------------------------------------------------------------
DestroySession
RedirectTo APP_ROOT & "/login.asp?ok=" & Server.URLEncode("Tu sesion se cerro correctamente.")
%>
