<%
' =====================================================================
'  PoliMusic - config.asp
'  Configuracion global de la aplicacion (ASP Clasico / VBScript)
' =====================================================================

' ---- Evitar doble inclusion -----------------------------------------
If IsEmpty(CFG_LOADED) Then
    CFG_LOADED = True

    ' ---- Codificacion -------------------------------------------------
    Response.CodePage = 65001
    Response.CharSet  = "UTF-8"
    Session.CodePage  = 65001

    ' ---- Identidad de la aplicacion -----------------------------------
    APP_NAME    = "PoliMusic"
    APP_TAGLINE = "Tu musica, tu estilo"
    APP_VERSION = "1.0.0"

    ' ---- Credenciales de la base de datos (SQL Server) -----------------
    CFG_DB_SERVER   = "localhost"
    CFG_DB_NAME     = "BDD_PoliMusic"
    CFG_DB_USER     = "usr_polimusic"
    CFG_DB_PASSWORD = "Politecnica1"

    ' ---- Roles --------------------------------------------------------
    CFG_USER_NORMAL = 0     ' TBL_CATALOG -> COD_CATALOG_PARENT=1, COD_CATALOG=0 -> USER
    CFG_USER_ADMIN  = 1     ' TBL_CATALOG -> COD_CATALOG_PARENT=1, COD_CATALOG=1 -> ADMIN

    ' ---- Tipos de playlist --------------------------------------------
    CFG_PLAYLIST_PUBLIC  = 0
    CFG_PLAYLIST_PRIVATE = 1

    ' ---- Carpetas de recursos -----------------------------------------
    CFG_DIR_SONGS    = "songFiles"
    CFG_DIR_USERS    = "userImages"
    CFG_DIR_PLAYLIST = "playlistImages"
    CFG_DIR_ALBUM    = "albumImages"
    CFG_DIR_ARTIST   = "artistImages"

    ' ---- Sesion -------------------------------------------------------
    Session.Timeout = 60

    ' ---- Raiz virtual de la aplicacion --------------------------------
    ' Se detecta automaticamente a partir de la URL del script en curso.
    ' CUR_DEPTH = 0 para paginas en la raiz, 1 para /admin.
    If IsEmpty(CUR_DEPTH) Then CUR_DEPTH = 0
    CUR_DEPTH = CInt(CUR_DEPTH)

    Dim CFG_sn, CFG_pos, CFG_dir
    CFG_sn = Request.ServerVariables("SCRIPT_NAME")
    If Len(CFG_sn & "") = 0 Then CFG_sn = "/"
    CFG_sn = Replace(CFG_sn, "\", "/")

    CFG_pos = InStrRev(CFG_sn, "/")
    If CFG_pos > 0 Then
        CFG_dir = Left(CFG_sn, CFG_pos - 1)
    Else
        CFG_dir = ""
    End If

    If CUR_DEPTH > 0 Then
        CFG_pos = InStrRev(CFG_dir, "/")
        If CFG_pos > 0 Then CFG_dir = Left(CFG_dir, CFG_pos - 1)
    End If

    If CFG_dir = "/" Then CFG_dir = ""
    APP_ROOT = CFG_dir
End If
%>
