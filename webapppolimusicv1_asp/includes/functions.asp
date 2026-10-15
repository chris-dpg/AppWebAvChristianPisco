<%
' =====================================================================
'  PoliMusic - functions.asp
'  Utilidades generales de presentacion y validacion
' =====================================================================

' ---- Salida segura --------------------------------------------------
Function H(v)
    If IsNull(v) Then
        H = ""
    Else
        H = Server.HTMLEncode(CStr(v))
    End If
End Function

' ---- Valor con sustituto --------------------------------------------
' Equivalente al IIf de VB (VBScript no lo incluye).
Function IIf(cond, a, b)
    If cond Then
        IIf = a
    Else
        IIf = b
    End If
End Function

Function Nz(v, def)
    If IsNull(v) Then
        Nz = def
    ElseIf IsEmpty(v) Then
        Nz = def
    ElseIf VarType(v) = vbString Then
        If Len(Trim(v)) = 0 Then
            Nz = def
        Else
            Nz = v
        End If
    Else
        Nz = v
    End If
End Function

' ---- Entero seguro ---------------------------------------------------
Function CIntOr(v, def)
    If IsNull(v) Or IsEmpty(v) Then
        CIntOr = def
        Exit Function
    End If
    If Len(Trim(CStr(v))) = 0 Then
        CIntOr = def
        Exit Function
    End If
    If Not IsNumeric(v) Then
        CIntOr = def
        Exit Function
    End If
    On Error Resume Next
    CIntOr = CLng(v)
    If Err.Number <> 0 Then
        Err.Clear
        CIntOr = def
    End If
    On Error GoTo 0
End Function

' ---- Fechas ----------------------------------------------------------
Function FmtDate(v)
    If IsNull(v) Or IsEmpty(v) Then
        FmtDate = "-"
    ElseIf Not IsDate(v) Then
        FmtDate = "-"
    Else
        FmtDate = Right("0" & Day(v), 2) & "/" & Right("0" & Month(v), 2) & "/" & Year(v)
    End If
End Function

Function FmtDateInput(v)
    If IsNull(v) Or IsEmpty(v) Then
        FmtDateInput = ""
    ElseIf Not IsDate(v) Then
        FmtDateInput = ""
    Else
        FmtDateInput = Year(v) & "-" & Right("0" & Month(v), 2) & "-" & Right("0" & Day(v), 2)
    End If
End Function

' Convierte "YYYY-MM-DD" (input type=date) al formato inequivoco
' "YYYYMMDD" que SQL Server interpreta siempre igual.
Function DateToSql(s)
    Dim t, d
    DateToSql = Null
    t = Trim(s & "")
    If Len(t) = 0 Then Exit Function
    If Not IsDate(t) Then Exit Function
    d = CDate(t)
    DateToSql = Year(d) & Right("0" & Month(d), 2) & Right("0" & Day(d), 2)
End Function

Function NullIfBlank(s)
    If IsNull(s) Then
        NullIfBlank = Null
    ElseIf Len(Trim(s & "")) = 0 Then
        NullIfBlank = Null
    Else
        NullIfBlank = Trim(s & "")
    End If
End Function

' ---- Cadenas ---------------------------------------------------------
Function Trunc(s, n)
    Dim t
    t = Nz(s, "")
    If Len(t) > n Then
        Trunc = Left(t, n - 1) & "..."
    Else
        Trunc = t
    End If
End Function

Function Initials(s)
    Dim t, parts, i, out
    t = Trim(Nz(s, "?"))
    If Len(t) = 0 Then t = "?"
    parts = Split(t, " ")
    out = ""
    For i = 0 To UBound(parts)
        If Len(Trim(parts(i))) > 0 And Len(out) < 2 Then
            out = out & UCase(Left(Trim(parts(i)), 1))
        End If
    Next
    If Len(out) = 0 Then out = "?"
    Initials = out
End Function

Function Pluralize(n, singular, plural)
    If CLng(n) = 1 Then
        Pluralize = n & " " & singular
    Else
        Pluralize = n & " " & plural
    End If
End Function

' ---- Peticion --------------------------------------------------------
Function IsPost()
    IsPost = (UCase(Request.ServerVariables("REQUEST_METHOD")) = "POST")
End Function

Function QStr(name)
    QStr = Trim(Request.QueryString(name) & "")
End Function

Function FStr(name)
    FStr = Trim(Request.Form(name) & "")
End Function

Function FInt(name, def)
    FInt = CIntOr(Request.Form(name), def)
End Function

Function QInt(name, def)
    QInt = CIntOr(Request.QueryString(name), def)
End Function

' ---- Recursos multimedia --------------------------------------------
' Convierte las rutas almacenadas en la base de datos
' (por ejemplo "~/songFiles/tema.mp3") en una URL valida.
Function MediaUrl(p)
    Dim s
    s = ""
    If IsNull(p) Then
        MediaUrl = ""
        Exit Function
    End If
    s = Trim(CStr(p))
    If Len(s) = 0 Then
        MediaUrl = ""
        Exit Function
    End If
    s = Replace(s, "\", "/")
    If Left(s, 2) = "~/" Then
        s = APP_ROOT & "/" & Mid(s, 3)
    ElseIf Left(s, 1) = "~" Then
        s = APP_ROOT & "/" & Mid(s, 2)
    ElseIf Left(s, 1) <> "/" And InStr(s, "://") = 0 Then
        s = APP_ROOT & "/" & s
    End If
    MediaUrl = s
End Function

Function MediaExists(p)
    Dim fso, phys
    MediaExists = False
    If IsNull(p) Then Exit Function
    If Len(Trim(CStr(p))) = 0 Then Exit Function
    On Error Resume Next
    Set fso = Server.CreateObject("Scripting.FileSystemObject")
    phys = Server.MapPath(MediaUrl(p))
    If Err.Number = 0 Then
        If fso.FileExists(phys) Then MediaExists = True
    End If
    Err.Clear
    Set fso = Nothing
    On Error GoTo 0
End Function

Function ImgUrl(p, fallbackRel)
    If MediaExists(p) Then
        ImgUrl = MediaUrl(p)
    Else
        ImgUrl = APP_ROOT & "/" & fallbackRel
    End If
End Function

Function AudioUrl(p)
    If MediaExists(p) Then
        AudioUrl = MediaUrl(p)
    Else
        AudioUrl = ""
    End If
End Function

' ---- Listado de ficheros de una carpeta (para los desplegables) -----
' Devuelve una cadena con los nombres separados por "|".
Function ListMediaFiles(relFolder, exts)
    Dim fso, folder, f, out, ext, ok
    out = ""
    On Error Resume Next
    Set fso = Server.CreateObject("Scripting.FileSystemObject")
    If fso.FolderExists(Server.MapPath(APP_ROOT & "/" & relFolder)) Then
        Set folder = fso.GetFolder(Server.MapPath(APP_ROOT & "/" & relFolder))
        For Each f In folder.Files
            ext = LCase(fso.GetExtensionName(f.Name))
            ok = False
            If exts = "" Then
                ok = True
            ElseIf InStr(LCase(exts), "|" & ext & "|") > 0 Then
                ok = True
            End If
            If ok Then
                If Len(out) > 0 Then out = out & "|"
                out = out & f.Name
            End If
        Next
    End If
    Err.Clear
    Set folder = Nothing
    Set fso = Nothing
    On Error GoTo 0
    ListMediaFiles = out
End Function

' ---- Mensajes flash --------------------------------------------------
Sub SetFlash(kind, msg)
    Session("flash_kind") = kind
    Session("flash_msg") = msg
End Sub

Function TakeFlashHtml()
    Dim k, m, cls, ico
    k = Session("flash_kind") & ""
    m = Session("flash_msg") & ""
    Session("flash_kind") = ""
    Session("flash_msg") = ""
    If Len(m) = 0 Then
        TakeFlashHtml = ""
        Exit Function
    End If
    cls = "flash flash-info"
    ico = "i"
    If k = "ok" Then
        cls = "flash flash-ok"
        ico = "&#10003;"
    ElseIf k = "error" Then
        cls = "flash flash-error"
        ico = "!"
    ElseIf k = "warn" Then
        cls = "flash flash-warn"
        ico = "!"
    End If
    TakeFlashHtml = "<div class=""" & cls & """ role=""status""><span class=""flash-ico"">" & ico & "</span><span>" & H(m) & "</span></div>"
End Function

' ---- Redireccion -----------------------------------------------------
Sub RedirectTo(url)
    Response.Redirect url
    Response.End
End Sub

Function UrlEnc(v)
    UrlEnc = Server.URLEncode(CStr(v & ""))
End Function

' ---- Desplegables ----------------------------------------------------
Function OptionsFromList(list, selected)
    Dim arr, i, s, v
    s = ""
    If Len(list & "") > 0 Then
        arr = Split(list, "|")
        For i = 0 To UBound(arr)
            v = Trim(arr(i))
            If Len(v) > 0 Then
                s = s & "<option value=""" & H(v) & """"
                If LCase(v) = LCase(Trim(selected & "")) Then s = s & " selected"
                s = s & ">" & H(v) & "</option>"
            End If
        Next
    End If
    OptionsFromList = s
End Function

Function OptionsFromPairs(codes, labels, selected)
    Dim i, s, arrC, arrL
    s = ""
    arrC = Split(codes, "|")
    arrL = Split(labels, "|")
    For i = 0 To UBound(arrC)
        s = s & "<option value=""" & H(arrC(i)) & """"
        If CStr(Trim(arrC(i))) = CStr(Trim(selected & "")) Then s = s & " selected"
        s = s & ">" & H(arrL(i)) & "</option>"
    Next
    OptionsFromPairs = s
End Function

' ---- Seleccion multiple ----------------------------------------------
' Indica si el id aparece en una lista separada por comas ("1, 3, 7").
Function InIdList(csv, id)
    Dim t
    t = Replace(Replace(csv & "", " ", ""), vbTab, "")
    InIdList = (InStr("," & t & ",", "," & CStr(id) & ",") > 0)
End Function

Function SelIf(cond)
    If cond Then
        SelIf = " selected"
    Else
        SelIf = ""
    End If
End Function

' Datalist HTML con los ficheros disponibles (se usa como sugerencia).
Function DatalistFromList(listId, files, prefix)
    Dim arr, i, s
    s = "<datalist id=""" & listId & """>"
    If Len(files & "") > 0 Then
        arr = Split(files, "|")
        For i = 0 To UBound(arr)
            If Len(Trim(arr(i))) > 0 Then
                s = s & "<option value=""" & H(prefix & Trim(arr(i))) & """></option>"
            End If
        Next
    End If
    s = s & "</datalist>"
    DatalistFromList = s
End Function

' Convierte "1, 3, 7" en un Array de cadenas sin elementos vacios.
Function SplitIds(csv)
    Dim arr, i, out, n
    arr = Split(csv & "", ",")
    n = -1
    ReDim out(UBound(arr))
    For i = 0 To UBound(arr)
        If Len(Trim(arr(i))) > 0 Then
            n = n + 1
            out(n) = Trim(arr(i))
        End If
    Next
    If n < 0 Then
        SplitIds = Array()
    Else
        ReDim Preserve out(n)
        SplitIds = out
    End If
End Function

' ---- Etiquetas de catalogo -------------------------------------------
Function UserTypeLabel(t)
    If CLng(t) = CFG_USER_ADMIN Then
        UserTypeLabel = "Administrador"
    Else
        UserTypeLabel = "Usuario"
    End If
End Function

Function PlaylistTypeLabel(t)
    If CLng(t) = CFG_PLAYLIST_PRIVATE Then
        PlaylistTypeLabel = "Privada"
    Else
        PlaylistTypeLabel = "Publica"
    End If
End Function
%>
