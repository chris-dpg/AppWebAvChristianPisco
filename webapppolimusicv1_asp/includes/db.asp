<%
' =====================================================================
'  PoliMusic - db.asp
'  Capa de acceso a datos (ADO sobre SQL Server)
'  Todas las consultas usan parametros (?) para evitar inyeccion SQL.
' =====================================================================

' ---- Constantes ADO ------------------------------------------------
Const AD_CMD_TEXT  = 1
Const AD_PARAM_IN  = 1
Const AD_VARWCHAR  = 202
Const AD_STATE_OPEN = 1

' ---- Proveedores soportados (se prueban en orden) -------------------
' 0: ODBC Driver 18 (cadena indicada por el enunciado)
' 1: ODBC Driver 17
' 2: Microsoft OLE DB Driver for SQL Server
' 3: SQL Server (proveedor heredado)
Const DB_PROVIDER_COUNT = 4

Dim DB_CN
DB_CN = Empty

' Ultimo error producido al abrir una conexion (lo muestra diagnostico.asp).
Dim DB_LAST_ERR
DB_LAST_ERR = ""

' ---------------------------------------------------------------------
Function BuildConnString(provIdx)
    Dim s
    Select Case provIdx
        Case 0
            s = "Driver={ODBC Driver 18 for SQL Server};Server=" & CFG_DB_SERVER & _
                ";Database=" & CFG_DB_NAME & ";UID=" & CFG_DB_USER & ";PWD=" & CFG_DB_PASSWORD & _
                ";Encrypt=yes;TrustServerCertificate=yes;"
        Case 1
            s = "Driver={ODBC Driver 17 for SQL Server};Server=" & CFG_DB_SERVER & _
                ";Database=" & CFG_DB_NAME & ";UID=" & CFG_DB_USER & ";PWD=" & CFG_DB_PASSWORD & _
                ";Encrypt=yes;TrustServerCertificate=yes;"
        Case 2
            s = "Provider=MSOLEDBSQL;Server=" & CFG_DB_SERVER & _
                ";Database=" & CFG_DB_NAME & ";UID=" & CFG_DB_USER & ";PWD=" & CFG_DB_PASSWORD & _
                ";Encrypt=Optional;TrustServerCertificate=yes;"
        Case Else
            s = "Provider=SQLOLEDB;Data Source=" & CFG_DB_SERVER & _
                ";Initial Catalog=" & CFG_DB_NAME & ";User ID=" & CFG_DB_USER & _
                ";Password=" & CFG_DB_PASSWORD & ";"
    End Select
    BuildConnString = s
End Function

' ---------------------------------------------------------------------
Function TryOpen(provIdx)
    Dim c
    DB_LAST_ERR = ""
    On Error Resume Next
    Set c = Server.CreateObject("ADODB.Connection")
    If Err.Number = 0 Then
        c.ConnectionTimeout = 15
        c.CommandTimeout = 60
        c.Open BuildConnString(provIdx)
    End If
    If Err.Number <> 0 Then
        DB_LAST_ERR = Err.Description & " [0x" & Hex(Err.Number) & "]"
        Err.Clear
        Set c = Nothing
    End If
    On Error GoTo 0
    Set TryOpen = c
End Function

' ---------------------------------------------------------------------
' Devuelve una conexion abierta (se reutiliza durante la peticion).
Function Conn()
    Dim c, idx, cached
    If IsObject(DB_CN) Then
        If Not (DB_CN Is Nothing) Then
            If DB_CN.State = AD_STATE_OPEN Then
                Set Conn = DB_CN
                Exit Function
            End If
        End If
    End If

    cached = -1
    If Not IsEmpty(Application("DB_PROVIDER_IDX")) Then cached = CInt(Application("DB_PROVIDER_IDX"))

    If cached >= 0 Then
        Set c = TryOpen(cached)
        If IsObject(c) Then
            If Not (c Is Nothing) Then
                Set DB_CN = c
                Set Conn = DB_CN
                Exit Function
            End If
        End If
    End If

    For idx = 0 To DB_PROVIDER_COUNT - 1
        Set c = TryOpen(idx)
        If IsObject(c) Then
            If Not (c Is Nothing) Then
                Application.Lock
                Application("DB_PROVIDER_IDX") = idx
                Application.UnLock
                Set DB_CN = c
                Set Conn = DB_CN
                Exit Function
            End If
        End If
    Next

    Set DB_CN = Nothing
    Set Conn = Nothing
End Function

' ---------------------------------------------------------------------
Function DbReady()
    Dim c
    On Error Resume Next
    Set c = Conn()
    If Err.Number <> 0 Then
        Err.Clear
        DbReady = False
    ElseIf Not IsObject(c) Then
        DbReady = False
    ElseIf c Is Nothing Then
        DbReady = False
    Else
        DbReady = True
    End If
    On Error GoTo 0
End Function

' ---------------------------------------------------------------------
Function NewDbCommand(sqlText, arrParams)
    Dim cmd, i, p
    Set cmd = Server.CreateObject("ADODB.Command")
    Set cmd.ActiveConnection = Conn()
    cmd.CommandType = AD_CMD_TEXT
    cmd.CommandText = sqlText
    If IsArray(arrParams) Then
        For i = 0 To UBound(arrParams)
            Set p = cmd.CreateParameter("p" & i, AD_VARWCHAR, AD_PARAM_IN, 4000)
            p.Value = arrParams(i)
            cmd.Parameters.Append p
        Next
    End If
    Set NewDbCommand = cmd
End Function

' ---------------------------------------------------------------------
' Devuelve un Recordset. Si la consulta falla o no devuelve filas, el
' Recordset sera Nothing o estara cerrado (State <> 1); las paginas ya
' contemplan ambos casos y muestran un mensaje controlado.
Function DbRs(sqlText, arrParams)
    Dim cmd, rs
    Set rs = Nothing
    On Error Resume Next
    Set cmd = NewDbCommand(sqlText, arrParams)
    If Err.Number = 0 Then
        Set rs = cmd.Execute
    End If
    If Err.Number <> 0 Then
        Err.Clear
        Set rs = Nothing
    End If
    On Error GoTo 0
    Set DbRs = rs
End Function

' ---------------------------------------------------------------------
Function DbExec(sqlText, arrParams)
    Dim cmd, n
    n = 0
    On Error Resume Next
    Set cmd = NewDbCommand(sqlText, arrParams)
    If Err.Number = 0 Then
        cmd.Execute n
    End If
    If Err.Number <> 0 Then
        Err.Clear
        n = -1
    End If
    On Error GoTo 0
    DbExec = n
End Function

' ---------------------------------------------------------------------
' Ejecuta un INSERT y devuelve la clave generada (@@IDENTITY).
Function DbInsert(sqlText, arrParams)
    DbExec sqlText, arrParams
    DbInsert = DbScalar("SELECT CAST(@@IDENTITY AS INT) AS NEW_ID", Null)
End Function

' ---------------------------------------------------------------------
Function DbScalar(sqlText, arrParams)
    Dim rs, v
    v = Null
    Set rs = DbRs(sqlText, arrParams)
    If IsObject(rs) Then
        If Not (rs Is Nothing) Then
            If rs.State = AD_STATE_OPEN Then
                If Not rs.EOF Then
                    If Not IsNull(rs(0).Value) Then v = rs(0).Value
                End If
                rs.Close
            End If
        End If
    End If
    DbScalar = v
End Function

' ---------------------------------------------------------------------
' Devuelve el SHA-1 (hexadecimal, mayusculas) calculado por SQL Server.
' Se usa CAST a VARCHAR para que coincida con las contrasenas ya
' almacenadas en TBL_USER.
Function DbSha1(plainText)
    Dim v
    If IsNull(plainText) Then
        DbSha1 = ""
        Exit Function
    End If
    v = DbScalar("SELECT CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST(? AS VARCHAR(200))), 2) AS H", Array(CStr(plainText)))
    If IsNull(v) Then
        DbSha1 = ""
    Else
        DbSha1 = UCase(CStr(v))
    End If
End Function

' ---------------------------------------------------------------------
' Compara la contrasena almacenada con la introducida. Acepta tanto
' texto plano (datos heredados) como SHA-1 hexadecimal.
Function DbPasswordMatches(stored, plainText)
    Dim a, b
    DbPasswordMatches = False
    If IsNull(stored) Or IsNull(plainText) Then Exit Function
    a = CStr(stored)
    b = CStr(plainText)
    If Len(b) = 0 Then Exit Function
    If StrComp(a, b, vbBinaryCompare) = 0 Then
        DbPasswordMatches = True
        Exit Function
    End If
    If Len(a) = 40 Then
        If StrComp(UCase(a), DbSha1(b), vbBinaryCompare) = 0 Then DbPasswordMatches = True
    End If
End Function
%>
