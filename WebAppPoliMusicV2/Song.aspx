<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Song.aspx.cs" Inherits="WebAppPoliMusicV2.Song" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>PoliMusic - Canciones</title>
    <link href="Styles/Song.css" rel="stylesheet" type="text/css" />
</head>
<body>
    <form id="formSong" runat="server" class="shell">

        <div class="app">

            <!-- ================= Sidebar ================= -->
            <aside class="sidebar">
                <div class="brand">
                    <span class="brand-icon">&#9835;</span>
                    <span class="brand-name">PoliMusic</span>
                </div>

                <nav class="nav">
                    <a class="nav-item is-active" href="Song.aspx"><span class="nav-ico">&#8962;</span>Inicio</a>
                    <a class="nav-item" href="#songs"><span class="nav-ico">&#9906;</span>Buscar</a>
                </nav>

                <div class="library">
                    <div class="library-head">
                        <span>Tu biblioteca</span>
                        <span class="chip"><asp:Label ID="lblLibraryCount" runat="server" Text="0" /></span>
                    </div>
                    <div class="lib-list">
                        <asp:Repeater ID="rptLibrary" runat="server">
                            <ItemTemplate>
                                <button type="button" class="lib-row" data-song-id='<%# Eval("ID") %>'>
                                    <span class="lib-thumb">&#9835;</span>
                                    <span class="lib-text">
                                        <span class="lib-name"><%# Eval("SongName") %></span>
                                        <span class="lib-meta">Canción · <span data-plays-for='<%# Eval("ID") %>'><%# Eval("Plays") %></span> reproducciones</span>
                                    </span>
                                </button>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <div class="sidebar-card">
                    <h3>Tu música, siempre contigo</h3>
                    <p>Reproduce toda la biblioteca de <strong>TBL_SONG</strong> con un solo clic.</p>
                    <button type="button" class="btn-primary" onclick="playAll();">&#9654; Reproducir todo</button>
                    <a class="btn-ghost" href="Logout.aspx">&#9099; Cerrar sesión</a>
                </div>
            </aside>

            <!-- ================= Main ================= -->
            <main class="main">

                <header class="topbar">
                    <div class="search">
                        <span class="search-ico">&#9906;</span>
                        <input id="txtSearch" type="text" placeholder="¿Qué quieres escuchar?" autocomplete="off" />
                    </div>

                    <div class="user-pill" title="Usuario autenticado">
                        <asp:Image ID="imgUserPhoto" runat="server" CssClass="pill-avatar" AlternateText="Usuario" />
                        <asp:Label ID="lblUserName" runat="server" CssClass="user-pill-name" Text="Usuario" />
                        <a class="user-pill-logout" href="Logout.aspx" title="Cerrar sesión">&#9099;</a>
                    </div>
                </header>

                <section class="hero">
                    <div>
                        <span class="hero-eyebrow">Sesión iniciada</span>
                        <h1><asp:Label ID="lblGreeting" runat="server" Text="Hola" /></h1>
                        <p class="hero-sub">Tu biblioteca está lista. Elige una canción y empieza a sonar.</p>
                    </div>
                    <div class="hero-actions">
                        <button type="button" class="btn-primary" onclick="playAll();">&#9654; Reproducir todo</button>
                    </div>
                </section>

                <section class="content" id="songs">
                    <div class="section-head">
                        <h2>Canciones</h2>
                        <span><asp:Label ID="lblSongCount" runat="server" Text="0" /> canciones en la biblioteca</span>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" CssClass="alert" Visible="false" />

                    <div class="grid">
                        <asp:Repeater ID="rptSongs" runat="server">
                            <ItemTemplate>
                                <div class="card" role="button" tabindex="0" data-song-id='<%# Eval("ID") %>' data-name='<%# Eval("SongName") %>' data-src='<%# Eval("SongPath") %>'>
                                    <div class="cover">
                                        <span class="cover-note">&#9835;</span>
                                        <div class="eq"><span></span><span></span><span></span></div>
                                        <button type="button" class="play-btn" data-role="play" aria-label="Reproducir">&#9654;</button>
                                    </div>
                                    <div class="card-title"><%# Eval("SongName") %></div>
                                    <div class="card-meta"><span data-plays-for='<%# Eval("ID") %>'><%# Eval("Plays") %></span> reproducciones</div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>

                    <asp:Panel ID="pnlEmpty" runat="server" CssClass="empty" Visible="false">
                        <strong>No hay canciones todavía</strong>
                        Cuando se registren canciones en la tabla TBL_SONG aparecerán en esta lista.
                    </asp:Panel>
                </section>
            </main>
        </div>

        <!-- ================= Player ================= -->
        <footer class="player">
            <div class="player-left">
                <div class="player-thumb">&#9835;</div>
                <div class="player-info">
                    <div class="player-title" id="playerTitle">Selecciona una canción</div>
                    <div class="player-artist" id="playerArtist">PoliMusic</div>
                </div>
            </div>

            <div class="player-center">
                <div class="controls">
                    <button type="button" class="ctrl" id="btnPrev" title="Anterior">&#9198;</button>
                    <button type="button" class="ctrl-play" id="btnPlayPause" title="Reproducir">&#9654;</button>
                    <button type="button" class="ctrl" id="btnNext" title="Siguiente">&#9197;</button>
                </div>
                <div class="timeline">
                    <span class="time" id="timeCurrent">0:00</span>
                    <input type="range" class="range" id="seek" min="0" max="100" value="0" step="0.1" aria-label="Progreso" />
                    <span class="time" id="timeTotal">0:00</span>
                </div>
            </div>

            <div class="player-right">
                <span class="volume-ico">&#128266;</span>
                <input type="range" class="range volume-range" id="volume" min="0" max="1" step="0.01" value="0.8" aria-label="Volumen" />
                <span class="plays-badge" id="playerPlays">0 reproducciones</span>
            </div>
        </footer>

        <audio id="audioPlayer" preload="metadata"></audio>
    </form>

    <script type="text/javascript">
        (function () {
            "use strict";

            var audio = document.getElementById("audioPlayer");
            var playPauseBtn = document.getElementById("btnPlayPause");
            var nextBtn = document.getElementById("btnNext");
            var prevBtn = document.getElementById("btnPrev");
            var seek = document.getElementById("seek");
            var volume = document.getElementById("volume");
            var timeCurrent = document.getElementById("timeCurrent");
            var timeTotal = document.getElementById("timeTotal");
            var playerTitle = document.getElementById("playerTitle");
            var playerArtist = document.getElementById("playerArtist");
            var playerPlays = document.getElementById("playerPlays");
            var searchInput = document.getElementById("txtSearch");
            var cards = [].slice.call(document.querySelectorAll(".card[data-song-id]"));
            var libRows = [].slice.call(document.querySelectorAll(".lib-row[data-song-id]"));
            var currentIndex = -1;
            var isSeeking = false;
            var playRegistered = true;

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

            function highlight() {
                var paused = audio.paused;
                for (var i = 0; i < playlist.length; i++) {
                    var item = playlist[i];
                    var isCurrent = (i === currentIndex);
                    setClass(item.el, "is-playing", isCurrent);
                    var button = item.el.querySelector("[data-role='play']");
                    if (button) {
                        button.innerHTML = (isCurrent && !paused) ? "&#10073;&#10073;" : "&#9654;";
                    }
                }
                for (var j = 0; j < libRows.length; j++) {
                    var row = libRows[j];
                    setClass(row, "is-playing", findIndexById(row.getAttribute("data-song-id")) === currentIndex);
                }
                playPauseBtn.innerHTML = paused ? "&#9654;" : "&#10073;&#10073;";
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
                    var libName = (libRows[j].querySelector(".lib-name").textContent || "").toLowerCase();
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

            audio.onplay = highlight;
            audio.onpause = highlight;
            audio.onended = playNext;

            // The play counter is increased only when the audio really starts,
            // so a song with a missing file is not counted as played.
            audio.onplaying = function () {
                if (playRegistered || currentIndex === -1) { return; }
                playRegistered = true;
                registerPlay(playlist[currentIndex]);
            };

            audio.onerror = function () {
                if (!audio.getAttribute("src")) { return; }
                playerArtist.textContent = "Archivo no disponible";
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

            window.playAll = function () {
                if (playlist.length > 0) { playIndex(0); }
            };

            audio.volume = parseFloat(volume.value);
            paintRange(volume, audio.volume * 100);
            paintRange(seek, 0);
            highlight();
        })();
    </script>
</body>
</html>
