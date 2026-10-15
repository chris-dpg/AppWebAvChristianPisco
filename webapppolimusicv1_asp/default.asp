<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - default.asp
'  Punto de entrada: envia al inicio o al login segun la sesion.
' ---------------------------------------------------------------------
If IsLoggedIn() Then
    RedirectTo APP_ROOT & "/home.asp"
Else
    RedirectTo APP_ROOT & "/login.asp"
End If
%>
