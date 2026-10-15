<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - login.asp
'  Autenticacion de usuarios contra TBL_USER.
' ---------------------------------------------------------------------
RequireGuest

Dim LG_error, LG_ok, LG_user, LG_pwd, LG_next, LG_rs, LG_dest
LG_error = ""
LG_ok = ""
LG_user = ""
LG_pwd = ""
LG_next = QStr("next")

If IsPost() Then
    LG_user = FStr("username")
    LG_pwd  = Request.Form("password") & ""
    LG_next = FStr("next")

    If Len(LG_user) = 0 Or Len(LG_pwd) = 0 Then
        LG_error = "Debes indicar el usuario y la contrasena."
    ElseIf Not DbReady() Then
        LG_error = "No se pudo establecer conexion con SQL Server. Verifica el servicio y la cadena de conexion."
    Else
        Set LG_rs = DbRs("SELECT ID_USER, USERNAME, PASSWORD, EMAIL, USER_TYPE, USER_PHOTO FROM TBL_USER WHERE USERNAME = ?", Array(LG_user))
        If LG_rs Is Nothing Then
            LG_error = "No se pudo ejecutar la consulta de autenticacion."
        ElseIf LG_rs.State <> AD_STATE_OPEN Then
            LG_error = "No se pudo ejecutar la consulta de autenticacion."
        ElseIf LG_rs.EOF Then
            LG_error = "Usuario o contrasena incorrectos."
        ElseIf Not DbPasswordMatches(LG_rs("PASSWORD"), LG_pwd) Then
            LG_error = "Usuario o contrasena incorrectos."
        Else
            EstablishSession LG_rs("ID_USER"), LG_rs("USERNAME"), LG_rs("EMAIL"), LG_rs("USER_TYPE"), LG_rs("USER_PHOTO")
            LG_rs.Close
            LG_dest = LG_next
            If Len(LG_dest) = 0 Then LG_dest = APP_ROOT & "/home.asp"
            RedirectTo LG_dest
        End If
        If Not (LG_rs Is Nothing) Then
            If LG_rs.State = AD_STATE_OPEN Then LG_rs.Close
        End If
    End If
End If

If Len(QStr("msg")) > 0 Then LG_error = QStr("msg")
If Len(QStr("ok")) > 0 Then LG_ok = QStr("ok")

AUTH_TITLE = "Iniciar sesion"
AUTH_SUB   = "Accede con tu cuenta institucional para continuar."
%>
<!--#include file="includes/auth_top.asp"-->

            <% If Len(LG_error) > 0 Then %>
            <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(LG_error)%></span></div>
            <% End If %>
            <% If Len(LG_ok) > 0 Then %>
            <div class="flash flash-ok"><span class="flash-ico">&#10003;</span><span><%=H(LG_ok)%></span></div>
            <% End If %>

            <form method="post" action="<%=APP_ROOT%>/login.asp" autocomplete="on">
                <input type="hidden" name="next" value="<%=H(LG_next)%>">

                <div class="field">
                    <label for="username">Usuario</label>
                    <input class="input" type="text" id="username" name="username" value="<%=H(LG_user)%>" placeholder="ej. userAdmin" required autofocus>
                </div>

                <div class="field">
                    <label for="password">Contrasena</label>
                    <input class="input" type="password" id="password" name="password" placeholder="&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;" required>
                </div>

                <button class="btn btn-accent btn-lg btn-block" type="submit" style="margin-top:10px">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><path d="M10 17l5-5-5-5"/><path d="M15 12H3"/></svg>
                    Entrar
                </button>
            </form>

            <p class="auth-switch">Aun no tienes cuenta? <a href="<%=APP_ROOT%>/register.asp">Registrate aqui</a></p>

            <div class="demo-box">
                <b>Cuentas de demostracion</b>
                <div class="demo-row"><span>Administrador</span><code>userAdmin / 12345678</code></div>
                <div class="demo-row"><span>Usuario normal</span><code>epn.fis / 12345678</code></div>
                <div class="demo-row"><span>Usuario normal</span><code>userNormal / 12345678</code></div>
            </div>

<!--#include file="includes/auth_bottom.asp"-->
