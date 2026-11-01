<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - profile.asp
'  Perfil del usuario autenticado.
' ---------------------------------------------------------------------
RequireLogin

PAGE_TITLE  = "Mi perfil"
PAGE_ACTIVE = "profile"

Dim PF_rs, PF_email, PF_birth, PF_photo, PF_err, PF_ok, PF_pwd, PF_pwd2
Dim PF_files, PF_nPl, PF_nPlays, PF_files2

PF_email = CurrentUserEmail()
PF_birth = ""
PF_photo = CurrentUserPhoto()
PF_err   = ""
PF_ok    = ""
PF_pwd   = ""
PF_pwd2  = ""

Set PF_rs = DbRs("SELECT USERNAME, EMAIL, BIRTHDAY, USER_PHOTO, USER_TYPE FROM TBL_USER WHERE ID_USER = ?", Array(CStr(CurrentUserId())))
If Not (PF_rs Is Nothing) Then
    If PF_rs.State = AD_STATE_OPEN Then
        If Not PF_rs.EOF Then
            PF_email = PF_rs("EMAIL") & ""
            PF_birth = FmtDateInput(PF_rs("BIRTHDAY"))
            PF_photo = Nz(PF_rs("USER_PHOTO"), CFG_DIR_USERS & "/default.jpg")
        End If
        PF_rs.Close
    End If
End If

If IsPost() Then
    PF_email = FStr("email")
    PF_birth = FStr("birthday")
    PF_photo = FStr("user_photo")
    PF_pwd   = Request.Form("password") & ""
    PF_pwd2  = Request.Form("password2") & ""
    If Len(PF_photo) = 0 Then PF_photo = CFG_DIR_USERS & "/default.jpg"

    If Len(PF_email) = 0 Or InStr(PF_email, "@") < 2 Or InStr(PF_email, ".") = 0 Then
        PF_err = "Debes indicar un correo electronico valido."
    ElseIf Len(PF_birth) > 0 And Not IsDate(PF_birth) Then
        PF_err = "La fecha de nacimiento no es valida."
    ElseIf Len(PF_pwd) > 0 And Len(PF_pwd) < 6 Then
        PF_err = "La nueva contrasena debe tener al menos 6 caracteres."
    ElseIf PF_pwd <> PF_pwd2 Then
        PF_err = "Las contrasenas no coinciden."
    ElseIf CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE EMAIL = ? AND ID_USER <> ?", Array(PF_email, CStr(CurrentUserId()))), 0) > 0 Then
        PF_err = "Ese correo electronico ya esta en uso por otra cuenta."
    Else
        On Error Resume Next
        If Len(PF_pwd) > 0 Then
            DbExec "UPDATE TBL_USER SET EMAIL = ?, BIRTHDAY = ?, USER_PHOTO = ?, " & _
                   "PASSWORD = CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST(? AS VARCHAR(200))), 2) WHERE ID_USER = ?", _
                   Array(PF_email, DateToSql(PF_birth), PF_photo, PF_pwd, CStr(CurrentUserId()))
        Else
            DbExec "UPDATE TBL_USER SET EMAIL = ?, BIRTHDAY = ?, USER_PHOTO = ? WHERE ID_USER = ?", _
                   Array(PF_email, DateToSql(PF_birth), PF_photo, CStr(CurrentUserId()))
        End If
        If Err.Number <> 0 Then
            Err.Clear
            PF_err = "No se pudieron guardar los cambios."
        End If
        On Error GoTo 0

        If Len(PF_err) = 0 Then
            RefreshSessionUser
            SetFlash "ok", "Perfil actualizado correctamente."
            RedirectTo APP_ROOT & "/profile.asp"
        End If
    End If
End If

PF_files = ListMediaFiles(CFG_DIR_USERS, "|jpg|jpeg|png|gif|webp|")
PF_nPl    = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST WHERE ID_USER = ?", Array(CStr(CurrentUserId()))), 0)
PF_nPlays = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST_SONG PS INNER JOIN TBL_PLAYLIST P ON P.ID_PLAYLIST = PS.ID_PLAYLIST WHERE P.ID_USER = ?", Array(CStr(CurrentUserId()))), 0)
%>
<!--#include file="includes/header.asp"-->

<section class="hero">
    <h1>Mi perfil</h1>
    <p class="hero-sub">Actualiza tus datos personales y tu contrasena. Tu nombre de usuario no se puede cambiar.</p>
</section>

<div class="grid grid-2">
    <div class="card">
        <div class="card-head">
            <h3>Datos de la cuenta</h3>
        </div>

        <% If Len(PF_err) > 0 Then %>
        <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(PF_err)%></span></div>
        <% End If %>

        <form method="post" action="<%=APP_ROOT%>/profile.asp">
            <div class="form-grid">
                <div class="field">
                    <label>Usuario</label>
                    <input class="input" type="text" value="<%=H(CurrentUserName())%>" disabled>
                    <span class="hint">Rol: <%=H(UserTypeLabel(CurrentUserType()))%></span>
                </div>

                <div class="field">
                    <label for="email">Correo electronico *</label>
                    <input class="input" type="email" id="email" name="email" value="<%=H(PF_email)%>" maxlength="50" required>
                </div>

                <div class="field">
                    <label for="birthday">Fecha de nacimiento</label>
                    <input class="input" type="date" id="birthday" name="birthday" value="<%=H(PF_birth)%>">
                </div>

                <div class="field">
                    <label for="user_photo">Foto de perfil</label>
                    <select class="select" id="user_photo" name="user_photo">
                        <%=OptionsFromList(PF_files, PF_photo)%>
                    </select>
                </div>

                <div class="field">
                    <label for="password">Nueva contrasena</label>
                    <input class="input" type="password" id="password" name="password" placeholder="Dejar vacio para no cambiar">
                </div>

                <div class="field">
                    <label for="password2">Repetir nueva contrasena</label>
                    <input class="input" type="password" id="password2" name="password2" placeholder="Repite la contrasena">
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">Guardar cambios</button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/home.asp">Cancelar</a>
            </div>
        </form>
    </div>

    <div>
        <div class="card" style="margin-bottom:18px">
            <div class="flex" style="gap:18px">
                <img src="<%=H(ImgUrl(PF_photo, CFG_DIR_USERS & "/default.jpg"))%>" alt="Foto de perfil"
                     style="width:88px;height:88px;border-radius:50%;object-fit:cover;border:3px solid var(--accent)">
                <div>
                    <h3 style="margin:0 0 4px"><%=H(CurrentUserName())%></h3>
                    <div class="muted" style="font-size:13px"><%=H(PF_email)%></div>
                    <div style="margin-top:8px">
                        <span class="badge badge-accent"><%=H(UserTypeLabel(CurrentUserType()))%></span>
                    </div>
                </div>
            </div>
        </div>

        <div class="grid grid-stats">
            <div class="stat">
                <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg></span>
                <div><div class="stat-val"><%=H(PF_nPl)%></div><div class="stat-lbl">Playlists propias</div></div>
            </div>
            <div class="stat">
                <span class="stat-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/></svg></span>
                <div><div class="stat-val"><%=H(PF_nPlays)%></div><div class="stat-lbl">Canciones en playlists</div></div>
            </div>
        </div>

        <div class="card" style="margin-top:18px">
            <h3>Accesos rapidos</h3>
            <div class="flex flex-wrap" style="gap:9px;margin-top:12px">
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/playlists.asp">Mis playlists</a>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/songs.asp">Catalogo</a>
                <% If IsAdmin() Then %><a class="btn btn-ghost" href="<%=APP_ROOT%>/admin/index.asp">Administracion</a><% End If %>
                <a class="btn btn-danger" href="<%=APP_ROOT%>/logout.asp">Cerrar sesion</a>
            </div>
        </div>
    </div>
</div>

<!--#include file="includes/footer.asp"-->
