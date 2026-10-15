<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<!--#include file="../includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - admin/users.asp
'  CRUD completo de usuarios (TBL_USER).
' ---------------------------------------------------------------------
RequireAdmin

PAGE_TITLE  = "Usuarios"
PAGE_ACTIVE = "admin"

Const AU_PER_PAGE = 10

Dim AU_action, AU_id, AU_err, AU_list, AU_total, AU_page, AU_pages, AU_q
Dim AU_user, AU_email, AU_birth, AU_photo, AU_type, AU_pwd, AU_pwd2, AU_files
Dim AU_where, AU_params, AU_offset, AU_baseUrl, AU_dup, AU_nAdmins

AU_action = LCase(QStr("action"))
If Len(AU_action) = 0 Then AU_action = "list"
AU_id     = QInt("id", 0)
AU_err    = ""
AU_user   = ""
AU_email  = ""
AU_birth  = ""
AU_photo  = CFG_DIR_USERS & "/default.jpg"
AU_type   = CFG_USER_NORMAL
AU_pwd    = ""
AU_pwd2   = ""
AU_q      = QStr("q")
AU_page   = QInt("page", 1)
If AU_page < 1 Then AU_page = 1
AU_files  = ListMediaFiles(CFG_DIR_USERS, "|jpg|jpeg|png|gif|webp|")

' ---------- Escrituras ----------
If IsPost() Then
    Dim AP_act
    AP_act = LCase(FStr("action"))

    If AP_act = "save" Then
        AU_id    = FInt("id", 0)
        AU_user  = FStr("username")
        AU_email = FStr("email")
        AU_birth = FStr("birthday")
        AU_photo = FStr("user_photo")
        AU_type  = FInt("user_type", CFG_USER_NORMAL)
        AU_pwd   = Request.Form("password") & ""
        AU_pwd2  = Request.Form("password2") & ""
        If Len(AU_photo) = 0 Then AU_photo = CFG_DIR_USERS & "/default.jpg"

        If Len(AU_user) < 3 Or Len(AU_user) > 50 Then
            AU_err = "El nombre de usuario debe tener entre 3 y 50 caracteres."
        ElseIf InStr(AU_user, " ") > 0 Then
            AU_err = "El nombre de usuario no puede contener espacios."
        ElseIf Len(AU_email) = 0 Or InStr(AU_email, "@") < 2 Or InStr(AU_email, ".") = 0 Then
            AU_err = "Debes indicar un correo electronico valido."
        ElseIf Len(AU_birth) > 0 And Not IsDate(AU_birth) Then
            AU_err = "La fecha de nacimiento no es valida."
        ElseIf AU_id = 0 And Len(AU_pwd) < 6 Then
            AU_err = "La contrasena es obligatoria (minimo 6 caracteres)."
        ElseIf Len(AU_pwd) > 0 And Len(AU_pwd) < 6 Then
            AU_err = "La contrasena debe tener al menos 6 caracteres."
        ElseIf AU_pwd <> AU_pwd2 Then
            AU_err = "Las contrasenas no coinciden."
        Else
            AU_dup = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE USERNAME = ? AND ID_USER <> ?", Array(AU_user, CStr(AU_id))), 0)
            If AU_dup > 0 Then
                AU_err = "Ese nombre de usuario ya esta en uso."
            Else
                AU_dup = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE EMAIL = ? AND ID_USER <> ?", Array(AU_email, CStr(AU_id))), 0)
                If AU_dup > 0 Then AU_err = "Ese correo electronico ya esta registrado."
            End If
        End If

        ' Proteccion: no quitarse a si mismo el rol de administrador
        If Len(AU_err) = 0 And AU_id = CurrentUserId() And AU_type <> CFG_USER_ADMIN Then
            AU_err = "No puedes quitarte a ti mismo el rol de administrador."
        End If
        ' Proteccion: debe quedar al menos un administrador
        If Len(AU_err) = 0 And AU_id > 0 And AU_type <> CFG_USER_ADMIN Then
            AU_nAdmins = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE USER_TYPE = 1 AND ID_USER <> ?", Array(CStr(AU_id))), 0)
            If AU_nAdmins = 0 Then AU_err = "Debe existir al menos un administrador en el sistema."
        End If

        If Len(AU_err) = 0 Then
            Dim AU_dbErr, AU_wasNew
            AU_dbErr = 0
            AU_wasNew = (AU_id = 0)
            On Error Resume Next
            If AU_id > 0 Then
                If Len(AU_pwd) > 0 Then
                    DbExec "UPDATE TBL_USER SET USERNAME = ?, EMAIL = ?, BIRTHDAY = ?, USER_PHOTO = ?, USER_TYPE = ?, " & _
                           "PASSWORD = CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST(? AS VARCHAR(200))), 2) WHERE ID_USER = ?", _
                           Array(AU_user, AU_email, DateToSql(AU_birth), AU_photo, CStr(AU_type), AU_pwd, CStr(AU_id))
                Else
                    DbExec "UPDATE TBL_USER SET USERNAME = ?, EMAIL = ?, BIRTHDAY = ?, USER_PHOTO = ?, USER_TYPE = ? WHERE ID_USER = ?", _
                           Array(AU_user, AU_email, DateToSql(AU_birth), AU_photo, CStr(AU_type), CStr(AU_id))
                End If
            Else
                DbExec "INSERT INTO TBL_USER (USERNAME, PASSWORD, EMAIL, BIRTHDAY, USER_PHOTO, USER_TYPE) " & _
                       "VALUES (?, CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST(? AS VARCHAR(200))), 2), ?, ?, ?, ?)", _
                       Array(AU_user, AU_pwd, AU_email, DateToSql(AU_birth), AU_photo, CStr(AU_type))
            End If
            AU_dbErr = Err.Number
            Err.Clear
            On Error GoTo 0

            If AU_dbErr <> 0 Then
                AU_err = "No se pudo guardar el usuario (revisa los datos e intentalo de nuevo)."
            Else
                If AU_wasNew Then
                    SetFlash "ok", "Usuario creado correctamente."
                Else
                    SetFlash "ok", "Usuario actualizado correctamente."
                End If
                RedirectTo APP_ROOT & "/admin/users.asp"
            End If
        End If

    ElseIf AP_act = "delete" Then
        AU_id = FInt("id", 0)
        If AU_id = CurrentUserId() Then
            SetFlash "error", "No puedes eliminar tu propia cuenta."
        ElseIf CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE ID_USER = ?", Array(CStr(AU_id))), 0) = 0 Then
            SetFlash "error", "El usuario indicado no existe."
        ElseIf CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE USER_TYPE = 1 AND ID_USER <> ?", Array(CStr(AU_id))), 0) = 0 And CIntOr(DbScalar("SELECT USER_TYPE FROM TBL_USER WHERE ID_USER = ?", Array(CStr(AU_id))), 0) = CFG_USER_ADMIN Then
            SetFlash "error", "Debe existir al menos un administrador en el sistema."
        Else
            ' Borrado en cascada manual (la FK de TBL_PLAYLIST apunta a TBL_USER)
            DbExec "DELETE FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST IN (SELECT ID_PLAYLIST FROM TBL_PLAYLIST WHERE ID_USER = ?)", Array(CStr(AU_id))
            DbExec "DELETE FROM TBL_PLAYLIST WHERE ID_USER = ?", Array(CStr(AU_id))
            DbExec "DELETE FROM TBL_USER WHERE ID_USER = ?", Array(CStr(AU_id))
            SetFlash "ok", "Usuario eliminado junto con sus playlists."
        End If
        RedirectTo APP_ROOT & "/admin/users.asp"
    End If
End If

' ---------- Carga del formulario ----------
If AU_action = "edit" And AU_id > 0 And Len(AU_err) = 0 Then
    Dim AU_rs
    Set AU_rs = DbRs("SELECT USERNAME, EMAIL, BIRTHDAY, USER_PHOTO, USER_TYPE FROM TBL_USER WHERE ID_USER = ?", Array(CStr(AU_id)))
    If AU_rs Is Nothing Then
        AU_err = "No se pudo consultar el usuario."
    ElseIf AU_rs.State <> AD_STATE_OPEN Then
        AU_err = "No se pudo consultar el usuario."
    ElseIf AU_rs.EOF Then
        AU_rs.Close
        RedirectTo APP_ROOT & "/admin/users.asp?err=" & UrlEnc("El usuario solicitado no existe.")
    Else
        AU_user  = AU_rs("USERNAME") & ""
        AU_email = AU_rs("EMAIL") & ""
        AU_birth = FmtDateInput(AU_rs("BIRTHDAY"))
        AU_photo = Nz(AU_rs("USER_PHOTO"), CFG_DIR_USERS & "/default.jpg")
        AU_type  = CIntOr(AU_rs("USER_TYPE"), CFG_USER_NORMAL)
        AU_rs.Close
    End If
End If

If AU_action = "new" Then AU_id = 0

' ---------- Listado ----------
If AU_action <> "new" And AU_action <> "edit" Then
    AU_where = ""
    AU_params = Null
    If Len(AU_q) > 0 Then
        AU_where = " WHERE (U.USERNAME LIKE ? OR U.EMAIL LIKE ?)"
        AU_params = Array("%" & AU_q & "%", "%" & AU_q & "%")
    End If
    AU_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER U" & AU_where, AU_params), 0)
    AU_pages = Int((AU_total + AU_PER_PAGE - 1) / AU_PER_PAGE)
    If AU_pages < 1 Then AU_pages = 1
    If AU_page > AU_pages Then AU_page = AU_pages
    AU_offset = (AU_page - 1) * AU_PER_PAGE
    AU_baseUrl = APP_ROOT & "/admin/users.asp?q=" & UrlEnc(AU_q)

    Set AU_list = DbRs("SELECT U.ID_USER, U.USERNAME, U.EMAIL, U.USER_TYPE, U.BIRTHDAY, U.USER_PHOTO, " & _
        "(SELECT COUNT(*) FROM TBL_PLAYLIST P WHERE P.ID_USER = U.ID_USER) AS PLAYLISTS " & _
        "FROM TBL_USER U" & AU_where & " ORDER BY U.ID_USER " & _
        "OFFSET " & AU_offset & " ROWS FETCH NEXT " & AU_PER_PAGE & " ROWS ONLY", AU_params)
End If
%>
<!--#include file="../includes/header.asp"-->

<% If AU_action = "new" Or AU_action = "edit" Then %>

    <div class="crumbs"><a href="<%=APP_ROOT%>/admin/index.asp">Administracion</a><span>/</span><a href="<%=APP_ROOT%>/admin/users.asp">Usuarios</a><span>/</span><% If AU_id > 0 Then %>Editar<% Else %>Nuevo<% End If %></div>

    <section class="hero">
        <h1><% If AU_id > 0 Then %>Editar usuario<% Else %>Nuevo usuario<% End If %></h1>
        <p class="hero-sub">Completa los datos de la cuenta. Las contrasenas se almacenan como SHA-1 calculado por SQL Server.</p>
    </section>

    <% If Len(AU_err) > 0 Then %>
    <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(AU_err)%></span></div>
    <% End If %>

    <div class="card">
        <form method="post" action="<%=APP_ROOT%>/admin/users.asp">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="<%=AU_id%>">

            <div class="form-grid">
                <div class="field">
                    <label for="username">Nombre de usuario *</label>
                    <input class="input" type="text" id="username" name="username" value="<%=H(AU_user)%>" maxlength="50" required autofocus>
                </div>
                <div class="field">
                    <label for="email">Correo electronico *</label>
                    <input class="input" type="email" id="email" name="email" value="<%=H(AU_email)%>" maxlength="50" required>
                </div>
                <div class="field">
                    <label for="password"><% If AU_id > 0 Then %>Nueva contrasena<% Else %>Contrasena *<% End If %></label>
                    <input class="input" type="password" id="password" name="password" placeholder="<% If AU_id > 0 Then %>Dejar vacio para no cambiar<% Else %>Minimo 6 caracteres<% End If %>">
                </div>
                <div class="field">
                    <label for="password2">Repetir contrasena</label>
                    <input class="input" type="password" id="password2" name="password2" placeholder="Repite la contrasena">
                </div>
                <div class="field">
                    <label for="birthday">Fecha de nacimiento</label>
                    <input class="input" type="date" id="birthday" name="birthday" value="<%=H(AU_birth)%>">
                </div>
                <div class="field">
                    <label for="user_photo">Foto de perfil</label>
                    <select class="select" id="user_photo" name="user_photo">
                        <%=OptionsFromList(AU_files, AU_photo)%>
                    </select>
                </div>
                <div class="field">
                    <label for="user_type">Rol</label>
                    <select class="select" id="user_type" name="user_type">
                        <%=OptionsFromPairs("0|1", "Usuario|Administrador", CStr(AU_type))%>
                    </select>
                    <span class="hint">TBL_CATALOG &gt; USER TYPE (0 = USER, 1 = ADMIN).</span>
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">Guardar usuario</button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/admin/users.asp">Cancelar</a>
            </div>
        </form>
    </div>

<% Else %>

    <section class="hero">
        <h1>Gestion de usuarios</h1>
        <p class="hero-sub">Crea, consulta, modifica y elimina las cuentas del sistema. Total: <b><%=H(AU_total)%></b>.</p>
        <div class="hero-actions">
            <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/admin/users.asp?action=new">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
                Nuevo usuario
            </a>
        </div>
    </section>

    <div class="toolbar">
        <form method="get" action="<%=APP_ROOT%>/admin/users.asp">
            <div class="search-box" style="margin-left:0;min-width:260px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" value="<%=H(AU_q)%>" placeholder="Buscar usuario o correo..." aria-label="Buscar usuario">
            </div>
        </form>
    </div>

    <div class="table-wrap">
        <table class="tbl">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Usuario</th>
                    <th>Correo</th>
                    <th>Nacimiento</th>
                    <th>Rol</th>
                    <th class="col-plays">Playlists</th>
                    <th class="col-act">Acciones</th>
                </tr>
            </thead>
            <tbody>
            <%
            If AU_list Is Nothing Then
                Response.Write "<tr><td colspan=""7"" class=""muted"">No se pudieron cargar los usuarios.</td></tr>"
            ElseIf AU_list.State <> AD_STATE_OPEN Then
                Response.Write "<tr><td colspan=""7"" class=""muted"">No se pudieron cargar los usuarios.</td></tr>"
            ElseIf AU_list.EOF Then
                Response.Write "<tr><td colspan=""7"" class=""muted"">No hay usuarios que mostrar.</td></tr>"
            Else
                Do While Not AU_list.EOF
            %>
            <tr class="data-row">
                <td class="col-num"><%=AU_list("ID_USER")%></td>
                <td>
                    <div class="song-cell">
                        <img class="song-cover" style="border-radius:50%" src="<%=H(ImgUrl(AU_list("USER_PHOTO"), CFG_DIR_USERS & "/default.jpg"))%>" alt="">
                        <div class="song-meta">
                            <div class="song-title"><%=H(AU_list("USERNAME"))%></div>
                            <div class="song-artist">ID <%=AU_list("ID_USER")%></div>
                        </div>
                    </div>
                </td>
                <td class="muted"><%=H(AU_list("EMAIL"))%></td>
                <td class="muted nowrap"><%=H(FmtDate(AU_list("BIRTHDAY")))%></td>
                <td>
                    <% If CIntOr(AU_list("USER_TYPE"), 0) = CFG_USER_ADMIN Then %>
                        <span class="badge badge-accent">Administrador</span>
                    <% Else %>
                        <span class="badge badge-muted">Usuario</span>
                    <% End If %>
                </td>
                <td class="col-plays"><%=H(Nz(AU_list("PLAYLISTS"), 0))%></td>
                <td class="col-act">
                    <div class="actions-cell">
                        <a class="btn-icon" href="<%=APP_ROOT%>/admin/users.asp?action=edit&id=<%=AU_list("ID_USER")%>" title="Editar"><%=IcoEdit()%></a>
                        <form action="<%=APP_ROOT%>/admin/users.asp" method="post" style="display:inline"
                              onsubmit="return confirm('Eliminar el usuario y todas sus playlists?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%=AU_list("ID_USER")%>">
                            <button class="btn-icon danger" type="submit" title="Eliminar"><%=IcoTrash()%></button>
                        </form>
                    </div>
                </td>
            </tr>
            <%
                    AU_list.MoveNext
                Loop
                AU_list.Close
            End If
            %>
            </tbody>
        </table>
    </div>

    <% RenderPager AU_baseUrl, AU_page, AU_pages %>

<% End If %>

<!--#include file="../includes/footer.asp"-->
