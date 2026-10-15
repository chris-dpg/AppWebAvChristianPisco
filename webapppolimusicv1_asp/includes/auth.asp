<%
' =====================================================================
'  PoliMusic - auth.asp
'  Control de sesion y de roles
' =====================================================================

Function IsLoggedIn()
    IsLoggedIn = False
    If Not IsEmpty(Session("uid")) Then
        If Len(Session("uid") & "") > 0 Then IsLoggedIn = True
    End If
End Function

Function CurrentUserId()
    CurrentUserId = CIntOr(Session("uid"), 0)
End Function

Function CurrentUserName()
    CurrentUserName = Nz(Session("uname"), "")
End Function

Function CurrentUserType()
    CurrentUserType = CIntOr(Session("utype"), CFG_USER_NORMAL)
End Function

Function CurrentUserPhoto()
    CurrentUserPhoto = Nz(Session("uphoto"), CFG_DIR_USERS & "/default.jpg")
End Function

Function CurrentUserEmail()
    CurrentUserEmail = Nz(Session("uemail"), "")
End Function

Function IsAdmin()
    IsAdmin = (IsLoggedIn() And CurrentUserType() = CFG_USER_ADMIN)
End Function

' ---------------------------------------------------------------------
' Refresca los datos del usuario desde la base de datos.
Function RefreshSessionUser()
    Dim rs
    RefreshSessionUser = False
    If Not IsLoggedIn() Then Exit Function
    Set rs = DbRs("SELECT ID_USER, USERNAME, EMAIL, USER_TYPE, USER_PHOTO FROM TBL_USER WHERE ID_USER = ?", Array(CurrentUserId()))
    If Not (rs Is Nothing) Then
        If rs.State = AD_STATE_OPEN Then
            If Not rs.EOF Then
                Session("uname")  = rs("USERNAME") & ""
                Session("uemail") = rs("EMAIL") & ""
                Session("utype")  = CIntOr(rs("USER_TYPE"), CFG_USER_NORMAL)
                Session("uphoto") = rs("USER_PHOTO") & ""
                RefreshSessionUser = True
            End If
            rs.Close
        End If
    End If
End Function

' ---------------------------------------------------------------------
Sub EstablishSession(idUser, userName, email, userType, photo)
    Session("uid")    = CLng(idUser)
    Session("uname")  = userName & ""
    Session("uemail") = email & ""
    Session("utype")  = CIntOr(userType, CFG_USER_NORMAL)
    Session("uphoto") = photo & ""
End Sub

Sub DestroySession()
    Session.Contents.RemoveAll()
    Session.Abandon
End Sub

' ---------------------------------------------------------------------
Function LoginUrl(nextUrl)
    Dim u
    u = APP_ROOT & "/login.asp"
    If Len(nextUrl & "") > 0 Then u = u & "?next=" & Server.URLEncode(nextUrl)
    LoginUrl = u
End Function

Sub RequireLogin()
    If Not IsLoggedIn() Then
        RedirectTo LoginUrl(Request.ServerVariables("URL") & "?" & Request.ServerVariables("QUERY_STRING"))
    End If
    If Not RefreshSessionUser() Then
        ' El usuario ya no existe (o fue eliminado): se cierra la sesion.
        DestroySession
        RedirectTo APP_ROOT & "/login.asp?msg=" & Server.URLEncode("Tu cuenta ya no esta disponible. Vuelve a iniciar sesion.")
    End If
End Sub

Sub RequireAdmin()
    RequireLogin
    If Not IsAdmin() Then
        RedirectTo APP_ROOT & "/home.asp?err=" & Server.URLEncode("No tienes permisos de administrador para acceder a esa seccion.")
    End If
End Sub

Sub RequireGuest()
    If IsLoggedIn() Then
        RedirectTo APP_ROOT & "/home.asp"
    End If
End Sub
%>
