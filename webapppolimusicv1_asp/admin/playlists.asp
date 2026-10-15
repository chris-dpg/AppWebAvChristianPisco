<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<!--#include file="../includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - admin/playlists.asp
'  CRUD de todas las playlists del sistema (TBL_PLAYLIST).
' ---------------------------------------------------------------------
RequireAdmin

PAGE_TITLE  = "Playlists"
PAGE_ACTIVE = "admin"

Const AP_PER_PAGE = 10

Dim AP_action, AP_id, AP_err, AP_list, AP_total, AP_page, AP_pages, AP_q
Dim AP_title, AP_type, AP_photo, AP_user, AP_date, AP_songsCsv
Dim AP_where, AP_params, AP_offset, AP_baseUrl, AP_rs, AP_files, AP_ids, AP_i
Dim AP_userOpts, AP_songOpts, AP_ur, AP_sr

AP_action = LCase(QStr("action"))
If Len(AP_action) = 0 Then AP_action = "list"
AP_id       = QInt("id", 0)
AP_err      = ""
AP_title    = ""
AP_type     = CFG_PLAYLIST_PUBLIC
AP_photo    = CFG_DIR_PLAYLIST & "/default.jpg"
AP_user     = CurrentUserId()
AP_date     = FmtDateInput(Now())
AP_q        = QStr("q")
AP_page     = QInt("page", 1)
If AP_page < 1 Then AP_page = 1
AP_files    = ListMediaFiles(CFG_DIR_PLAYLIST, "|jpg|jpeg|png|gif|webp|")
AP_songsCsv = ""

If IsPost() Then
    Dim AP_act
    AP_act = LCase(FStr("action"))

    If AP_act = "save" Then
        AP_id       = FInt("id", 0)
        AP_title    = FStr("title")
        AP_type     = FInt("type", CFG_PLAYLIST_PUBLIC)
        AP_photo    = FStr("photo")
        AP_user     = FInt("id_user", CurrentUserId())
        AP_date     = FStr("creation_date")
        AP_songsCsv = FStr("songs")
        If Len(AP_photo) = 0 Then AP_photo = CFG_DIR_PLAYLIST & "/default.jpg"

        If Len(AP_title) < 1 Then
            AP_err = "El titulo de la playlist es obligatorio."
        ElseIf Len(AP_title) > 50 Then
            AP_err = "El titulo no puede superar los 50 caracteres."
        ElseIf Len(AP_date) > 0 And Not IsDate(AP_date) Then
            AP_err = "La fecha de creacion no es valida."
        ElseIf CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_USER WHERE ID_USER = ?", Array(CStr(AP_user))), 0) = 0 Then
            AP_err = "El propietario seleccionado no existe."
        End If

        If Len(AP_err) = 0 Then
            Dim AP_dbErr
            AP_dbErr = 0
            On Error Resume Next
            If AP_id > 0 Then
                DbExec "UPDATE TBL_PLAYLIST SET ID_USER = ?, TITLE = ?, TYPE = ?, PHOTO = ?, CREATION_DATE = ? WHERE ID_PLAYLIST = ?", _
                       Array(CStr(AP_user), AP_title, CStr(AP_type), AP_photo, DateToSql(AP_date), CStr(AP_id))
            Else
                DbExec "INSERT INTO TBL_PLAYLIST (ID_USER, TITLE, CREATION_DATE, TYPE, PHOTO) VALUES (?, ?, ?, ?, ?)", _
                       Array(CStr(AP_user), AP_title, DateToSql(AP_date), CStr(AP_type), AP_photo)
                AP_id = CIntOr(DbScalar("SELECT CAST(@@IDENTITY AS INT)", Null), 0)
            End If
            AP_dbErr = Err.Number
            Err.Clear
            On Error GoTo 0

            If AP_dbErr <> 0 Or AP_id <= 0 Then
                AP_err = "No se pudo guardar la playlist."
            Else
                DbExec "DELETE FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ?", Array(CStr(AP_id))
                AP_ids = SplitIds(AP_songsCsv)
                For AP_i = 0 To UBound(AP_ids)
                    DbExec "INSERT INTO TBL_PLAYLIST_SONG (ID_PLAYLIST, ID_SONG) VALUES (?, ?)", Array(CStr(AP_id), CStr(AP_ids(AP_i)))
                Next
                SetFlash "ok", "Playlist guardada correctamente."
                RedirectTo APP_ROOT & "/admin/playlists.asp"
            End If
        End If

    ElseIf AP_act = "delete" Then
        AP_id = FInt("id", 0)
        If CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ?", Array(CStr(AP_id))), 0) = 0 Then
            SetFlash "error", "La playlist indicada no existe."
        Else
            DbExec "DELETE FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ?", Array(CStr(AP_id))
            DbExec "DELETE FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ?", Array(CStr(AP_id))
            SetFlash "ok", "Playlist eliminada."
        End If
        RedirectTo APP_ROOT & "/admin/playlists.asp"
    End If
End If

If AP_action = "edit" And AP_id > 0 And Len(AP_err) = 0 Then
    Set AP_rs = DbRs("SELECT ID_USER, TITLE, TYPE, PHOTO, CREATION_DATE FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ?", Array(CStr(AP_id)))
    If AP_rs Is Nothing Then
        AP_err = "No se pudo consultar la playlist."
    ElseIf AP_rs.State <> AD_STATE_OPEN Then
        AP_err = "No se pudo consultar la playlist."
    ElseIf AP_rs.EOF Then
        AP_rs.Close
        RedirectTo APP_ROOT & "/admin/playlists.asp?err=" & UrlEnc("La playlist solicitada no existe.")
    Else
        AP_title = AP_rs("TITLE") & ""
        AP_type  = CIntOr(AP_rs("TYPE"), CFG_PLAYLIST_PUBLIC)
        AP_photo = Nz(AP_rs("PHOTO"), CFG_DIR_PLAYLIST & "/default.jpg")
        AP_user  = CIntOr(AP_rs("ID_USER"), CurrentUserId())
        AP_date  = FmtDateInput(AP_rs("CREATION_DATE"))
        AP_rs.Close
        AP_songsCsv = CsvFromQuery("SELECT ID_SONG FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ? ORDER BY ID_SONG", Array(CStr(AP_id)))
    End If
End If

If AP_action = "new" Then AP_id = 0

If AP_action <> "new" And AP_action <> "edit" Then
    AP_where = ""
    AP_params = Null
    If Len(AP_q) > 0 Then
        AP_where = " WHERE (P.TITLE LIKE ? OR U.USERNAME LIKE ?)"
        AP_params = Array("%" & AP_q & "%", "%" & AP_q & "%")
    End If
    AP_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST P INNER JOIN TBL_USER U ON U.ID_USER = P.ID_USER" & AP_where, AP_params), 0)
    AP_pages = Int((AP_total + AP_PER_PAGE - 1) / AP_PER_PAGE)
    If AP_pages < 1 Then AP_pages = 1
    If AP_page > AP_pages Then AP_page = AP_pages
    AP_offset = (AP_page - 1) * AP_PER_PAGE
    AP_baseUrl = APP_ROOT & "/admin/playlists.asp?q=" & UrlEnc(AP_q)

    Set AP_list = DbRs("SELECT P.ID_PLAYLIST, P.TITLE, P.TYPE, P.PHOTO, P.CREATION_DATE, U.USERNAME, " & _
        "(SELECT COUNT(*) FROM TBL_PLAYLIST_SONG PS WHERE PS.ID_PLAYLIST = P.ID_PLAYLIST) AS TRACKS " & _
        "FROM TBL_PLAYLIST P INNER JOIN TBL_USER U ON U.ID_USER = P.ID_USER" & AP_where & _
        " ORDER BY P.ID_PLAYLIST OFFSET " & AP_offset & " ROWS FETCH NEXT " & AP_PER_PAGE & " ROWS ONLY", AP_params)
End If

' Propietarios
AP_userOpts = ""
Set AP_ur = DbRs("SELECT ID_USER, USERNAME FROM TBL_USER ORDER BY USERNAME", Null)
If Not (AP_ur Is Nothing) Then
    If AP_ur.State = AD_STATE_OPEN Then
        Do While Not AP_ur.EOF
            AP_userOpts = AP_userOpts & "<option value=""" & AP_ur("ID_USER") & """" & _
                SelIf(CStr(AP_ur("ID_USER")) = CStr(AP_user)) & ">" & H(AP_ur("USERNAME")) & "</option>"
            AP_ur.MoveNext
        Loop
        AP_ur.Close
    End If
End If

' Canciones
AP_songOpts = ""
Set AP_sr = DbRs("SELECT S.ID_SONG, S.SONG_NAME, " & _
    "(SELECT TOP 1 LTRIM(RTRIM(A.ARTIST_NAME + ' ' + ISNULL(A.ARTIST_LASTNAME, ''))) FROM TBL_PLAYER P " & _
    "INNER JOIN TBL_ARTIST A ON A.ID_ARTIST = P.ID_ARTIST WHERE P.ID_SONG = S.ID_SONG) AS ARTIST_NAME " & _
    "FROM TBL_SONG S ORDER BY S.SONG_NAME", Null)
If Not (AP_sr Is Nothing) Then
    If AP_sr.State = AD_STATE_OPEN Then
        Do While Not AP_sr.EOF
            AP_songOpts = AP_songOpts & "<option value=""" & AP_sr("ID_SONG") & """" & _
                SelIf(InIdList(AP_songsCsv, AP_sr("ID_SONG"))) & ">" & _
                H(AP_sr("SONG_NAME")) & " &mdash; " & H(Nz(AP_sr("ARTIST_NAME"), "sin artista")) & "</option>"
            AP_sr.MoveNext
        Loop
        AP_sr.Close
    End If
End If
%>
<!--#include file="../includes/header.asp"-->

<% If AP_action = "new" Or AP_action = "edit" Then %>

    <div class="crumbs"><a href="<%=APP_ROOT%>/admin/index.asp">Administracion</a><span>/</span><a href="<%=APP_ROOT%>/admin/playlists.asp">Playlists</a><span>/</span><% If AP_id > 0 Then %>Editar<% Else %>Nueva<% End If %></div>

    <section class="hero">
        <h1><% If AP_id > 0 Then %>Editar playlist<% Else %>Nueva playlist<% End If %></h1>
        <p class="hero-sub">Como administrador puedes asignar la playlist a cualquier usuario y gestionar sus canciones.</p>
    </section>

    <% If Len(AP_err) > 0 Then %>
    <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(AP_err)%></span></div>
    <% End If %>

    <div class="card">
        <form method="post" action="<%=APP_ROOT%>/admin/playlists.asp">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="<%=AP_id%>">

            <div class="form-grid">
                <div class="field span-2">
                    <label for="title">Titulo *</label>
                    <input class="input" type="text" id="title" name="title" value="<%=H(AP_title)%>" maxlength="50" required autofocus>
                </div>
                <div class="field">
                    <label for="id_user">Propietario</label>
                    <select class="select" id="id_user" name="id_user"><%=AP_userOpts%></select>
                </div>
                <div class="field">
                    <label for="type">Visibilidad</label>
                    <select class="select" id="type" name="type">
                        <%=OptionsFromPairs("0|1", "Publica|Privada", CStr(AP_type))%>
                    </select>
                </div>
                <div class="field">
                    <label for="creation_date">Fecha de creacion</label>
                    <input class="input" type="date" id="creation_date" name="creation_date" value="<%=H(AP_date)%>">
                </div>
                <div class="field">
                    <label for="photo">Portada</label>
                    <select class="select" id="photo" name="photo">
                        <%=OptionsFromList(AP_files, AP_photo)%>
                    </select>
                </div>
                <div class="field span-2">
                    <label for="songs">Canciones de la playlist (Ctrl + clic para varias)</label>
                    <select class="select" id="songs" name="songs" multiple size="10">
                        <%=AP_songOpts%>
                    </select>
                    <span class="hint">Se guarda en TBL_PLAYLIST_SONG.</span>
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">Guardar playlist</button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/admin/playlists.asp">Cancelar</a>
            </div>
        </form>
    </div>

<% Else %>

    <section class="hero">
        <h1>Gestion de playlists</h1>
        <p class="hero-sub">Todas las playlists del sistema. Total: <b><%=H(AP_total)%></b>.</p>
        <div class="hero-actions">
            <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/admin/playlists.asp?action=new">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
                Nueva playlist
            </a>
        </div>
    </section>

    <div class="toolbar">
        <form method="get" action="<%=APP_ROOT%>/admin/playlists.asp">
            <div class="search-box" style="margin-left:0;min-width:260px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" value="<%=H(AP_q)%>" placeholder="Buscar playlist o propietario..." aria-label="Buscar playlist">
            </div>
        </form>
    </div>

    <div class="table-wrap">
        <table class="tbl">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Playlist</th>
                    <th>Propietario</th>
                    <th>Tipo</th>
                    <th>Creada</th>
                    <th class="col-plays">Canciones</th>
                    <th class="col-act">Acciones</th>
                </tr>
            </thead>
            <tbody>
            <%
            If AP_list Is Nothing Then
                Response.Write "<tr><td colspan=""7"" class=""muted"">No se pudieron cargar las playlists.</td></tr>"
            ElseIf AP_list.State <> AD_STATE_OPEN Then
                Response.Write "<tr><td colspan=""7"" class=""muted"">No se pudieron cargar las playlists.</td></tr>"
            ElseIf AP_list.EOF Then
                Response.Write "<tr><td colspan=""7"" class=""muted"">No hay playlists que mostrar.</td></tr>"
            Else
                Do While Not AP_list.EOF
            %>
            <tr class="data-row">
                <td class="col-num"><%=AP_list("ID_PLAYLIST")%></td>
                <td>
                    <div class="song-cell">
                        <img class="song-cover" src="<%=H(ImgUrl(AP_list("PHOTO"), "assets/img/cover-default.png"))%>" alt="" loading="lazy">
                        <div class="song-meta">
                            <div class="song-title"><%=H(AP_list("TITLE"))%></div>
                            <div class="song-artist">ID <%=AP_list("ID_PLAYLIST")%></div>
                        </div>
                    </div>
                </td>
                <td class="muted"><%=H(AP_list("USERNAME"))%></td>
                <td>
                    <% If CIntOr(AP_list("TYPE"), 0) = CFG_PLAYLIST_PRIVATE Then %>
                        <span class="badge badge-muted">Privada</span>
                    <% Else %>
                        <span class="badge badge-ok">Publica</span>
                    <% End If %>
                </td>
                <td class="muted nowrap"><%=H(FmtDate(AP_list("CREATION_DATE")))%></td>
                <td class="col-plays"><%=H(Nz(AP_list("TRACKS"), 0))%></td>
                <td class="col-act">
                    <div class="actions-cell">
                        <a class="btn-icon" href="<%=APP_ROOT%>/playlist_detail.asp?id=<%=AP_list("ID_PLAYLIST")%>" title="Ver"><%=IcoEye()%></a>
                        <a class="btn-icon" href="<%=APP_ROOT%>/admin/playlists.asp?action=edit&id=<%=AP_list("ID_PLAYLIST")%>" title="Editar"><%=IcoEdit()%></a>
                        <form action="<%=APP_ROOT%>/admin/playlists.asp" method="post" style="display:inline"
                              onsubmit="return confirm('Eliminar la playlist y sus canciones asociadas?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%=AP_list("ID_PLAYLIST")%>">
                            <button class="btn-icon danger" type="submit" title="Eliminar"><%=IcoTrash()%></button>
                        </form>
                    </div>
                </td>
            </tr>
            <%
                    AP_list.MoveNext
                Loop
                AP_list.Close
            End If
            %>
            </tbody>
        </table>
    </div>

    <% RenderPager AP_baseUrl, AP_page, AP_pages %>

<% End If %>

<!--#include file="../includes/footer.asp"-->
