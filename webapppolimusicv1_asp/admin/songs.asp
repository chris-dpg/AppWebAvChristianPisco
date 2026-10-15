<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 1 %>
<!--#include file="../includes/config.asp"-->
<!--#include file="../includes/db.asp"-->
<!--#include file="../includes/functions.asp"-->
<!--#include file="../includes/auth.asp"-->
<!--#include file="../includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - admin/songs.asp
'  CRUD de canciones (TBL_SONG) + asignacion a artistas y albumes.
' ---------------------------------------------------------------------
RequireAdmin

PAGE_TITLE  = "Canciones"
PAGE_ACTIVE = "admin"

Const AS_PER_PAGE = 10

Dim AS_action, AS_id, AS_err, AS_list, AS_total, AS_page, AS_pages, AS_q
Dim AS_name, AS_path, AS_plays, AS_artists, AS_albums, AS_files
Dim AS_where, AS_params, AS_offset, AS_baseUrl, AS_rs, AS_i, AS_ids
Dim AS_artistOpts, AS_albumOpts, AS_sort

AS_action = LCase(QStr("action"))
If Len(AS_action) = 0 Then AS_action = "list"
AS_id    = QInt("id", 0)
AS_err   = ""
AS_name  = ""
AS_path  = "~/songFiles/"
AS_plays = 0
AS_artists = ""
AS_albums  = ""
AS_q     = QStr("q")
AS_sort  = LCase(QStr("sort"))
AS_page  = QInt("page", 1)
If AS_page < 1 Then AS_page = 1
AS_files = ListMediaFiles(CFG_DIR_SONGS, "|mp3|wav|ogg|m4a|aac|wma|flac|")

' ---------- Escrituras ----------
If IsPost() Then
    Dim AP_act
    AP_act = LCase(FStr("action"))

    If AP_act = "save" Then
        AS_id      = FInt("id", 0)
        AS_name    = FStr("song_name")
        AS_path    = FStr("song_path")
        AS_plays   = FInt("plays", 0)
        AS_artists = FStr("artists")
        AS_albums  = FStr("albums")

        If Len(AS_name) < 1 Then
            AS_err = "El nombre de la cancion es obligatorio."
        ElseIf Len(AS_name) > 50 Then
            AS_err = "El nombre no puede superar los 50 caracteres."
        ElseIf Len(AS_path) < 1 Then
            AS_err = "Debes indicar la ruta del archivo de audio."
        ElseIf Len(AS_path) > 255 Then
            AS_err = "La ruta no puede superar los 255 caracteres."
        ElseIf AS_plays < 0 Then
            AS_err = "El numero de reproducciones no puede ser negativo."
        End If

        If Len(AS_err) = 0 Then
            Dim AS_dbErr
            AS_dbErr = 0
            On Error Resume Next
            If AS_id > 0 Then
                DbExec "UPDATE TBL_SONG SET SONG_NAME = ?, SONG_PATH = ?, PLAYS = ? WHERE ID_SONG = ?", _
                       Array(AS_name, AS_path, CStr(AS_plays), CStr(AS_id))
            Else
                DbExec "INSERT INTO TBL_SONG (SONG_NAME, SONG_PATH, PLAYS) VALUES (?, ?, ?)", _
                       Array(AS_name, AS_path, CStr(AS_plays))
                AS_id = CIntOr(DbScalar("SELECT CAST(@@IDENTITY AS INT)", Null), 0)
            End If
            AS_dbErr = Err.Number
            Err.Clear
            On Error GoTo 0

            If AS_dbErr <> 0 Or AS_id <= 0 Then
                AS_err = "No se pudo guardar la cancion."
            Else
                ' Reemplazar las relaciones con artistas
                DbExec "DELETE FROM TBL_PLAYER WHERE ID_SONG = ?", Array(CStr(AS_id))
                AS_ids = SplitIds(AS_artists)
                For AS_i = 0 To UBound(AS_ids)
                    DbExec "INSERT INTO TBL_PLAYER (ID_SONG, ID_ARTIST) VALUES (?, ?)", Array(CStr(AS_id), CStr(AS_ids(AS_i)))
                Next
                ' Reemplazar las relaciones con albumes
                DbExec "DELETE FROM TBL_TRACKLIST WHERE ID_SONG = ?", Array(CStr(AS_id))
                AS_ids = SplitIds(AS_albums)
                For AS_i = 0 To UBound(AS_ids)
                    DbExec "INSERT INTO TBL_TRACKLIST (ID_ALBUM, ID_SONG) VALUES (?, ?)", Array(CStr(AS_ids(AS_i)), CStr(AS_id))
                Next

                SetFlash "ok", "Cancion guardada correctamente."
                RedirectTo APP_ROOT & "/admin/songs.asp"
            End If
        End If

    ElseIf AP_act = "delete" Then
        AS_id = FInt("id", 0)
        If CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_SONG WHERE ID_SONG = ?", Array(CStr(AS_id))), 0) = 0 Then
            SetFlash "error", "La cancion indicada no existe."
        Else
            DbExec "DELETE FROM TBL_PLAYER WHERE ID_SONG = ?", Array(CStr(AS_id))
            DbExec "DELETE FROM TBL_TRACKLIST WHERE ID_SONG = ?", Array(CStr(AS_id))
            DbExec "DELETE FROM TBL_PLAYLIST_SONG WHERE ID_SONG = ?", Array(CStr(AS_id))
            DbExec "DELETE FROM TBL_SONG WHERE ID_SONG = ?", Array(CStr(AS_id))
            SetFlash "ok", "Cancion eliminada del catalogo."
        End If
        RedirectTo APP_ROOT & "/admin/songs.asp"
    End If
End If

' ---------- Carga del formulario ----------
If AS_action = "edit" And AS_id > 0 And Len(AS_err) = 0 Then
    Set AS_rs = DbRs("SELECT SONG_NAME, SONG_PATH, PLAYS FROM TBL_SONG WHERE ID_SONG = ?", Array(CStr(AS_id)))
    If AS_rs Is Nothing Then
        AS_err = "No se pudo consultar la cancion."
    ElseIf AS_rs.State <> AD_STATE_OPEN Then
        AS_err = "No se pudo consultar la cancion."
    ElseIf AS_rs.EOF Then
        AS_rs.Close
        RedirectTo APP_ROOT & "/admin/songs.asp?err=" & UrlEnc("La cancion solicitada no existe.")
    Else
        AS_name  = AS_rs("SONG_NAME") & ""
        AS_path  = AS_rs("SONG_PATH") & ""
        AS_plays = CIntOr(AS_rs("PLAYS"), 0)
        AS_rs.Close
        AS_artists = CsvFromQuery("SELECT ID_ARTIST FROM TBL_PLAYER WHERE ID_SONG = ? ORDER BY ID_ARTIST", Array(CStr(AS_id)))
        AS_albums  = CsvFromQuery("SELECT ID_ALBUM FROM TBL_TRACKLIST WHERE ID_SONG = ? ORDER BY ID_ALBUM", Array(CStr(AS_id)))
    End If
End If

If AS_action = "new" Then AS_id = 0

' ---------- Listado ----------
If AS_action <> "new" And AS_action <> "edit" Then
    AS_where = ""
    AS_params = Null
    If Len(AS_q) > 0 Then
        AS_where = " WHERE (Q.SONG_NAME LIKE ? OR Q.ARTIST_NAME LIKE ? OR Q.ALBUM_TITLE LIKE ?)"
        AS_params = Array("%" & AS_q & "%", "%" & AS_q & "%", "%" & AS_q & "%")
    End If
    Select Case AS_sort
        Case "name"  : AS_sort = "name"  : AS_sortSql = "Q.SONG_NAME ASC"
        Case "least" : AS_sort = "least" : AS_sortSql = "Q.PLAYS ASC, Q.SONG_NAME ASC"
        Case Else    : AS_sort = "plays" : AS_sortSql = "Q.PLAYS DESC, Q.SONG_NAME ASC"
    End Select

    AS_total = CIntOr(DbScalar("SELECT COUNT(*) FROM (" & SqlSongs() & ") AS Q" & AS_where, AS_params), 0)
    AS_pages = Int((AS_total + AS_PER_PAGE - 1) / AS_PER_PAGE)
    If AS_pages < 1 Then AS_pages = 1
    If AS_page > AS_pages Then AS_page = AS_pages
    AS_offset = (AS_page - 1) * AS_PER_PAGE
    AS_baseUrl = APP_ROOT & "/admin/songs.asp?q=" & UrlEnc(AS_q) & "&sort=" & UrlEnc(AS_sort)

    Set AS_list = DbRs("SELECT * FROM (" & SqlSongs() & ") AS Q" & AS_where & " ORDER BY " & AS_sortSql & _
        " OFFSET " & AS_offset & " ROWS FETCH NEXT " & AS_PER_PAGE & " ROWS ONLY", AS_params)
End If

' ---------- Opciones de los desplegables multiples ----------
Dim AS_ar, AS_al
AS_artistOpts = ""
Set AS_ar = DbRs("SELECT ID_ARTIST, ARTIST_NAME, ARTIST_LASTNAME FROM TBL_ARTIST ORDER BY ARTIST_NAME, ARTIST_LASTNAME", Null)
If Not (AS_ar Is Nothing) Then
    If AS_ar.State = AD_STATE_OPEN Then
        Do While Not AS_ar.EOF
            AS_artistOpts = AS_artistOpts & "<option value=""" & AS_ar("ID_ARTIST") & """" & _
                SelIf(InIdList(AS_artists, AS_ar("ID_ARTIST"))) & ">" & _
                H(Trim((AS_ar("ARTIST_NAME") & "") & " " & Nz(AS_ar("ARTIST_LASTNAME"), ""))) & "</option>"
            AS_ar.MoveNext
        Loop
        AS_ar.Close
    End If
End If

AS_albumOpts = ""
Set AS_al = DbRs("SELECT ID_ALBUM, TITLE_ALBUM, RELEASE_YEAR FROM TBL_ALBUM ORDER BY TITLE_ALBUM", Null)
If Not (AS_al Is Nothing) Then
    If AS_al.State = AD_STATE_OPEN Then
        Do While Not AS_al.EOF
            AS_albumOpts = AS_albumOpts & "<option value=""" & AS_al("ID_ALBUM") & """" & _
                SelIf(InIdList(AS_albums, AS_al("ID_ALBUM"))) & ">" & _
                H(AS_al("TITLE_ALBUM")) & " (" & H(Nz(AS_al("RELEASE_YEAR"), "-")) & ")</option>"
            AS_al.MoveNext
        Loop
        AS_al.Close
    End If
End If
%>
<!--#include file="../includes/header.asp"-->

<% If AS_action = "new" Or AS_action = "edit" Then %>

    <div class="crumbs"><a href="<%=APP_ROOT%>/admin/index.asp">Administracion</a><span>/</span><a href="<%=APP_ROOT%>/admin/songs.asp">Canciones</a><span>/</span><% If AS_id > 0 Then %>Editar<% Else %>Nueva<% End If %></div>

    <section class="hero">
        <h1><% If AS_id > 0 Then %>Editar cancion<% Else %>Nueva cancion<% End If %></h1>
        <p class="hero-sub">Registra el archivo de audio y asigna la cancion a uno o varios artistas y albumes.</p>
    </section>

    <% If Len(AS_err) > 0 Then %>
    <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(AS_err)%></span></div>
    <% End If %>

    <div class="card">
        <form method="post" action="<%=APP_ROOT%>/admin/songs.asp">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="<%=AS_id%>">

            <div class="form-grid">
                <div class="field">
                    <label for="song_name">Nombre de la cancion *</label>
                    <input class="input" type="text" id="song_name" name="song_name" value="<%=H(AS_name)%>" maxlength="50" required autofocus>
                </div>

                <div class="field">
                    <label for="plays">Reproducciones</label>
                    <input class="input" type="number" id="plays" name="plays" value="<%=H(AS_plays)%>" min="0">
                </div>

                <div class="field span-2">
                    <label for="song_path">Ruta del archivo de audio *</label>
                    <input class="input" type="text" id="song_path" name="song_path" value="<%=H(AS_path)%>" list="audioFiles" maxlength="255" placeholder="~/songFiles/archivo.mp3" required>
                    <%=DatalistFromList("audioFiles", AS_files, "~/songFiles/")%>
                    <span class="hint">
                        Archivos disponibles en <code>songFiles/</code>:
                        <% If Len(AS_files) = 0 Then %>ninguno<% Else %><%=H(Replace(AS_files, "|", ", "))%><% End If %>
                    </span>
                </div>

                <div class="field">
                    <label for="artists">Artistas (Ctrl + clic para varios)</label>
                    <select class="select" id="artists" name="artists" multiple size="7">
                        <%=AS_artistOpts%>
                    </select>
                    <span class="hint">Se guarda en TBL_PLAYER.</span>
                </div>

                <div class="field">
                    <label for="albums">Albumes (Ctrl + clic para varios)</label>
                    <select class="select" id="albums" name="albums" multiple size="7">
                        <%=AS_albumOpts%>
                    </select>
                    <span class="hint">Se guarda en TBL_TRACKLIST.</span>
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">Guardar cancion</button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/admin/songs.asp">Cancelar</a>
            </div>
        </form>
    </div>

<% Else %>

    <section class="hero">
        <h1>Gestion de canciones</h1>
        <p class="hero-sub">Administra el catalogo completo. Total: <b><%=H(AS_total)%></b> canciones.</p>
        <div class="hero-actions">
            <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/admin/songs.asp?action=new">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
                Nueva cancion
            </a>
        </div>
    </section>

    <div class="toolbar">
        <form method="get" action="<%=APP_ROOT%>/admin/songs.asp" class="flex flex-wrap" style="gap:10px">
            <div class="search-box" style="margin-left:0;min-width:260px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" value="<%=H(AS_q)%>" placeholder="Buscar cancion, artista o album..." aria-label="Buscar cancion">
            </div>
            <select class="select" name="sort" style="width:auto" onchange="this.form.submit()">
                <%=OptionsFromPairs("plays|name|least", "Mas reproducidas|Titulo (A-Z)|Menos reproducidas", AS_sort)%>
            </select>
            <button class="btn btn-ghost" type="submit">Buscar</button>
        </form>
    </div>

    <div class="table-wrap">
        <table class="tbl">
            <thead>
                <tr>
                    <th class="col-num">#</th>
                    <th>Cancion</th>
                    <th class="col-album">Album</th>
                    <th class="col-plays">Reprod.</th>
                    <th>Ruta</th>
                    <th class="col-act">Acciones</th>
                </tr>
            </thead>
            <tbody>
            <%
            If AS_list Is Nothing Then
                Response.Write "<tr><td colspan=""6"" class=""muted"">No se pudieron cargar las canciones.</td></tr>"
            ElseIf AS_list.State <> AD_STATE_OPEN Then
                Response.Write "<tr><td colspan=""6"" class=""muted"">No se pudieron cargar las canciones.</td></tr>"
            ElseIf AS_list.EOF Then
                Response.Write "<tr><td colspan=""6"" class=""muted"">No hay canciones que mostrar.</td></tr>"
            Else
                Dim AS_n
                AS_n = AS_offset + 1
                Do While Not AS_list.EOF
            %>
            <tr class="data-row">
                <td class="col-num"><%=AS_n%></td>
                <td>
                    <div class="song-cell">
                        <img class="song-cover" src="<%=H(ImgUrl(AS_list("ALBUM_IMAGE"), "assets/img/cover-default.png"))%>" alt="" loading="lazy">
                        <div class="song-meta">
                            <div class="song-title"><%=H(AS_list("SONG_NAME"))%></div>
                            <div class="song-artist"><%=H(Nz(AS_list("ARTIST_NAME"), "Sin artista asignado"))%></div>
                        </div>
                    </div>
                </td>
                <td class="col-album muted"><%=H(Nz(AS_list("ALBUM_TITLE"), "Sin album"))%></td>
                <td class="col-plays"><%=H(Nz(AS_list("PLAYS"), 0))%></td>
                <td class="muted" style="font-size:12px"><code><%=H(AS_list("SONG_PATH"))%></code></td>
                <td class="col-act">
                    <div class="actions-cell">
                        <a class="btn-icon" href="<%=APP_ROOT%>/admin/songs.asp?action=edit&id=<%=AS_list("ID_SONG")%>" title="Editar"><%=IcoEdit()%></a>
                        <form action="<%=APP_ROOT%>/admin/songs.asp" method="post" style="display:inline"
                              onsubmit="return confirm('Eliminar la cancion y todas sus relaciones?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%=AS_list("ID_SONG")%>">
                            <button class="btn-icon danger" type="submit" title="Eliminar"><%=IcoTrash()%></button>
                        </form>
                    </div>
                </td>
            </tr>
            <%
                    AS_n = AS_n + 1
                    AS_list.MoveNext
                Loop
                AS_list.Close
            End If
            %>
            </tbody>
        </table>
    </div>

    <% RenderPager AS_baseUrl, AS_page, AS_pages %>

<% End If %>

<!--#include file="../includes/footer.asp"-->
