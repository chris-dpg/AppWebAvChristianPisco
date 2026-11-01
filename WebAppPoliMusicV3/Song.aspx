<%@ Page Title="Canciones" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Song.aspx.cs" Inherits="WebAppPoliMusicV3.Song" %>

<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="<%: ResolveUrl("~/Content/Song.css") %>" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="pm-shell">

        <div class="pm-app">

            <%-- ================= Barra lateral ================= --%>
            <aside class="pm-sidebar">

                <div class="pm-brand">
                    <span class="pm-brand-mark">&#9835;</span>
                    <span class="pm-brand-name">PoliMusic</span>
                </div>

                <nav class="pm-nav">
                    <a class="pm-nav-item pm-is-active" href="Song.aspx">
                        <span class="pm-nav-ico">&#8962;</span>Inicio
                    </a>
                    <a class="pm-nav-item" href="#pm-songs">
                        <span class="pm-nav-ico">&#9906;</span>Buscar
                    </a>
                </nav>

                <div class="pm-library">
                    <div class="pm-library-head">
                        <span>Tu biblioteca</span>
                        <span class="pm-chip"><asp:Label ID="lblLibraryCount" runat="server" Text="0" /></span>
                    </div>
                    <div class="pm-library-list">
                        <asp:Repeater ID="rptLibrary" runat="server">
                            <ItemTemplate>
                                <button type="button" class="pm-lib-row" data-song-id='<%# Eval("ID") %>'>
                                    <span class="pm-lib-thumb">&#9835;</span>
                                    <span class="pm-lib-text">
                                        <span class="pm-lib-name"><%#: Eval("SongName") %></span>
                                        <span class="pm-lib-meta">Canción · <span data-plays-for='<%# Eval("ID") %>'><%# Eval("Plays") %></span> reproducciones</span>
                                    </span>
                                </button>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <div class="pm-sidebar-card">
                    <h3>Tu música, siempre contigo</h3>
                    <button type="button" class="pm-btn-primary" onclick="pmPlayAll();">&#9654; Reproducir todo</button>
                </div>

            </aside>

            <%-- ================= Panel principal ================= --%>
            <main class="pm-main">

                <header class="pm-toolbar">
                    <div class="pm-search">
                        <span class="pm-search-ico">
                            <svg class="pm-ico" viewBox="0 0 24 24" aria-hidden="true">
                                <circle cx="11" cy="11" r="7"></circle>
                                <line x1="16.6" y1="16.6" x2="21" y2="21"></line>
                            </svg>
                        </span>
                        <input id="pmSearch" type="text" placeholder="¿Qué quieres escuchar?" autocomplete="off" />
                    </div>
                    <span class="pm-session">
                        <span class="pm-session-dot"></span>
                        <span id="pmStatus">Listo para reproducir</span>
                    </span>
                </header>

                <section class="pm-hero">
                    <div>
                        <span class="pm-hero-eyebrow">Sesión iniciada</span>
                        <h1><asp:Label ID="lblGreeting" runat="server" Text="Hola" /></h1>
                        <p class="pm-hero-sub">Tu biblioteca está lista. Elige una canción y empieza a sonar.</p>
                    </div>
                    <div class="pm-hero-actions">
                        <button type="button" class="pm-btn-primary" onclick="pmPlayAll();">&#9654; Reproducir todo</button>
                    </div>
                </section>

                <section class="pm-content" id="pm-songs">
                    <div class="pm-section-head">
                        <h2>Canciones</h2>
                        <span><asp:Label ID="lblSongCount" runat="server" Text="0" /> canciones en la biblioteca</span>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" CssClass="pm-alert" Visible="false" />

                    <div class="pm-grid">
                        <asp:Repeater ID="rptSongs" runat="server">
                            <ItemTemplate>
                                <div class="pm-card" role="button" tabindex="0"
                                    data-song-id='<%# Eval("ID") %>'
                                    data-name='<%#: Eval("SongName") %>'
                                    data-src='<%# Eval("SongPath") %>'>
                                    <div class="pm-cover">
                                        <span class="pm-cover-note">&#9835;</span>
                                        <div class="pm-eq"><span></span><span></span><span></span></div>
                                        <button type="button" class="pm-play-btn" data-role="play" aria-label="Reproducir">&#9654;</button>
                                    </div>
                                    <div class="pm-card-title"><%#: Eval("SongName") %></div>
                                    <div class="pm-card-meta"><span data-plays-for='<%# Eval("ID") %>'><%# Eval("Plays") %></span> reproducciones</div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>

                    <asp:Panel ID="pnlEmpty" runat="server" CssClass="pm-empty" Visible="false">
                        <strong>No hay canciones todavía</strong>
                        Cuando se registren canciones en la tabla TBL_SONG aparecerán en esta lista.
                    </asp:Panel>
                </section>

            </main>

        </div>

        <%-- ================= Barra de reproducción ================= --%>
        <footer class="pm-player">

            <div class="pm-player-left">
                <div class="pm-player-thumb">&#9835;</div>
                <div class="pm-player-info">
                    <div class="pm-player-title" id="pmPlayerTitle">Selecciona una canción</div>
                    <div class="pm-player-artist" id="pmPlayerArtist">PoliMusic</div>
                </div>
            </div>

            <div class="pm-player-center">
                <div class="pm-controls">
                    <button type="button" class="pm-ctrl" id="pmBtnPrev" title="Anterior">&#9198;</button>
                    <button type="button" class="pm-ctrl-play" id="pmBtnPlayPause" title="Reproducir">&#9654;</button>
                    <button type="button" class="pm-ctrl" id="pmBtnNext" title="Siguiente">&#9197;</button>
                </div>
                <div class="pm-timeline">
                    <span class="pm-time" id="pmTimeCurrent">0:00</span>
                    <input type="range" class="pm-range" id="pmSeek" min="0" max="100" value="0" step="0.1" aria-label="Progreso" />
                    <span class="pm-time" id="pmTimeTotal">0:00</span>
                </div>
            </div>

            <div class="pm-player-right">
                <span class="pm-volume-ico">
                    <svg class="pm-ico" viewBox="0 0 24 24" aria-hidden="true">
                        <polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon>
                        <path d="M15.5 8.6a4.6 4.6 0 0 1 0 6.8"></path>
                        <path d="M18.6 5.6a8.6 8.6 0 0 1 0 12.8"></path>
                    </svg>
                </span>
                <input type="range" class="pm-range pm-volume-range" id="pmVolume" min="0" max="1" step="0.01" value="0.8" aria-label="Volumen" />
                <span class="pm-plays-badge" id="pmPlayerPlays">0 reproducciones</span>
            </div>

        </footer>

        <audio id="pmAudio" class="pm-audio" preload="metadata"></audio>

    </div>

    <script type="text/javascript">
        (function () {
            "use strict";

            var audio = document.getElementById("pmAudio");
            var playPauseBtn = document.getElementById("pmBtnPlayPause");
            var nextBtn = document.getElementById("pmBtnNext");
            var prevBtn = document.getElementById("pmBtnPrev");
            var seek = document.getElementById("pmSeek");
            var volume = document.getElementById("pmVolume");
            var timeCurrent = document.getElementById("pmTimeCurrent");
            var timeTotal = document.getElementById("pmTimeTotal");
            var playerTitle = document.getElementById("pmPlayerTitle");
            var playerArtist = document.getElementById("pmPlayerArtist");
            var playerPlays = document.getElementById("pmPlayerPlays");
            var statusLabel = document.getElementById("pmStatus");
            var searchInput = document.getElementById("pmSearch");
            var cards = [].slice.call(document.querySelectorAll(".pm-card[data-song-id]"));
            var libRows = [].slice.call(document.querySelectorAll(".pm-lib-row[data-song-id]"));
            var currentIndex = -1;
            var isSeeking = false;
            var playRegistered = true;

            if (!audio || !playPauseBtn) { return; }

            var playlist = cards.map(function (card) {
                var playsNode = card.querySelector("[data-plays-for]");
                return {
                    id: card.getAttribute("data-song-id"),
                    name: card.getAttribute("data-name"),
                    src: card.getAttribute("data-src"),
                    plays: playsNode ? (parseInt(playsNode.textContent, 10) || 0) : 0,
                    el: card
                };
            });

            function setClass(element, name, enabled) {
                if (!element) { return; }
                var classes = (" " + element.className + " ").replace(/\s+/g, " ");
                var has = classes.indexOf(" " + name + " ") !== -1;
                if (enabled && !has) {
                    element.className = (element.className + " " + name).replace(/^\s+/, "");
                } else if (!enabled && has) {
                    element.className = classes.replace(" " + name + " ", " ").replace(/^\s+|\s+$/g, "");
                }
            }

            function formatTime(seconds) {
                if (!isFinite(seconds) || seconds < 0) { return "0:00"; }
                var total = Math.floor(seconds);
                var minutes = Math.floor(total / 60);
                var rest = total % 60;
                return minutes + ":" + (rest < 10 ? "0" + rest : rest);
            }

            function paintRange(input, percent) {
                if (!input) { return; }
                if (percent < 0) { percent = 0; }
                if (percent > 100) { percent = 100; }
                input.style.setProperty("--p", percent + "%");
            }

            function findIndexById(id) {
                for (var i = 0; i < playlist.length; i++) {
                    if (playlist[i].id === id) { return i; }
                }
                return -1;
            }

            function setStatus(text) {
                if (statusLabel) { statusLabel.textContent = text; }
            }

            function highlight() {
                var paused = audio.paused;
                for (var i = 0; i < playlist.length; i++) {
                    var item = playlist[i];
                    var isCurrent = (i === currentIndex);
                    setClass(item.el, "pm-is-playing", isCurrent);
                    var button = item.el.querySelector("[data-role='play']");
                    if (button) {
                        button.innerHTML = (isCurrent && !paused) ? "&#10073;&#10073;" : "&#9654;";
                    }
                }
                for (var j = 0; j < libRows.length; j++) {
                    var row = libRows[j];
                    setClass(row, "pm-is-playing", findIndexById(row.getAttribute("data-song-id")) === currentIndex);
                }
                playPauseBtn.innerHTML = paused ? "&#9654;" : "&#10073;&#10073;";
                playPauseBtn.title = paused ? "Reproducir" : "Pausar";
            }

            function registerPlay(item) {
                if (!window.XMLHttpRequest) { return; }
                var request = new XMLHttpRequest();
                request.open("GET", "SongPlays.ashx?id=" + encodeURIComponent(item.id), true);
                request.onreadystatechange = function () {
                    if (request.readyState !== 4 || request.status !== 200) { return; }
                    var nodes = document.querySelectorAll("[data-plays-for='" + item.id + "']");
                    for (var i = 0; i < nodes.length; i++) {
                        var value = (parseInt(nodes[i].textContent, 10) || 0) + 1;
                        nodes[i].textContent = value;
                        item.plays = value;
                    }
                    if (currentIndex === findIndexById(item.id)) {
                        playerPlays.innerHTML = item.plays + " reproducciones";
                    }
                };
                request.send();
            }

            function playIndex(index) {
                if (index < 0 || index >= playlist.length) { return; }
                var item = playlist[index];
                currentIndex = index;
                audio.src = item.src;
                playerTitle.textContent = item.name;
                playerArtist.textContent = "PoliMusic · Canción";
                playerPlays.innerHTML = item.plays + " reproducciones";
                setStatus("Cargando…");
                var result = audio.play();
                if (result && typeof result.catch === "function") {
                    result.catch(function () { highlight(); });
                }
                playRegistered = false;
                highlight();
            }

            function togglePlay() {
                if (currentIndex === -1) {
                    if (playlist.length > 0) { playIndex(0); }
                    return;
                }
                if (audio.paused) {
                    audio.play();
                } else {
                    audio.pause();
                }
            }

            function playNext() {
                if (playlist.length === 0) { return; }
                playIndex((currentIndex + 1) % playlist.length);
            }

            function playPrevious() {
                if (playlist.length === 0) { return; }
                if (audio.currentTime > 3) {
                    audio.currentTime = 0;
                    return;
                }
                playIndex((currentIndex - 1 + playlist.length) % playlist.length);
            }

            function filterSongs(term) {
                var query = (term || "").toLowerCase().replace(/^\s+|\s+$/g, "");
                for (var i = 0; i < cards.length; i++) {
                    var name = (cards[i].getAttribute("data-name") || "").toLowerCase();
                    cards[i].style.display = (name.indexOf(query) === -1) ? "none" : "";
                }
                for (var j = 0; j < libRows.length; j++) {
                    var libName = (libRows[j].querySelector(".pm-lib-name").textContent || "").toLowerCase();
                    libRows[j].style.display = (libName.indexOf(query) === -1) ? "none" : "";
                }
            }

            playPauseBtn.onclick = togglePlay;
            nextBtn.onclick = playNext;
            prevBtn.onclick = playPrevious;

            for (var c = 0; c < cards.length; c++) {
                (function (index) {
                    var card = cards[index];
                    card.onclick = function (event) {
                        if (event && event.stopPropagation) { event.stopPropagation(); }
                        if (index === currentIndex) { togglePlay(); } else { playIndex(index); }
                    };
                    card.onkeydown = function (event) {
                        if (event.keyCode === 13 || event.keyCode === 32) {
                            event.preventDefault();
                            event.stopPropagation();
                            if (index === currentIndex) { togglePlay(); } else { playIndex(index); }
                        }
                    };
                    var playButton = card.querySelector("[data-role='play']");
                    if (playButton) {
                        playButton.onclick = function (event) {
                            if (event && event.stopPropagation) { event.stopPropagation(); }
                            if (index === currentIndex) { togglePlay(); } else { playIndex(index); }
                        };
                    }
                })(c);
            }

            for (var r = 0; r < libRows.length; r++) {
                (function (row) {
                    row.onclick = function () {
                        var index = findIndexById(row.getAttribute("data-song-id"));
                        if (index === currentIndex) { togglePlay(); } else { playIndex(index); }
                    };
                })(libRows[r]);
            }

            audio.onplay = function () {
                highlight();
                setStatus("Reproduciendo");
            };
            audio.onpause = function () {
                highlight();
                if (currentIndex !== -1) { setStatus("En pausa"); }
            };
            audio.onended = playNext;

            // El contador de reproducciones solo se incrementa cuando el audio
            // realmente empieza, asi una cancion sin archivo no se cuenta.
            audio.onplaying = function () {
                if (playRegistered || currentIndex === -1) { return; }
                playRegistered = true;
                registerPlay(playlist[currentIndex]);
            };

            audio.onerror = function () {
                if (!audio.getAttribute("src")) { return; }
                playerArtist.textContent = "Archivo no disponible";
                setStatus("Archivo no disponible");
                highlight();
            };

            audio.onloadedmetadata = function () {
                timeTotal.textContent = formatTime(audio.duration);
                seek.max = isFinite(audio.duration) ? audio.duration : 100;
            };

            audio.ontimeupdate = function () {
                timeCurrent.textContent = formatTime(audio.currentTime);
                if (isSeeking || !isFinite(audio.duration) || audio.duration === 0) { return; }
                seek.value = audio.currentTime;
                paintRange(seek, (audio.currentTime / audio.duration) * 100);
            };

            seek.oninput = function () {
                isSeeking = true;
                paintRange(seek, (seek.value / (seek.max || 1)) * 100);
                timeCurrent.textContent = formatTime(parseFloat(seek.value));
            };

            seek.onchange = function () {
                audio.currentTime = parseFloat(seek.value) || 0;
                isSeeking = false;
            };

            volume.oninput = function () {
                audio.volume = parseFloat(volume.value);
                paintRange(volume, audio.volume * 100);
            };

            searchInput.oninput = function () { filterSongs(searchInput.value); };
            searchInput.onkeydown = function (event) {
                if (event.keyCode === 13) { event.preventDefault(); }
            };

            document.onkeydown = function (event) {
                var target = event.target || event.srcElement;
                var tag = target && target.tagName ? target.tagName.toLowerCase() : "";
                if (tag === "input" || tag === "textarea") { return; }
                if (event.keyCode === 32) {
                    event.preventDefault();
                    togglePlay();
                }
            };

            window.pmPlayAll = function () {
                if (playlist.length > 0) { playIndex(0); }
            };

            audio.volume = parseFloat(volume.value);
            paintRange(volume, audio.volume * 100);
            paintRange(seek, 0);
            highlight();
        })();
    </script>

</asp:Content>
