<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<!--#include file="../includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - admin/albums.asp
'  CRUD de albumes (TBL_ALBUM) + tracklist (TBL_TRACKLIST).
' ---------------------------------------------------------------------
RequireAdmin

PAGE_TITLE  = "Albumes"
PAGE_ACTIVE = "admin"

Const AB_PER_PAGE = 10

Dim AB_action, AB_id, AB_err, AB_list, AB_total, AB_page, AB_pages, AB_q
Dim AB_title, AB_year, AB_image, AB_files, AB_rs, AB_songsCsv
Dim AB_where, AB_params, AB_offset, AB_baseUrl, AB_songOpts, AB_sr, AB_ids, AB_i

AB_action = LCase(QStr("action"))
If Len(AB_action) = 0 Then AB_action = "list"
AB_id       = QInt("id", 0)
AB_err      = ""
AB_title    = ""
AB_year     = Year(Now())
AB_image    = CFG_DIR_ALBUM & "/album1.png"
AB_q        = QStr("q")
AB_page     = QInt("page", 1)
If AB_page < 1 Then AB_page = 1
AB_files    = ListMediaFiles(CFG_DIR_ALBUM, "|jpg|jpeg|png|gif|webp|")
AB_songsCsv = ""

If IsPost() Then
    Dim AP_act
    AP_act = LCase(FStr("action"))

    If AP_act = "save" Then
        AB_id       = FInt("id", 0)
        AB_title    = FStr("title_album")
        AB_year     = FInt("release_year", 0)
        AB_image    = FStr("album_image")
        AB_songsCsv = FStr("songs")
        If Len(AB_image) = 0 Then AB_image = CFG_DIR_ALBUM & "/album1.png"

        If Len(AB_title) < 1 Then
            AB_err = "El titulo del album es obligatorio."
        ElseIf Len(AB_title) > 50 Then
            AB_err = "El titulo no puede superar los 50 caracteres."
        ElseIf AB_year <> 0 And (AB_year < 1900 Or AB_year > 2100) Then
            AB_err = "El ano de lanzamiento debe estar entre 1900 y 2100."
        End If

        If Len(AB_err) = 0 Then
            Dim AB_dbErr, AB_wasNew
            AB_dbErr = 0
            AB_wasNew = (AB_id = 0)
            On Error Resume Next
            If AB_id > 0 Then
                DbExec "UPDATE TBL_ALBUM SET TITLE_ALBUM = ?, RELEASE_YEAR = ?, ALBUM_IMAGE_PATH = ? WHERE ID_ALBUM = ?", _
                       Array(AB_title, CStr(AB_year), AB_image, CStr(AB_id))
            Else
                DbExec "INSERT INTO TBL_ALBUM (TITLE_ALBUM, RELEASE_YEAR, ALBUM_IMAGE_PATH) VALUES (?, ?, ?)", _
                       Array(AB_title, CStr(AB_year), AB_image)
                AB_id = CIntOr(DbScalar("SELECT CAST(@@IDENTITY AS INT)", Null), 0)
            End If
            AB_dbErr = Err.Number
            Err.Clear
            On Error GoTo 0

            If AB_dbErr <> 0 Or AB_id <= 0 Then
                AB_err = "No se pudo guardar el album."
            Else
                DbExec "DELETE FROM TBL_TRACKLIST WHERE ID_ALBUM = ?", Array(CStr(AB_id))
                AB_ids = SplitIds(AB_songsCsv)
                For AB_i = 0 To UBound(AB_ids)
                    DbExec "INSERT INTO TBL_TRACKLIST (ID_ALBUM, ID_SONG) VALUES (?, ?)", Array(CStr(AB_id), CStr(AB_ids(AB_i)))
                Next
                SetFlash "ok", "Album guardado correctamente."
                RedirectTo APP_ROOT & "/admin/albums.asp"
            End If
        End If

    ElseIf AP_act = "delete" Then
        AB_id = FInt("id", 0)
        If CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ALBUM WHERE ID_ALBUM = ?", Array(CStr(AB_id))), 0) = 0 Then
            SetFlash "error", "El album indicado no existe."
        Else
            DbExec "DELETE FROM TBL_TRACKLIST WHERE ID_ALBUM = ?", Array(CStr(AB_id))
            DbExec "DELETE FROM TBL_ALBUM WHERE ID_ALBUM = ?", Array(CStr(AB_id))
            SetFlash "ok", "Album eliminado del catalogo."
        End If
        RedirectTo APP_ROOT & "/admin/albums.asp"
    End If
End If

If AB_action = "edit" And AB_id > 0 And Len(AB_err) = 0 Then
    Set AB_rs = DbRs("SELECT TITLE_ALBUM, RELEASE_YEAR, ALBUM_IMAGE_PATH FROM TBL_ALBUM WHERE ID_ALBUM = ?", Array(CStr(AB_id)))
    If AB_rs Is Nothing Then
        AB_err = "No se pudo consultar el album."
    ElseIf AB_rs.State <> AD_STATE_OPEN Then
        AB_err = "No se pudo consultar el album."
    ElseIf AB_rs.EOF Then
        AB_rs.Close
        RedirectTo APP_ROOT & "/admin/albums.asp?err=" & UrlEnc("El album solicitado no existe.")
    Else
        AB_title = AB_rs("TITLE_ALBUM") & ""
        AB_year  = CIntOr(AB_rs("RELEASE_YEAR"), 0)
        AB_image = Nz(AB_rs("ALBUM_IMAGE_PATH"), CFG_DIR_ALBUM & "/album1.png")
        AB_rs.Close
        AB_songsCsv = CsvFromQuery("SELECT ID_SONG FROM TBL_TRACKLIST WHERE ID_ALBUM = ? ORDER BY ID_SONG", Array(CStr(AB_id)))
    End If
End If

If AB_action = "new" Then AB_id = 0

If AB_action <> "new" And AB_action <> "edit" Then
    AB_where = ""
    AB_params = Null
    If Len(AB_q) > 0 Then
        AB_where = " WHERE AL.TITLE_ALBUM LIKE ?"
        AB_params = Array("%" & AB_q & "%")
    End If
    AB_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_ALBUM AL" & AB_where, AB_params), 0)
    AB_pages = Int((AB_total + AB_PER_PAGE - 1) / AB_PER_PAGE)
    If AB_pages < 1 Then AB_pages = 1
    If AB_page > AB_pages Then AB_page = AB_pages
    AB_offset = (AB_page - 1) * AB_PER_PAGE
    AB_baseUrl = APP_ROOT & "/admin/albums.asp?q=" & UrlEnc(AB_q)

    Set AB_list = DbRs("SELECT AL.ID_ALBUM, AL.TITLE_ALBUM, AL.RELEASE_YEAR, AL.ALBUM_IMAGE_PATH, " & _
        "(SELECT COUNT(*) FROM TBL_TRACKLIST T WHERE T.ID_ALBUM = AL.ID_ALBUM) AS TRACKS, " & _
        "(SELECT ISNULL(SUM(S.PLAYS), 0) FROM TBL_TRACKLIST T INNER JOIN TBL_SONG S ON S.ID_SONG = T.ID_SONG WHERE T.ID_ALBUM = AL.ID_ALBUM) AS PLAYS " & _
        "FROM TBL_ALBUM AL" & AB_where & " ORDER BY AL.ID_ALBUM " & _
        "OFFSET " & AB_offset & " ROWS FETCH NEXT " & AB_PER_PAGE & " ROWS ONLY", AB_params)
End If

' Opciones de canciones para el tracklist
AB_songOpts = ""
Set AB_sr = DbRs("SELECT S.ID_SONG, S.SONG_NAME, " & _
    "(SELECT TOP 1 LTRIM(RTRIM(A.ARTIST_NAME + ' ' + ISNULL(A.ARTIST_LASTNAME, ''))) FROM TBL_PLAYER P " & _
    "INNER JOIN TBL_ARTIST A ON A.ID_ARTIST = P.ID_ARTIST WHERE P.ID_SONG = S.ID_SONG) AS ARTIST_NAME " & _
    "FROM TBL_SONG S ORDER BY S.SONG_NAME", Null)
If Not (AB_sr Is Nothing) Then
    If AB_sr.State = AD_STATE_OPEN Then
        Do While Not AB_sr.EOF
            AB_songOpts = AB_songOpts & "<option value=""" & AB_sr("ID_SONG") & """" & _
                SelIf(InIdList(AB_songsCsv, AB_sr("ID_SONG"))) & ">" & _
                H(AB_sr("SONG_NAME")) & " &mdash; " & H(Nz(AB_sr("ARTIST_NAME"), "sin artista")) & "</option>"
            AB_sr.MoveNext
        Loop
        AB_sr.Close
    End If
End If
%>
<!--#include file="../includes/header.asp"-->

<% If AB_action = "new" Or AB_action = "edit" Then %>

    <div class="crumbs"><a href="<%=APP_ROOT%>/admin/index.asp">Administracion</a><span>/</span><a href="<%=APP_ROOT%>/admin/albums.asp">Albumes</a><span>/</span><% If AB_id > 0 Then %>Editar<% Else %>Nuevo<% End If %></div>

    <section class="hero">
        <h1><% If AB_id > 0 Then %>Editar album<% Else %>Nuevo album<% End If %></h1>
        <p class="hero-sub">Define los datos del album y selecciona las canciones que forman su tracklist.</p>
    </section>

    <% If Len(AB_err) > 0 Then %>
    <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(AB_err)%></span></div>
    <% End If %>

    <div class="card">
        <form method="post" action="<%=APP_ROOT%>/admin/albums.asp">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="<%=AB_id%>">

            <div class="form-grid">
                <div class="field">
                    <label for="title_album">Titulo del album *</label>
                    <input class="input" type="text" id="title_album" name="title_album" value="<%=H(AB_title)%>" maxlength="50" required autofocus>
                </div>
                <div class="field">
                    <label for="release_year">Ano de lanzamiento</label>
                    <input class="input" type="number" id="release_year" name="release_year" value="<%=H(AB_year)%>" min="1900" max="2100">
                </div>
                <div class="field">
                    <label for="album_image">Portada</label>
                    <select class="select" id="album_image" name="album_image">
                        <%=OptionsFromList(AB_files, AB_image)%>
                    </select>
                    <span class="hint">Archivos de <code>albumImages/</code>.</span>
                </div>
                <div class="field">
                    <label>Vista previa</label>
                    <img src="<%=H(ImgUrl(AB_image, "assets/img/cover-default.png"))%>" alt="Vista previa"
                         style="width:104px;height:104px;border-radius:12px;object-fit:cover;border:2px solid var(--border)">
                </div>
                <div class="field span-2">
                    <label for="songs">Canciones del album (Ctrl + clic para varias)</label>
                    <select class="select" id="songs" name="songs" multiple size="10">
                        <%=AB_songOpts%>
                    </select>
                    <span class="hint">Se guarda en TBL_TRACKLIST.</span>
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">Guardar album</button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/admin/albums.asp">Cancelar</a>
            </div>
        </form>
    </div>

<% Else %>

    <section class="hero">
        <h1>Gestion de albumes</h1>
        <p class="hero-sub">Administra los albumes y su tracklist. Total: <b><%=H(AB_total)%></b>.</p>
        <div class="hero-actions">
            <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/admin/albums.asp?action=new">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
                Nuevo album
            </a>
        </div>
    </section>

    <div class="toolbar">
        <form method="get" action="<%=APP_ROOT%>/admin/albums.asp">
            <div class="search-box" style="margin-left:0;min-width:260px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" value="<%=H(AB_q)%>" placeholder="Buscar album..." aria-label="Buscar album">
            </div>
        </form>
    </div>

    <div class="table-wrap">
        <table class="tbl">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Album</th>
                    <th>Ano</th>
                    <th class="col-plays">Canciones</th>
                    <th class="col-plays">Reprod.</th>
                    <th class="col-act">Acciones</th>
                </tr>
            </thead>
            <tbody>
            <%
            If AB_list Is Nothing Then
                Response.Write "<tr><td colspan=""6"" class=""muted"">No se pudieron cargar los albumes.</td></tr>"
            ElseIf AB_list.State <> AD_STATE_OPEN Then
                Response.Write "<tr><td colspan=""6"" class=""muted"">No se pudieron cargar los albumes.</td></tr>"
            ElseIf AB_list.EOF Then
                Response.Write "<tr><td colspan=""6"" class=""muted"">No hay albumes que mostrar.</td></tr>"
            Else
                Do While Not AB_list.EOF
            %>
            <tr class="data-row">
                <td class="col-num"><%=AB_list("ID_ALBUM")%></td>
                <td>
                    <div class="song-cell">
                        <img class="song-cover" src="<%=H(ImgUrl(AB_list("ALBUM_IMAGE_PATH"), "assets/img/cover-default.png"))%>" alt="" loading="lazy">
                        <div class="song-meta">
                            <div class="song-title"><%=H(AB_list("TITLE_ALBUM"))%></div>
                            <div class="song-artist">ID <%=AB_list("ID_ALBUM")%></div>
                        </div>
                    </div>
                </td>
                <td class="muted"><%=H(Nz(AB_list("RELEASE_YEAR"), "-"))%></td>
                <td class="col-plays"><%=H(Nz(AB_list("TRACKS"), 0))%></td>
                <td class="col-plays"><%=H(Nz(AB_list("PLAYS"), 0))%></td>
                <td class="col-act">
                    <div class="actions-cell">
                        <a class="btn-icon" href="<%=APP_ROOT%>/album_detail.asp?id=<%=AB_list("ID_ALBUM")%>" title="Ver en el catalogo"><%=IcoEye()%></a>
                        <a class="btn-icon" href="<%=APP_ROOT%>/admin/albums.asp?action=edit&id=<%=AB_list("ID_ALBUM")%>" title="Editar"><%=IcoEdit()%></a>
                        <form action="<%=APP_ROOT%>/admin/albums.asp" method="post" style="display:inline"
                              onsubmit="return confirm('Eliminar el album y su tracklist?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%=AB_list("ID_ALBUM")%>">
                            <button class="btn-icon danger" type="submit" title="Eliminar"><%=IcoTrash()%></button>
                        </form>
                    </div>
                </td>
            </tr>
            <%
                    AB_list.MoveNext
                Loop
                AB_list.Close
            End If
            %>
            </tbody>
        </table>
    </div>

    <% RenderPager AB_baseUrl, AB_page, AB_pages %>

<% End If %>

<!--#include file="../includes/footer.asp"-->
