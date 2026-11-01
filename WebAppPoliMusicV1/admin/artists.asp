<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<!--#include file="../includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - admin/artists.asp
'  CRUD de artistas (TBL_ARTIST).
' ---------------------------------------------------------------------
RequireAdmin

PAGE_TITLE  = "Artistas"
PAGE_ACTIVE = "admin"

Const AA_PER_PAGE = 10

Dim AA_action, AA_id, AA_err, AA_list, AA_total, AA_page, AA_pages, AA_q
Dim AA_name, AA_lastname, AA_image, AA_files, AA_rs
Dim AA_where, AA_params, AA_offset, AA_baseUrl, AA_nSongs

AA_action = LCase(QStr("action"))
If Len(AA_action) = 0 Then AA_action = "list"
AA_id       = QInt("id", 0)
AA_err      = ""
AA_name     = ""
AA_lastname = ""
AA_image    = CFG_DIR_ARTIST & "/artist1.jpg"
AA_q        = QStr("q")
AA_page     = QInt("page", 1)
If AA_page < 1 Then AA_page = 1
AA_files    = ListMediaFiles(CFG_DIR_ARTIST, "|jpg|jpeg|png|gif|webp|")

If IsPost() Then
    Dim AP_act
    AP_act = LCase(FStr("action"))

    If AP_act = "save" Then
        AA_id       = FInt("id", 0)
        AA_name     = FStr("artist_name")
        AA_lastname = FStr("artist_lastname")
        AA_image    = FStr("artist_image")
        If Len(AA_image) = 0 Then AA_image = CFG_DIR_ARTIST & "/artist1.jpg"

        If Len(AA_name) < 1 Then
            AA_err = "El nombre del artista es obligatorio."
        ElseIf Len(AA_name) > 100 Then
            AA_err = "El nombre no puede superar los 100 caracteres."
        ElseIf Len(AA_lastname) > 100 Then
            AA_err = "El apellido no puede superar los 100 caracteres."
        End If

        If Len(AA_err) = 0 Then
            Dim AA_dbErr, AA_wasNew
            AA_dbErr = 0
            AA_wasNew = (AA_id = 0)
            On Error Resume Next
            If AA_id > 0 Then
                DbExec "UPDATE TBL_ARTIST SET ARTIST_NAME = ?, ARTIST_LASTNAME = ?, ARTIST_IMAGE = ? WHERE ID_ARTIST = ?", _
                       Array(AA_name, NullIfBlank(AA_lastname), AA_image, CStr(AA_id))
            Else
                DbExec "INSERT INTO TBL_ARTIST (ARTIST_NAME, ARTIST_LASTNAME, ARTIST_IMAGE) VALUES (?, ?, ?)", _
                       Array(AA_name, NullIfBlank(AA_lastname), AA_image)
            End If
            AA_dbErr = Err.Number
            Err.Clear
            On Error GoTo 0

            If AA_dbErr <> 0 Then
                AA_err = "No se pudo guardar el artista."
            Else
                If AA_wasNew Then
                    SetFlash "ok", "Artista creado correctamente."
                Else
                    SetFlash "ok", "Artista actualizado correctamente."
                End If
                RedirectTo APP_ROOT & "/admin/artists.asp"
            End If
        End If

    ElseIf AP_act = "delete" Then
        AA_id = FInt("id", 0)
        If CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ARTIST WHERE ID_ARTIST = ?", Array(CStr(AA_id))), 0) = 0 Then
            SetFlash "error", "El artista indicado no existe."
        Else
            DbExec "DELETE FROM TBL_PLAYER WHERE ID_ARTIST = ?", Array(CStr(AA_id))
            DbExec "DELETE FROM TBL_ARTIST WHERE ID_ARTIST = ?", Array(CStr(AA_id))
            SetFlash "ok", "Artista eliminado del catalogo."
        End If
        RedirectTo APP_ROOT & "/admin/artists.asp"
    End If
End If

If AA_action = "edit" And AA_id > 0 And Len(AA_err) = 0 Then
    Set AA_rs = DbRs("SELECT ARTIST_NAME, ARTIST_LASTNAME, ARTIST_IMAGE FROM TBL_ARTIST WHERE ID_ARTIST = ?", Array(CStr(AA_id)))
    If AA_rs Is Nothing Then
        AA_err = "No se pudo consultar el artista."
    ElseIf AA_rs.State <> AD_STATE_OPEN Then
        AA_err = "No se pudo consultar el artista."
    ElseIf AA_rs.EOF Then
        AA_rs.Close
        RedirectTo APP_ROOT & "/admin/artists.asp?err=" & UrlEnc("El artista solicitado no existe.")
    Else
        AA_name     = AA_rs("ARTIST_NAME") & ""
        AA_lastname = Nz(AA_rs("ARTIST_LASTNAME"), "")
        AA_image    = Nz(AA_rs("ARTIST_IMAGE"), CFG_DIR_ARTIST & "/artist1.jpg")
        AA_rs.Close
    End If
End If

If AA_action = "new" Then AA_id = 0

If AA_action <> "new" And AA_action <> "edit" Then
    AA_where = ""
    AA_params = Null
    If Len(AA_q) > 0 Then
        AA_where = " WHERE (A.ARTIST_NAME LIKE ? OR A.ARTIST_LASTNAME LIKE ?)"
        AA_params = Array("%" & AA_q & "%", "%" & AA_q & "%")
    End If
    AA_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ARTIST A" & AA_where, AA_params), 0)
    AA_pages = Int((AA_total + AA_PER_PAGE - 1) / AA_PER_PAGE)
    If AA_pages < 1 Then AA_pages = 1
    If AA_page > AA_pages Then AA_page = AA_pages
    AA_offset = (AA_page - 1) * AA_PER_PAGE
    AA_baseUrl = APP_ROOT & "/admin/artists.asp?q=" & UrlEnc(AA_q)

    Set AA_list = DbRs("SELECT A.ID_ARTIST, A.ARTIST_NAME, A.ARTIST_LASTNAME, A.ARTIST_IMAGE, " & _
        "(SELECT COUNT(*) FROM TBL_PLAYER P WHERE P.ID_ARTIST = A.ID_ARTIST) AS SONGS " & _
        "FROM TBL_ARTIST A" & AA_where & " ORDER BY A.ID_ARTIST " & _
        "OFFSET " & AA_offset & " ROWS FETCH NEXT " & AA_PER_PAGE & " ROWS ONLY", AA_params)
End If
%>
<!--#include file="../includes/header.asp"-->

<% If AA_action = "new" Or AA_action = "edit" Then %>

    <div class="crumbs"><a href="<%=APP_ROOT%>/admin/index.asp">Administracion</a><span>/</span><a href="<%=APP_ROOT%>/admin/artists.asp">Artistas</a><span>/</span><% If AA_id > 0 Then %>Editar<% Else %>Nuevo<% End If %></div>

    <section class="hero">
        <h1><% If AA_id > 0 Then %>Editar artista<% Else %>Nuevo artista<% End If %></h1>
        <p class="hero-sub">Datos del artista e imagen que se mostrara en el catalogo.</p>
    </section>

    <% If Len(AA_err) > 0 Then %>
    <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(AA_err)%></span></div>
    <% End If %>

    <div class="card">
        <form method="post" action="<%=APP_ROOT%>/admin/artists.asp">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="<%=AA_id%>">

            <div class="form-grid">
                <div class="field">
                    <label for="artist_name">Nombre *</label>
                    <input class="input" type="text" id="artist_name" name="artist_name" value="<%=H(AA_name)%>" maxlength="100" required autofocus>
                </div>
                <div class="field">
                    <label for="artist_lastname">Apellido</label>
                    <input class="input" type="text" id="artist_lastname" name="artist_lastname" value="<%=H(AA_lastname)%>" maxlength="100">
                </div>
                <div class="field">
                    <label for="artist_image">Imagen</label>
                    <select class="select" id="artist_image" name="artist_image">
                        <%=OptionsFromList(AA_files, AA_image)%>
                    </select>
                    <span class="hint">Archivos de <code>artistImages/</code>.</span>
                </div>
                <div class="field">
                    <label>Vista previa</label>
                    <img src="<%=H(ImgUrl(AA_image, "assets/img/avatar-default.png"))%>" alt="Vista previa"
                         style="width:104px;height:104px;border-radius:50%;object-fit:cover;border:2px solid var(--border)">
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">Guardar artista</button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/admin/artists.asp">Cancelar</a>
            </div>
        </form>
    </div>

<% Else %>

    <section class="hero">
        <h1>Gestion de artistas</h1>
        <p class="hero-sub">Administra los artistas del catalogo. Total: <b><%=H(AA_total)%></b>.</p>
        <div class="hero-actions">
            <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/admin/artists.asp?action=new">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
                Nuevo artista
            </a>
        </div>
    </section>

    <div class="toolbar">
        <form method="get" action="<%=APP_ROOT%>/admin/artists.asp">
            <div class="search-box" style="margin-left:0;min-width:260px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" value="<%=H(AA_q)%>" placeholder="Buscar artista..." aria-label="Buscar artista">
            </div>
        </form>
    </div>

    <div class="table-wrap">
        <table class="tbl">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Artista</th>
                    <th>Imagen</th>
                    <th class="col-plays">Canciones</th>
                    <th class="col-act">Acciones</th>
                </tr>
            </thead>
            <tbody>
            <%
            If AA_list Is Nothing Then
                Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudieron cargar los artistas.</td></tr>"
            ElseIf AA_list.State <> AD_STATE_OPEN Then
                Response.Write "<tr><td colspan=""5"" class=""muted"">No se pudieron cargar los artistas.</td></tr>"
            ElseIf AA_list.EOF Then
                Response.Write "<tr><td colspan=""5"" class=""muted"">No hay artistas que mostrar.</td></tr>"
            Else
                Do While Not AA_list.EOF
            %>
            <tr class="data-row">
                <td class="col-num"><%=AA_list("ID_ARTIST")%></td>
                <td>
                    <div class="song-cell">
                        <img class="song-cover" style="border-radius:50%" src="<%=H(ImgUrl(AA_list("ARTIST_IMAGE"), "assets/img/avatar-default.png"))%>" alt="" loading="lazy">
                        <div class="song-meta">
                            <div class="song-title"><%=H(AA_list("ARTIST_NAME"))%> <%=H(Nz(AA_list("ARTIST_LASTNAME"), ""))%></div>
                            <div class="song-artist">ID <%=AA_list("ID_ARTIST")%></div>
                        </div>
                    </div>
                </td>
                <td class="muted" style="font-size:12px"><code><%=H(Nz(AA_list("ARTIST_IMAGE"), "-"))%></code></td>
                <td class="col-plays"><%=H(Nz(AA_list("SONGS"), 0))%></td>
                <td class="col-act">
                    <div class="actions-cell">
                        <a class="btn-icon" href="<%=APP_ROOT%>/artist_detail.asp?id=<%=AA_list("ID_ARTIST")%>" title="Ver en el catalogo"><%=IcoEye()%></a>
                        <a class="btn-icon" href="<%=APP_ROOT%>/admin/artists.asp?action=edit&id=<%=AA_list("ID_ARTIST")%>" title="Editar"><%=IcoEdit()%></a>
                        <form action="<%=APP_ROOT%>/admin/artists.asp" method="post" style="display:inline"
                              onsubmit="return confirm('Eliminar el artista y sus asignaciones a canciones?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%=AA_list("ID_ARTIST")%>">
                            <button class="btn-icon danger" type="submit" title="Eliminar"><%=IcoTrash()%></button>
                        </form>
                    </div>
                </td>
            </tr>
            <%
                    AA_list.MoveNext
                Loop
                AA_list.Close
            End If
            %>
            </tbody>
        </table>
    </div>

    <% RenderPager AA_baseUrl, AA_page, AA_pages %>

<% End If %>

<!--#include file="../includes/footer.asp"-->
