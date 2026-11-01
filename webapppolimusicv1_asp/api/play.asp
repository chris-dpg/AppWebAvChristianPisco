<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - api/play.asp
'  Incrementa el contador de reproducciones de una cancion.
'  Respuesta JSON: {"ok":true,"plays":N}
' ---------------------------------------------------------------------
Response.ContentType = "application/json"

Dim AP_id, AP_plays, AP_dbErr

If Not IsLoggedIn() Then
    Response.Write "{""ok"":false,""error"":""auth""}"
Else
    AP_id = QInt("id", 0)
    If AP_id <= 0 Then
        Response.Write "{""ok"":false,""error"":""bad-request""}"
    Else
        AP_dbErr = 0
        On Error Resume Next
        DbExec "UPDATE TBL_SONG SET PLAYS = ISNULL(PLAYS, 0) + 1 WHERE ID_SONG = ?", Array(CStr(AP_id))
        AP_dbErr = Err.Number
        Err.Clear
        On Error GoTo 0

        If AP_dbErr <> 0 Then
            Response.Write "{""ok"":false,""error"":""db""}"
        Else
            AP_plays = CIntOr(DbScalar("SELECT PLAYS FROM TBL_SONG WHERE ID_SONG = ?", Array(CStr(AP_id))), 0)
            Response.Write "{""ok"":true,""plays"":" & AP_plays & "}"
        End If
    End If
End If
%>
