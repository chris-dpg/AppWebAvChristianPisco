<%@ LANGUAGE="VBScript" CODEPAGE="65001" %>
<% CUR_DEPTH = 0 %>
<!--#include file="includes/config.asp"-->
<!--#include file="includes/db.asp"-->
<!--#include file="includes/functions.asp"-->
<!--#include file="includes/auth.asp"-->
<%
' ---------------------------------------------------------------------
'  PoliMusic - diagnostico.asp
'  Comprobacion del entorno: IIS/ASP, ADO, SQL Server y recursos.
'
'  Politica de acceso:
'   - Si la base de datos NO responde, la pagina es publica (para poder
'     diagnosticar antes de poder iniciar sesion).
'   - Si la base de datos responde, solo el administrador puede verla.
' ---------------------------------------------------------------------
Dim DG_dbOk, DG_rows, DG_i

DG_dbOk = DbReady()
If DG_dbOk And Not IsAdmin() Then RequireAdmin

PAGE_TITLE  = "Diagnostico"
PAGE_ACTIVE = ""

' --- Prueba de cada proveedor de conexion --------------------------
Dim DG_provNames, DG_provResults, DG_working, DG_tmpCn, DG_provErrs
DG_provNames = Array("ODBC Driver 18 for SQL Server", "ODBC Driver 17 for SQL Server", _
                     "Microsoft OLE DB Driver for SQL Server", "SQL Server (heredado)")
DG_provResults = Array("", "", "", "")
DG_provErrs = Array("", "", "", "")
DG_working = -1
For DG_i = 0 To DB_PROVIDER_COUNT - 1
    Set DG_tmpCn = TryOpen(DG_i)
    If DG_tmpCn Is Nothing Then
        DG_provResults(DG_i) = "No disponible"
        DG_provErrs(DG_i) = DB_LAST_ERR
    Else
        DG_provResults(DG_i) = "OK"
        If DG_working < 0 Then DG_working = DG_i
        DG_tmpCn.Close
    End If
    Set DG_tmpCn = Nothing
Next

' --- Conteo de tablas ----------------------------------------------
Dim DG_tables, DG_counts, DG_names, DG_k
DG_names = Array("TBL_USER", "TBL_SONG", "TBL_ARTIST", "TBL_ALBUM", "TBL_PLAYLIST", _
                 "TBL_PLAYLIST_SONG", "TBL_TRACKLIST", "TBL_PLAYER", "TBL_CATALOG")
DG_counts = Array(0, 0, 0, 0, 0, 0, 0, 0, 0)
If DG_dbOk Then
    For DG_k = 0 To UBound(DG_names)
        DG_counts(DG_k) = CIntOr(DbScalar("SELECT COUNT(*) FROM " & DG_names(DG_k), Null), -1)
    Next
End If

' --- Recursos en disco ---------------------------------------------
Dim DG_folders, DG_files, DG_f, DG_missing
DG_folders = Array(CFG_DIR_SONGS, CFG_DIR_USERS, CFG_DIR_PLAYLIST, CFG_DIR_ALBUM, CFG_DIR_ARTIST)
DG_files = Array(CFG_DIR_SONGS & "/bensound-adventure.mp3", CFG_DIR_USERS & "/default.jpg", _
                 CFG_DIR_USERS & "/root.png", CFG_DIR_PLAYLIST & "/playlist1.png", _
                 CFG_DIR_ALBUM & "/album1.png", CFG_DIR_ARTIST & "/artist1.jpg", _
                 "assets/css/style.css", "assets/js/app.js")
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Diagnostico &middot; <%=H(APP_NAME)%></title>
<link rel="icon" href="<%=APP_ROOT%>/assets/img/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="<%=APP_ROOT%>/assets/css/style.css">
</head>
<body>
<div class="content" style="max-width:1000px;margin:0 auto;padding:34px 22px 60px">

    <div class="flex" style="justify-content:space-between;margin-bottom:22px">
        <div>
            <h1 style="margin-bottom:4px">Diagnostico de <%=H(APP_NAME)%></h1>
            <p class="muted mb-0">Comprobacion del entorno ASP Clasico + SQL Server.</p>
        </div>
        <div class="flex">
            <% If IsLoggedIn() Then %><a class="btn btn-ghost" href="<%=APP_ROOT%>/home.asp">Volver al inicio</a>
            <% Else %><a class="btn btn-accent" href="<%=APP_ROOT%>/login.asp">Iniciar sesion</a><% End If %>
        </div>
    </div>

    <div class="flash <%=IIf(DG_dbOk, "flash-ok", "flash-error")%>">
        <span class="flash-ico"><%=IIf(DG_dbOk, "&#10003;", "!")%></span>
        <span>
            <% If DG_dbOk Then %>
                Conexion con SQL Server establecida correctamente
                (<%=H(DG_provNames(DG_working))%>).
            <% Else %>
                No se pudo conectar con SQL Server. Revisa el servicio, el login
                <b>usr_polimusic</b> y la base <b>BDD_PoliMusic</b>.
            <% End If %>
        </span>
    </div>

    <div class="section-title"><h2>1. Entorno IIS / ASP</h2></div>
    <div class="table-wrap">
        <table class="tbl">
            <thead><tr><th>Elemento</th><th>Valor</th></tr></thead>
            <tbody>
                <tr class="data-row"><td>Raiz virtual detectada (APP_ROOT)</td><td><code><%=H(APP_ROOT)%></code></td></tr>
                <tr class="data-row"><td>Script actual</td><td><code><%=H(Request.ServerVariables("SCRIPT_NAME"))%></code></td></tr>
                <tr class="data-row"><td>Metodo</td><td><%=H(Request.ServerVariables("REQUEST_METHOD"))%></td></tr>
                <tr class="data-row"><td>Servidor web</td><td><%=H(Request.ServerVariables("SERVER_SOFTWARE"))%></td></tr>
                <tr class="data-row"><td>Ruta fisica de la aplicacion</td><td><code><%=H(Server.MapPath("/"))%></code></td></tr>
                <tr class="data-row"><td>Ruta fisica del script</td><td><code><%=H(Server.MapPath(Request.ServerVariables("SCRIPT_NAME")))%></code></td></tr>
                <tr class="data-row"><td>Session activa</td><td><%=H(IIf(IsLoggedIn(), "Si (usuario: " & CurrentUserName() & ")", "No"))%></td></tr>
                <tr class="data-row"><td>Codificacion de respuesta</td><td><%=H(Response.CodePage)%> / <%=H(Response.CharSet)%></td></tr>
            </tbody>
        </table>
    </div>

    <div class="section-title"><h2>2. Proveedores de datos</h2></div>
    <div class="table-wrap">
        <table class="tbl">
            <thead><tr><th>#</th><th>Proveedor</th><th>Cadena de conexion (sin credenciales)</th><th>Resultado</th></tr></thead>
            <tbody>
                <%
                Dim DG_safe
                For DG_i = 0 To DB_PROVIDER_COUNT - 1
                    DG_safe = BuildConnString(DG_i)
                    DG_safe = Replace(DG_safe, CFG_DB_PASSWORD, "********")
                %>
                <tr class="data-row">
                    <td class="col-num"><%=DG_i%></td>
                    <td><%=H(DG_provNames(DG_i))%></td>
                    <td style="font-size:12px"><code><%=H(DG_safe)%></code></td>
                    <td>
                        <% If DG_provResults(DG_i) = "OK" Then %>
                            <span class="badge badge-ok">OK</span>
                        <% Else %>
                            <span class="badge badge-danger">No disponible</span>
                            <% If Len(DG_provErrs(DG_i)) > 0 Then %>
                            <div class="muted" style="font-size:11.5px;margin-top:5px"><%=H(DG_provErrs(DG_i))%></div>
                            <% End If %>
                        <% End If %>
                    </td>
                </tr>
                <% Next %>
            </tbody>
        </table>
    </div>

    <div class="section-title"><h2>3. Tablas de BDD_PoliMusic</h2></div>
    <div class="table-wrap">
        <table class="tbl">
            <thead><tr><th>Tabla</th><th class="col-plays">Filas</th><th>Estado</th></tr></thead>
            <tbody>
                <%
                For DG_k = 0 To UBound(DG_names)
                %>
                <tr class="data-row">
                    <td><code><%=H(DG_names(DG_k))%></code></td>
                    <td class="col-plays"><%=H(DG_counts(DG_k))%></td>
                    <td>
                        <% If DG_counts(DG_k) >= 0 Then %>
                            <span class="badge badge-ok">Accesible</span>
                        <% Else %>
                            <span class="badge badge-danger">Error de acceso</span>
                        <% End If %>
                    </td>
                </tr>
                <% Next %>
            </tbody>
        </table>
    </div>

    <div class="section-title"><h2>4. Carpetas de recursos</h2></div>
    <div class="table-wrap">
        <table class="tbl">
            <thead><tr><th>Carpeta</th><th>Ruta fisica</th><th>Estado</th></tr></thead>
            <tbody>
                <%
                For DG_f = 0 To UBound(DG_folders)
                %>
                <tr class="data-row">
                    <td><code><%=H(DG_folders(DG_f))%>/</code></td>
                    <td style="font-size:12px"><code><%=H(Server.MapPath(APP_ROOT & "/" & DG_folders(DG_f)))%></code></td>
                    <td>
                        <%
                        Dim DG_ok
                        DG_ok = False
                        On Error Resume Next
                        Dim DG_fso, DG_fold
                        Set DG_fso = Server.CreateObject("Scripting.FileSystemObject")
                        DG_ok = DG_fso.FolderExists(Server.MapPath(APP_ROOT & "/" & DG_folders(DG_f)))
                        Err.Clear
                        Set DG_fso = Nothing
                        On Error GoTo 0
                        %>
                        <% If DG_ok Then %><span class="badge badge-ok">Existe</span>
                        <% Else %><span class="badge badge-danger">No encontrada</span><% End If %>
                    </td>
                </tr>
                <% Next %>
            </tbody>
        </table>
    </div>

    <div class="section-title"><h2>5. Archivos requeridos</h2></div>
    <div class="table-wrap">
        <table class="tbl">
            <thead><tr><th>Archivo</th><th>Estado</th></tr></thead>
            <tbody>
                <%
                For DG_f = 0 To UBound(DG_files)
                %>
                <tr class="data-row">
                    <td><code><%=H(DG_files(DG_f))%></code></td>
                    <td>
                        <% If MediaExists(DG_files(DG_f)) Then %>
                            <span class="badge badge-ok">Presente</span>
                        <% Else %>
                            <span class="badge badge-danger">Falta</span>
                        <% End If %>
                    </td>
                </tr>
                <% Next %>
            </tbody>
        </table>
    </div>

    <div class="section-title"><h2>6. Cuentas de prueba</h2></div>
    <div class="table-wrap">
        <table class="tbl">
            <thead><tr><th>Usuario</th><th>Correo</th><th>Rol</th><th>Playlists</th></tr></thead>
            <tbody>
                <%
                Dim DG_rs
                Set DG_rs = DbRs("SELECT U.USERNAME, U.EMAIL, U.USER_TYPE, " & _
                    "(SELECT COUNT(*) FROM TBL_PLAYLIST P WHERE P.ID_USER = U.ID_USER) AS PL " & _
                    "FROM TBL_USER U ORDER BY U.ID_USER", Null)
                If DG_rs Is Nothing Then
                    Response.Write "<tr><td colspan=""4"" class=""muted"">Sin datos.</td></tr>"
                ElseIf DG_rs.State = AD_STATE_OPEN Then
                    Do While Not DG_rs.EOF
                %>
                <tr class="data-row">
                    <td><b><%=H(DG_rs("USERNAME"))%></b></td>
                    <td class="muted"><%=H(DG_rs("EMAIL"))%></td>
                    <td>
                        <% If CIntOr(DG_rs("USER_TYPE"), 0) = CFG_USER_ADMIN Then %>
                            <span class="badge badge-accent">Administrador</span>
                        <% Else %>
                            <span class="badge badge-muted">Usuario</span>
                        <% End If %>
                    </td>
                    <td><%=H(Nz(DG_rs("PL"), 0))%></td>
                </tr>
                <%
                        DG_rs.MoveNext
                    Loop
                    DG_rs.Close
                End If
                %>
            </tbody>
        </table>
    </div>

    <div class="card" style="margin-top:26px">
        <h3>Como interpretar este diagnostico</h3>
        <ul class="muted" style="font-size:14px;line-height:1.8;margin:0;padding-left:20px">
            <li>Si los 4 proveedores fallan: comprueba que el servicio <b>SQL Server (MSSQLSERVER)</b> este iniciado y que el login <b>usr_polimusic</b> tenga acceso a <b>BDD_PoliMusic</b>.</li>
            <li>Si aparece <i>HTTP 500.19</i> al abrir la aplicacion, elimina cualquier <code>web.config</code> con secciones bloqueadas o habilita ASP desde <i>Activar o desactivar caracteristicas de Windows &gt; IIS &gt; Desarrollo de aplicaciones &gt; ASP</i>.</li>
            <li>Si aparece <i>HTTP 404.3</i> al pedir un <code>.asp</code>, la caracteristica <b>ASP</b> de IIS no esta instalada.</li>
            <li>Los archivos marcados como <i>Falta</i> provocaran que el reproductor muestre un aviso en lugar de la cancion.</li>
        </ul>
    </div>

    <p class="muted center" style="margin-top:26px;font-size:12.5px">
        <%=H(APP_NAME)%> v<%=H(APP_VERSION)%> &middot; pagina de diagnostico
    </p>
</div>
</body>
</html>
