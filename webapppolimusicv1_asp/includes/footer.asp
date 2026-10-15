<%
' =====================================================================
'  PoliMusic - footer.asp
'  Cierre del layout + reproductor global + scripts.
' =====================================================================

' Playlists del usuario para el modal "agregar a playlist"
Dim FT_playlists, FT_rs, FT_return
FT_playlists = ""

' URL de retorno para el modal: conserva la cadena de consulta actual.
FT_return = Request.ServerVariables("URL") & ""
If Len(Request.ServerVariables("QUERY_STRING") & "") > 0 Then
    FT_return = FT_return & "?" & Request.ServerVariables("QUERY_STRING")
End If
If IsLoggedIn() Then
    Set FT_rs = DbRs("SELECT ID_PLAYLIST, TITLE FROM TBL_PLAYLIST WHERE ID_USER = ? ORDER BY TITLE", Array(CurrentUserId()))
    If Not (FT_rs Is Nothing) Then
        If FT_rs.State = AD_STATE_OPEN Then
            Do While Not FT_rs.EOF
                FT_playlists = FT_playlists & "<option value=""" & FT_rs("ID_PLAYLIST") & """>" & H(FT_rs("TITLE")) & "</option>"
                FT_rs.MoveNext
            Loop
            FT_rs.Close
        End If
    End If
End If
%>
        </div><!-- /content -->
    </main>
</div><!-- /shell -->

<!-- ===================== Reproductor global ===================== -->
<footer class="playerbar" id="playerBar">
    <div class="np">
        <img class="np-art" id="npArt" src="<%=APP_ROOT%>/assets/img/cover-default.png" alt="">
        <div class="np-meta">
            <div class="np-title" id="npTitle">Ninguna cancion seleccionada</div>
            <div class="np-artist" id="npArtist">Elige una cancion de la lista</div>
        </div>
    </div>

    <div class="player-center">
        <div class="player-controls">
            <button class="pc-btn" id="btnShuffle" type="button" title="Aleatorio" aria-label="Aleatorio">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 3h5v5"/><path d="M4 20 21 3"/><path d="M21 16v5h-5"/><path d="M15 15l6 6"/><path d="M4 4l5 5"/></svg>
            </button>
            <button class="pc-btn" id="btnPrev" type="button" title="Anterior" aria-label="Anterior">
                <svg viewBox="0 0 24 24" fill="currentColor"><path d="M6 5h2v14H6zM20 5v14L9 12z"/></svg>
            </button>
            <button class="pc-main" id="btnPlay" type="button" title="Reproducir" aria-label="Reproducir">
                <svg id="icoPlay" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"/></svg>
                <svg id="icoPause" class="hidden" viewBox="0 0 24 24" fill="currentColor"><path d="M6 5h4v14H6zM14 5h4v14h-4z"/></svg>
            </button>
            <button class="pc-btn" id="btnNext" type="button" title="Siguiente" aria-label="Siguiente">
                <svg viewBox="0 0 24 24" fill="currentColor"><path d="M16 5h2v14h-2zM4 5l11 7-11 7z"/></svg>
            </button>
            <button class="pc-btn" id="btnRepeat" type="button" title="Repetir" aria-label="Repetir">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 2l4 4-4 4"/><path d="M3 12V10a4 4 0 0 1 4-4h14"/><path d="M7 22l-4-4 4-4"/><path d="M21 12v2a4 4 0 0 1-4 4H3"/></svg>
            </button>
        </div>
        <div class="progress-row">
            <span class="time" id="tCur">0:00</span>
            <div class="bar" id="seekBar" role="slider" aria-label="Progreso" tabindex="0">
                <div class="bar-fill" id="seekFill"></div>
                <div class="bar-knob" id="seekKnob"></div>
            </div>
            <span class="time" id="tDur">0:00</span>
        </div>
    </div>

    <div class="player-right">
        <span class="badge badge-muted" id="queueInfo">0 en cola</span>
        <div class="volume-wrap">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 5 6 9H3v6h3l5 4z"/><path d="M16 9a4 4 0 0 1 0 6"/><path d="M19 6.5a8 8 0 0 1 0 11"/></svg>
            <div class="bar" id="volBar" role="slider" aria-label="Volumen" tabindex="0">
                <div class="bar-fill" id="volFill" style="width:80%"></div>
                <div class="bar-knob" id="volKnob" style="left:80%"></div>
            </div>
        </div>
    </div>
</footer>

<audio id="audio" preload="metadata"></audio>

<!-- ===================== Modal: agregar a playlist ===================== -->
<div class="modal-back" id="plModal">
    <div class="modal" role="dialog" aria-modal="true" aria-labelledby="plModalTitle">
        <h3 id="plModalTitle">Agregar a una playlist</h3>
        <p class="modal-sub">Cancion: <b class="accent" id="plSongName">&mdash;</b></p>
        <% If Len(FT_playlists) = 0 Then %>
            <div class="flash flash-warn" style="margin-bottom:16px">
                <span class="flash-ico">!</span>
                <span>No tienes playlists todavia. Crea una primero.</span>
            </div>
            <div class="flex" style="justify-content:flex-end">
                <button class="btn btn-ghost" type="button" data-close-modal>Cancelar</button>
                <a class="btn btn-accent" href="<%=APP_ROOT%>/playlists.asp?action=new">Crear playlist</a>
            </div>
        <% Else %>
            <form action="<%=APP_ROOT%>/playlist_add.asp" method="post">
                <input type="hidden" name="song_id" id="plSongId" value="">
                <input type="hidden" name="return" value="<%=H(FT_return)%>">
                <div class="field" style="margin-bottom:18px">
                    <label for="plSelect">Playlist</label>
                    <select class="select" name="playlist_id" id="plSelect" required>
                        <%=FT_playlists%>
                    </select>
                </div>
                <div class="flex" style="justify-content:flex-end">
                    <button class="btn btn-ghost" type="button" data-close-modal>Cancelar</button>
                    <button class="btn btn-accent" type="submit">Agregar</button>
                </div>
            </form>
        <% End If %>
    </div>
</div>

<div class="toasts" id="toasts"></div>

<script src="<%=APP_ROOT%>/assets/js/app.js"></script>
<script>PM.boot({ root: "<%=APP_ROOT%>" });</script>
</body>
</html>
