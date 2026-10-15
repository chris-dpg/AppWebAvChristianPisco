<%
' =====================================================================
'  PoliMusic - queries.asp
'  Consultas reutilizables y renderizado de la tabla de canciones.
' =====================================================================

' ---------------------------------------------------------------------
' Consulta base de canciones con artista, album y portada resueltos.
' Las paginas pueden anadir WHERE / ORDER BY al final.
Function SqlSongs()
    Dim a, b, c, d, e, f
    a = "(SELECT TOP 1 LTRIM(RTRIM(A.ARTIST_NAME + ' ' + ISNULL(A.ARTIST_LASTNAME, ''))) " & _
        "FROM TBL_PLAYER P INNER JOIN TBL_ARTIST A ON A.ID_ARTIST = P.ID_ARTIST " & _
        "WHERE P.ID_SONG = S.ID_SONG ORDER BY A.ID_ARTIST)"
    b = "(SELECT TOP 1 AL.ID_ALBUM FROM TBL_TRACKLIST T INNER JOIN TBL_ALBUM AL ON AL.ID_ALBUM = T.ID_ALBUM " & _
        "WHERE T.ID_SONG = S.ID_SONG ORDER BY AL.ID_ALBUM)"
    c = "(SELECT TOP 1 AL.TITLE_ALBUM FROM TBL_TRACKLIST T INNER JOIN TBL_ALBUM AL ON AL.ID_ALBUM = T.ID_ALBUM " & _
        "WHERE T.ID_SONG = S.ID_SONG ORDER BY AL.ID_ALBUM)"
    d = "(SELECT TOP 1 AL.ALBUM_IMAGE_PATH FROM TBL_TRACKLIST T INNER JOIN TBL_ALBUM AL ON AL.ID_ALBUM = T.ID_ALBUM " & _
        "WHERE T.ID_SONG = S.ID_SONG ORDER BY AL.ID_ALBUM)"
    e = "(SELECT COUNT(*) FROM TBL_PLAYER P WHERE P.ID_SONG = S.ID_SONG)"
    f = "(SELECT COUNT(*) FROM TBL_PLAYLIST_SONG PS WHERE PS.ID_SONG = S.ID_SONG)"
    SqlSongs = "SELECT S.ID_SONG, S.SONG_NAME, S.SONG_PATH, S.PLAYS, " & _
        a & " AS ARTIST_NAME, " & b & " AS ID_ALBUM, " & c & " AS ALBUM_TITLE, " & _
        d & " AS ALBUM_IMAGE, " & e & " AS ARTIST_COUNT, " & f & " AS PLAYLIST_COUNT " & _
        "FROM TBL_SONG S"
End Function

' ---------------------------------------------------------------------
' Devuelve la primera columna de una consulta como lista "1,2,3".
Function CsvFromQuery(sqlText, arrParams)
    Dim rs, s
    s = ""
    Set rs = DbRs(sqlText, arrParams)
    If Not (rs Is Nothing) Then
        If rs.State = AD_STATE_OPEN Then
            Do While Not rs.EOF
                If Not IsNull(rs(0).Value) Then
                    If Len(s) > 0 Then s = s & ","
                    s = s & CStr(rs(0).Value)
                End If
                rs.MoveNext
            Loop
            rs.Close
        End If
    End If
    CsvFromQuery = s
End Function

' ---------------------------------------------------------------------
' Iconos SVG usados por las tablas.
Function IcoPlay()
    IcoPlay = "<svg viewBox=""0 0 24 24"" fill=""currentColor""><path d=""M8 5v14l11-7z""/></svg>"
End Function

Function IcoPlus()
    IcoPlus = "<svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor"" stroke-width=""2.2"" stroke-linecap=""round""><path d=""M12 5v14M5 12h14""/></svg>"
End Function

Function IcoTrash()
    IcoTrash = "<svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor"" stroke-width=""2"" stroke-linecap=""round"" stroke-linejoin=""round""><path d=""M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6""/><path d=""M10 11v5M14 11v5""/></svg>"
End Function

Function IcoEdit()
    IcoEdit = "<svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor"" stroke-width=""2"" stroke-linecap=""round"" stroke-linejoin=""round""><path d=""M12 20h9""/><path d=""M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z""/></svg>"
End Function

Function IcoEye()
    IcoEye = "<svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor"" stroke-width=""2"" stroke-linecap=""round"" stroke-linejoin=""round""><path d=""M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7z""/><circle cx=""12"" cy=""12"" r=""3""/></svg>"
End Function

Function IcoDisc()
    IcoDisc = "<svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor"" stroke-width=""2"" stroke-linecap=""round"" stroke-linejoin=""round""><circle cx=""12"" cy=""12"" r=""9""/><circle cx=""12"" cy=""12"" r=""2.6""/></svg>"
End Function

' ---------------------------------------------------------------------
' Portada de una cancion: usa la imagen del album si existe.
Function SongCover(songPath, albumImage, songName)
    Dim u
    u = ""
    If MediaExists(albumImage) Then
        u = MediaUrl(albumImage)
    End If
    SongCover = u
End Function

' ---------------------------------------------------------------------
' Dibuja las filas <tr> de una tabla de canciones.
'   rs          : Recordset de SqlSongs()
'   startNum    : numero de la primera fila
'   showAlbum   : mostrar la columna Album
'   showAdd     : mostrar el boton "agregar a playlist"
'   removePid   : si > 0, muestra un boton para quitar de esa playlist
' ---------------------------------------------------------------------
Sub RenderSongRows(rs, startNum, showAlbum, showAdd, removePid)
    Dim n, cover, art, aud, alb, albId, avail, sname, sid
    n = startNum
    Do While Not rs.EOF
        sid   = rs("ID_SONG")
        sname = rs("SONG_NAME") & ""
        art   = Nz(rs("ARTIST_NAME"), "Artista desconocido")
        alb   = Nz(rs("ALBUM_TITLE"), "Sin album")
        albId = rs("ID_ALBUM")
        aud   = AudioUrl(rs("SONG_PATH"))
        avail = (Len(aud) > 0)
        cover = SongCover(rs("SONG_PATH"), rs("ALBUM_IMAGE"), sname)
        If Len(cover) = 0 Then cover = APP_ROOT & "/assets/img/cover-default.png"
        %>
        <tr class="song-row"
            data-id="<%=H(sid)%>"
            data-title="<%=H(sname)%>"
            data-artist="<%=H(art)%>"
            data-album="<%=H(alb)%>"
            data-src="<%=H(aud)%>"
            data-cover="<%=H(cover)%>"
            data-plays="<%=H(Nz(rs("PLAYS"), 0))%>">
            <td class="col-num">
                <button class="row-play js-play" type="button" aria-label="Reproducir <%=H(sname)%>"><%=IcoPlay()%></button>
            </td>
            <td>
                <div class="song-cell">
                    <img class="song-cover" src="<%=H(cover)%>" alt="" loading="lazy">
                    <div class="song-meta">
                        <div class="song-title"><%=H(sname)%></div>
                        <div class="song-artist">
                            <%=H(art)%>
                            <% If Not avail Then %><span class="badge badge-danger" style="margin-left:6px">sin audio</span><% End If %>
                        </div>
                    </div>
                </div>
            </td>
            <% If showAlbum Then %>
            <td class="col-album">
                <% If Not IsNull(albId) Then %>
                    <a class="muted" href="<%=APP_ROOT%>/album_detail.asp?id=<%=H(albId)%>"><%=H(alb)%></a>
                <% Else %>
                    <span class="muted"><%=H(alb)%></span>
                <% End If %>
            </td>
            <% End If %>
            <td class="col-plays"><%=H(Nz(rs("PLAYS"), 0))%></td>
            <td class="col-act">
                <div class="actions-cell">
                    <% If showAdd Then %>
                    <button class="btn-icon js-add" type="button" title="Agregar a una playlist"
                            data-song-id="<%=H(sid)%>" data-song-name="<%=H(sname)%>"><%=IcoPlus()%></button>
                    <% End If %>
                    <% If removePid > 0 Then %>
                    <form action="<%=APP_ROOT%>/playlist_detail.asp" method="post" style="display:inline"
                          onsubmit="return confirm('Quitar la cancion de la playlist?');">
                        <input type="hidden" name="action" value="remove_song">
                        <input type="hidden" name="id" value="<%=removePid%>">
                        <input type="hidden" name="song_id" value="<%=H(sid)%>">
                        <button class="btn-icon danger" type="submit" title="Quitar de la playlist"><%=IcoTrash()%></button>
                    </form>
                    <% End If %>
                </div>
            </td>
        </tr>
        <%
        n = n + 1
        rs.MoveNext
    Loop
End Sub

' ---------------------------------------------------------------------
' Cabecera estandar de una tabla de canciones.
Sub RenderSongTableHead(showAlbum, extraCol)
    %>
    <thead>
        <tr>
            <th class="col-num">#</th>
            <th>Cancion</th>
            <% If showAlbum Then %><th class="col-album">Album</th><% End If %>
            <th class="col-plays">Reprod.</th>
            <th class="col-act"><%=H(extraCol)%></th>
        </tr>
    </thead>
    <%
End Sub

' ---------------------------------------------------------------------
' Barra de paginacion.
Sub RenderPager(baseUrl, page, totalPages)
    Dim i, sep
    If totalPages <= 1 Then Exit Sub
    If InStr(baseUrl, "?") > 0 Then sep = "&" Else sep = "?"
    Response.Write "<nav class=""pager"">"
    If page > 1 Then
        Response.Write "<a href=""" & baseUrl & sep & "page=" & (page - 1) & """>Anterior</a>"
    Else
        Response.Write "<span class=""disabled"">Anterior</span>"
    End If
    For i = 1 To totalPages
        If i = page Then
            Response.Write "<span class=""current"">" & i & "</span>"
        Else
            Response.Write "<a href=""" & baseUrl & sep & "page=" & i & """>" & i & "</a>"
        End If
    Next
    If page < totalPages Then
        Response.Write "<a href=""" & baseUrl & sep & "page=" & (page + 1) & """>Siguiente</a>"
    Else
        Response.Write "<span class=""disabled"">Siguiente</span>"
    End If
    Response.Write "</nav>"
End Sub
%>
