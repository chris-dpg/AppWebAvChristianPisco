<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - playlist_add.asp
'  Agrega una cancion a una playlist del usuario (destino del modal).
' ---------------------------------------------------------------------
RequireLogin

Dim PA_song, PA_pid, PA_ret, PA_own, PA_dup

PA_song = FInt("song_id", 0)
PA_pid  = FInt("playlist_id", 0)
PA_ret  = FStr("return")
If Len(PA_ret) = 0 Then PA_ret = APP_ROOT & "/songs.asp"
' Evitar redirecciones abiertas: solo rutas internas.
If InStr(PA_ret, "//") > 0 Then PA_ret = APP_ROOT & "/songs.asp"
If Left(PA_ret, Len(APP_ROOT)) <> APP_ROOT Then PA_ret = APP_ROOT & "/songs.asp"

If Not IsPost() Then
    RedirectTo APP_ROOT & "/songs.asp"
End If

If PA_song <= 0 Or PA_pid <= 0 Then
    SetFlash "error", "Datos incompletos para agregar la cancion."
    RedirectTo PA_ret
End If

PA_own = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ? AND ID_USER = ?", Array(CStr(PA_pid), CStr(CurrentUserId()))), 0)
If PA_own = 0 Then
    SetFlash "error", "No puedes modificar una playlist que no te pertenece."
    RedirectTo PA_ret
End If

PA_dup = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ? AND ID_SONG = ?", Array(CStr(PA_pid), CStr(PA_song))), 0)
If PA_dup > 0 Then
    SetFlash "warn", "Esa cancion ya estaba en la playlist."
    RedirectTo PA_ret
End If

DbExec "INSERT INTO TBL_PLAYLIST_SONG (ID_PLAYLIST, ID_SONG) VALUES (?, ?)", Array(CStr(PA_pid), CStr(PA_song))
SetFlash "ok", "Cancion agregada a la playlist."
RedirectTo PA_ret
%>
