<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<!--#include file="includes/queries.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - playlists.asp
'  El usuario gestiona sus propias playlists (crear, editar, eliminar).
' ---------------------------------------------------------------------
RequireLogin

PAGE_TITLE  = "Mis playlists"
PAGE_ACTIVE = "playlists"

Dim PL_action, PL_id, PL_rs, PL_list, PL_err
Dim PL_title, PL_type, PL_photo, PL_files, PL_own, PL_pid
Dim PL_total, PL_search

PL_action = LCase(QStr("action"))
If Len(PL_action) = 0 Then PL_action = "list"
PL_id     = QInt("id", 0)
PL_err    = ""
PL_title  = ""
PL_type   = CFG_PLAYLIST_PUBLIC
PL_photo  = CFG_DIR_PLAYLIST & "/default.jpg"
PL_files  = ListMediaFiles(CFG_DIR_PLAYLIST, "|jpg|jpeg|png|gif|webp|")
PL_search = QStr("q")

' ---------- Acciones de escritura (solo POST) ----------
If IsPost() Then
    Dim PA_act
    PA_act = LCase(FStr("action"))

    If PA_act = "save" Then
        PL_pid   = FInt("id", 0)
        PL_title = FStr("title")
        PL_type  = FInt("type", CFG_PLAYLIST_PUBLIC)
        PL_photo = FStr("photo")
        If Len(PL_photo) = 0 Then PL_photo = CFG_DIR_PLAYLIST & "/default.jpg"

        If Len(PL_title) < 1 Then
            PL_err = "El titulo de la playlist es obligatorio."
        ElseIf Len(PL_title) > 50 Then
            PL_err = "El titulo no puede superar los 50 caracteres."
        ElseIf PL_pid > 0 Then
            ' Comprobar propiedad
            PL_own = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ? AND ID_USER = ?", Array(CStr(PL_pid), CStr(CurrentUserId()))), 0)
            If PL_own = 0 Then
                PL_err = "No puedes modificar una playlist que no es tuya."
            Else
                DbExec "UPDATE TBL_PLAYLIST SET TITLE = ?, TYPE = ?, PHOTO = ? WHERE ID_PLAYLIST = ? AND ID_USER = ?", _
                       Array(PL_title, CStr(PL_type), PL_photo, CStr(PL_pid), CStr(CurrentUserId()))
                SetFlash "ok", "Playlist actualizada correctamente."
                RedirectTo APP_ROOT & "/playlists.asp"
            End If
        Else
            DbExec "INSERT INTO TBL_PLAYLIST (ID_USER, TITLE, CREATION_DATE, TYPE, PHOTO) VALUES (?, ?, GETDATE(), ?, ?)", _
                   Array(CStr(CurrentUserId()), PL_title, CStr(PL_type), PL_photo)
            SetFlash "ok", "Playlist creada correctamente."
            RedirectTo APP_ROOT & "/playlists.asp"
        End If

    ElseIf PA_act = "delete" Then
        PL_pid = FInt("id", 0)
        PL_own = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ? AND ID_USER = ?", Array(CStr(PL_pid), CStr(CurrentUserId()))), 0)
        If PL_own = 0 Then
            SetFlash "error", "No puedes eliminar una playlist que no es tuya."
        Else
            DbExec "DELETE FROM TBL_PLAYLIST_SONG WHERE ID_PLAYLIST = ?", Array(CStr(PL_pid))
            DbExec "DELETE FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ? AND ID_USER = ?", Array(CStr(PL_pid), CStr(CurrentUserId()))
            SetFlash "ok", "Playlist eliminada."
        End If
        RedirectTo APP_ROOT & "/playlists.asp"
    End If
End If

' ---------- Carga del formulario de edicion ----------
If PL_action = "edit" And PL_id > 0 Then
    Set PL_rs = DbRs("SELECT ID_PLAYLIST, TITLE, TYPE, PHOTO FROM TBL_PLAYLIST WHERE ID_PLAYLIST = ? AND ID_USER = ?", Array(CStr(PL_id), CStr(CurrentUserId())))
    If PL_rs Is Nothing Then
        PL_err = "No se pudo consultar la playlist."
    ElseIf PL_rs.State <> AD_STATE_OPEN Then
        PL_err = "No se pudo consultar la playlist."
    ElseIf PL_rs.EOF Then
        PL_rs.Close
        RedirectTo APP_ROOT & "/playlists.asp?err=" & UrlEnc("La playlist solicitada no existe o no te pertenece.")
    Else
        PL_title = PL_rs("TITLE") & ""
        PL_type  = CIntOr(PL_rs("TYPE"), CFG_PLAYLIST_PUBLIC)
        PL_photo = Nz(PL_rs("PHOTO"), CFG_DIR_PLAYLIST & "/default.jpg")
        PL_rs.Close
    End If
End If

If PL_action = "new" Then PL_id = 0

' ---------- Listado ----------
If PL_action <> "new" And PL_action <> "edit" Then
    Dim PL_where, PL_params
    PL_where = " WHERE P.ID_USER = ?"
    PL_params = Array(CStr(CurrentUserId()))
    If Len(PL_search) > 0 Then
        PL_where = PL_where & " AND P.TITLE LIKE ?"
        PL_params = Array(CStr(CurrentUserId()), "%" & PL_search & "%")
    End If
    PL_total = CIntOr(DbScalar("SELECT COUNT(*) FROM TBL_PLAYLIST P" & PL_where, PL_params), 0)
    Set PL_list = DbRs("SELECT P.ID_PLAYLIST, P.TITLE, P.TYPE, P.PHOTO, P.CREATION_DATE, " & _
        "(SELECT COUNT(*) FROM TBL_PLAYLIST_SONG PS WHERE PS.ID_PLAYLIST = P.ID_PLAYLIST) AS TRACKS " & _
        "FROM TBL_PLAYLIST P" & PL_where & " ORDER BY P.CREATION_DATE DESC, P.ID_PLAYLIST DESC", PL_params)
End If
%>
<!--#include file="includes/header.asp"-->

<% If PL_action = "new" Or PL_action = "edit" Then %>
    <div class="crumbs"><a href="<%=APP_ROOT%>/playlists.asp">Mis playlists</a><span>/</span><% If PL_id > 0 Then %>Editar<% Else %>Nueva<% End If %></div>

    <section class="hero">
        <h1><% If PL_id > 0 Then %>Editar playlist<% Else %>Nueva playlist<% End If %></h1>
        <p class="hero-sub">Ponle un titulo, elige la portada y decide si sera publica o privada.</p>
    </section>

    <% If Len(PL_err) > 0 Then %>
    <div class="flash flash-error"><span class="flash-ico">!</span><span><%=H(PL_err)%></span></div>
    <% End If %>

    <div class="card">
        <form method="post" action="<%=APP_ROOT%>/playlists.asp">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="<%=PL_id%>">

            <div class="form-grid">
                <div class="field span-2">
                    <label for="title">Titulo *</label>
                    <input class="input" type="text" id="title" name="title" value="<%=H(PL_title)%>" maxlength="50" placeholder="ej. Mis favoritas del 2026" required autofocus>
                </div>

                <div class="field">
                    <label for="type">Visibilidad</label>
                    <select class="select" id="type" name="type">
                        <%=OptionsFromPairs("0|1", "Publica|Privada", CStr(PL_type))%>
                    </select>
                    <span class="hint">Las playlists publicas pueden ser vistas por otros usuarios.</span>
                </div>

                <div class="field">
                    <label for="photo">Portada</label>
                    <select class="select" id="photo" name="photo">
                        <%=OptionsFromList(PL_files, PL_photo)%>
                    </select>
                </div>
            </div>

            <div class="form-actions">
                <button class="btn btn-accent" type="submit">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 6 9 17l-5-5"/></svg>
                    Guardar
                </button>
                <a class="btn btn-ghost" href="<%=APP_ROOT%>/playlists.asp">Cancelar</a>
            </div>
        </form>
    </div>

<% Else %>

    <section class="hero">
        <h1>Mis playlists</h1>
        <p class="hero-sub">Crea, consulta, modifica y elimina tus propias playlists. Tienes <b><%=H(PL_total)%></b> en total.</p>
        <div class="hero-actions">
            <a class="btn btn-accent btn-lg" href="<%=APP_ROOT%>/playlists.asp?action=new">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>
                Nueva playlist
            </a>
            <a class="btn btn-ghost btn-lg" href="<%=APP_ROOT%>/songs.asp">Buscar canciones</a>
        </div>
    </section>

    <div class="toolbar">
        <form method="get" action="<%=APP_ROOT%>/playlists.asp">
            <div class="search-box" style="margin-left:0;min-width:260px">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" value="<%=H(PL_search)%>" placeholder="Buscar en mis playlists..." aria-label="Buscar playlist">
            </div>
        </form>
    </div>

    <%
    If PL_list Is Nothing Then
        Response.Write "<div class=""empty""><h3>No se pudieron cargar tus playlists.</h3></div>"
    ElseIf PL_list.State <> AD_STATE_OPEN Then
        Response.Write "<div class=""empty""><h3>No se pudieron cargar tus playlists.</h3></div>"
    ElseIf PL_list.EOF Then
    %>
        <div class="empty">
            <div class="empty-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg></div>
            <h3>Sin playlists</h3>
            <p><% If Len(PL_search) > 0 Then %>No hay playlists que coincidan con tu busqueda.<% Else %>Todavia no has creado ninguna playlist.<% End If %></p>
            <a class="btn btn-accent" href="<%=APP_ROOT%>/playlists.asp?action=new">Crear mi primera playlist</a>
        </div>
    <%
    Else
    %>
    <div class="grid grid-4">
    <%
        Do While Not PL_list.EOF
    %>
        <div class="tile">
            <a href="<%=APP_ROOT%>/playlist_detail.asp?id=<%=PL_list("ID_PLAYLIST")%>">
                <div class="tile-art">
                    <img src="<%=H(ImgUrl(PL_list("PHOTO"), "assets/img/cover-default.png"))%>" alt="<%=H(PL_list("TITLE"))%>" loading="lazy">
                    <span class="tile-play"><%=IcoPlay()%></span>
                </div>
            </a>
            <div class="tile-title"><%=H(PL_list("TITLE"))%></div>
            <div class="tile-sub">
                <%=H(Pluralize(PL_list("TRACKS"), "cancion", "canciones"))%> &middot;
                <% If CIntOr(PL_list("TYPE"), 0) = CFG_PLAYLIST_PRIVATE Then %>
                    <span class="badge badge-muted">Privada</span>
                <% Else %>
                    <span class="badge badge-ok">Publica</span>
                <% End If %>
            </div>
            <div class="tile-sub" style="margin-top:3px">Creada el <%=H(FmtDate(PL_list("CREATION_DATE")))%></div>
            <div class="flex" style="margin-top:11px;gap:7px">
                <a class="btn btn-ghost btn-sm" href="<%=APP_ROOT%>/playlist_detail.asp?id=<%=PL_list("ID_PLAYLIST")%>">Abrir</a>
                <a class="btn-icon" href="<%=APP_ROOT%>/playlists.asp?action=edit&id=<%=PL_list("ID_PLAYLIST")%>" title="Editar"><%=IcoEdit()%></a>
                <form action="<%=APP_ROOT%>/playlists.asp" method="post" style="display:inline"
                      onsubmit="return confirm('Eliminar la playlist y todas sus canciones asociadas?');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="<%=PL_list("ID_PLAYLIST")%>">
                    <button class="btn-icon danger" type="submit" title="Eliminar"><%=IcoTrash()%></button>
                </form>
            </div>
        </div>
    <%
            PL_list.MoveNext
        Loop
        PL_list.Close
    %>
    </div>
    <%
    End If
    %>

<% End If %>

<!--#include file="includes/footer.asp"-->
