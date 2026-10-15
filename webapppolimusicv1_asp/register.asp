<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - register.asp
'  Registro de usuarios nuevos (siempre con rol de usuario normal).
' ---------------------------------------------------------------------
RequireGuest

Dim RG_error, RG_user, RG_email, RG_birth, RG_photo, RG_pwd, RG_pwd2, RG_ok
Dim RG_files, RG_newId
RG_error = ""
RG_ok = ""
RG_user = ""
RG_email = ""
RG_birth = ""
RG_photo = CFG_DIR_USERS & "/default.jpg"
RG_pwd = ""
RG_pwd2 = ""

RG_files = ListMediaFiles(CFG_DIR_USERS, "|jpg|jpeg|png|gif|webp|")

If IsPost() Then
    RG_user  = FStr("username")
    RG_email = FStr("email")
    RG_birth = FStr("birthday")
    RG_photo = FStr("user_photo")
    RG_pwd   = Request.Form("password") & ""
    RG_pwd2  = Request.Form("password2") & ""
    If Len(RG_photo) = 0 Then RG_photo = CFG_DIR_USERS & "/default.jpg"

    If Len(RG_user) < 3 Then
        RG_error = "El nombre de usuario debe tener al menos 3 caracteres."
    ElseIf Len(RG_user) > 50 Then
        RG_error = "El nombre de usuario no puede superar los 50 caracteres."
    ElseIf InStr(RG_user, " ") > 0 Then
        RG_error = "El nombre de usuario no puede contener espacios."
    ElseIf Len(RG_email) = 0 Or InStr(RG_email, "@") < 2 Or InStr(RG_email, ".") = 0 Then
        RG_error = "Debes indicar un correo electronico valido."
    ElseIf Len(RG_pwd) < 6 Then
        RG_error = "La contrasena debe tener al menos 6 caracteres."
    ElseIf RG_pwd <> RG_pwd2 Then
        RG_error = "Las contrasenas no coinciden."
    ElseIf Len(RG_birth) > 0 And Not IsDate(RG_birth) Then
        RG_error = "La fecha de nacimiento no es valida."
    ElseIf Not DbReady() Then
        RG_error = "No se pudo conectar con la base de datos."
    ElseIf CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE USERNAME = ?", Array(RG_user)), 0) > 0 Then
        RG_error = "Ese nombre de usuario ya esta en uso."
    ElseIf CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE EMAIL = ?", Array(RG_email)), 0) > 0 Then
        RG_error = "Ese correo electronico ya esta registrado."
    Else
        On Error Resume Next
        DbExec "INSERT INTO TBL_USER (USERNAME, PASSWORD, EMAIL, BIRTHDAY, USER_PHOTO, USER_TYPE) " & _
               "VALUES (?, CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST(? AS VARCHAR(200))), 2), ?, ?, ?, ?)", _
               Array(RG_user, RG_pwd, RG_email, DateToSql(RG_birth), RG_photo, CStr(CFG_USER_NORMAL))
        If Err.Number <> 0 Then
            RG_error = "No se pudo completar el registro. Intentalo nuevamente."
            Err.Clear
        End If
        On Error GoTo 0

        If Len(RG_error) = 0 Then
            RedirectTo APP_ROOT & "/login.asp?ok=" & Server.URLEncode("Cuenta creada correctamente. Ya puedes iniciar sesion.")
        End If
    End If
End If

AUTH_TITLE = "Crear una cuenta"
AUTH_SUB   = "Registrate para empezar a escuchar y crear tus propias playlists."
%>
<!--#include file="includes/auth_top.asp"-->

            <% If Len(RG_error) > 0 Then %>
            <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(RG_error)%></span></div>
            <% End If %>

            <form method="post" action="<%=APP_ROOT%>/register.asp" autocomplete="on">
                <div class="field">
                    <label for="username">Nombre de usuario *</label>
                    <input class="input" type="text" id="username" name="username" value="<%=H(RG_user)%>" placeholder="ej. epn.fis" maxlength="50" required autofocus>
                </div>

                <div class="field">
                    <label for="email">Correo electronico *</label>
                    <input class="input" type="email" id="email" name="email" value="<%=H(RG_email)%>" placeholder="usuario@epn.edu.ec" maxlength="50" required>
                </div>

                <div class="form-grid" style="gap:14px">
                    <div class="field">
                        <label for="password">Contrasena *</label>
                        <input class="input" type="password" id="password" name="password" placeholder="Minimo 6 caracteres" required>
                    </div>
                    <div class="field">
                        <label for="password2">Repetir contrasena *</label>
                        <input class="input" type="password" id="password2" name="password2" placeholder="Repite la contrasena" required>
                    </div>
                </div>

                <div class="form-grid" style="gap:14px">
                    <div class="field">
                        <label for="birthday">Fecha de nacimiento</label>
                        <input class="input" type="date" id="birthday" name="birthday" value="<%=H(RG_birth)%>">
                    </div>
                    <div class="field">
                        <label for="user_photo">Foto de perfil</label>
                        <select class="select" id="user_photo" name="user_photo">
                            <%=OptionsFromList(RG_files, RG_photo)%>
                        </select>
                    </div>
                </div>

                <button class="btn btn-accent btn-lg btn-block" type="submit" style="margin-top:16px">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/></svg>
                    Crear cuenta
                </button>
            </form>

            <p class="auth-switch">Ya tienes una cuenta? <a href="<%=APP_ROOT%>/login.asp">Inicia sesion</a></p>

            <div class="demo-box">
                <b>Nota</b>
                <div class="demo-row"><span>Las cuentas nuevas se crean con rol</span><code>Usuario</code></div>
                <div class="demo-row"><span>La contrasena se guarda como</span><code>SHA-1</code></div>
            </div>

<!--#include file="includes/auth_bottom.asp"-->
