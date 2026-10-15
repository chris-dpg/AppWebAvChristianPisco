/* =====================================================================
   PoliMusic - app.js
   Reproductor de audio global + interacciones de la interfaz.
   Sin dependencias externas.
   ===================================================================== */
(function (window, document) {
    "use strict";

    var PM = {};
    var CFG = { root: "" };

    /* ------------------------- Utilidades ------------------------- */
    function $(sel, ctx) { return (ctx || document).querySelector(sel); }
    function $$(sel, ctx) { return Array.prototype.slice.call((ctx || document).querySelectorAll(sel)); }

    function fmtTime(sec) {
        if (!isFinite(sec) || sec < 0) { sec = 0; }
        var m = Math.floor(sec / 60);
        var s = Math.floor(sec % 60);
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    function toast(msg, kind) {
        var box = $("#toasts");
        if (!box) { return; }
        var el = document.createElement("div");
        el.className = "toast" + (kind ? " " + kind : "");
        el.textContent = msg;
        box.appendChild(el);
        window.setTimeout(function () {
            el.style.transition = "opacity .3s ease, transform .3s ease";
            el.style.opacity = "0";
            el.style.transform = "translateX(24px)";
            window.setTimeout(function () { if (el.parentNode) { el.parentNode.removeChild(el); } }, 320);
        }, 3600);
    }

    /* ------------------------- Estado ------------------------- */
    var queue = [];       // lista de canciones reproducibles
    var index = -1;       // indice actual
    var audio = null;
    var seeking = false;
    var volumeValue = 0.8;
    var shuffle = false;
    var repeat = false;
    var countedFor = null;

    /* ------------------------- Recoleccion de la cola ------------------------- */
    function collectQueue() {
        var rows = $$(".tbl[data-player] tbody tr.song-row");
        queue = rows.map(function (tr) {
            return {
                row: tr,
                id: tr.getAttribute("data-id") || "",
                title: tr.getAttribute("data-title") || "",
                artist: tr.getAttribute("data-artist") || "",
                album: tr.getAttribute("data-album") || "",
                src: tr.getAttribute("data-src") || "",
                cover: tr.getAttribute("data-cover") || "",
                plays: tr.getAttribute("data-plays") || "0"
            };
        });
        var info = $("#queueInfo");
        if (info) {
            info.textContent = queue.filter(function (s) { return !!s.src; }).length + " en cola";
        }
    }

    /* ------------------------- Reproduccion ------------------------- */
    function loadTrack(i, autoplay) {
        if (i < 0 || i >= queue.length) { return; }
        var song = queue[i];
        if (!song.src) {
            toast('Archivo de audio no disponible para "' + song.title + '"', "error");
            return;
        }

        index = i;
        countedFor = null;
        audio.src = song.src;

        var art = $("#npArt");
        var title = $("#npTitle");
        var artist = $("#npArtist");
        if (art) { art.src = song.cover || (CFG.root + "/assets/img/cover-default.png"); }
        if (title) { title.textContent = song.title; }
        if (artist) {
            artist.textContent = song.artist + (song.album ? " \u00B7 " + song.album : "");
        }

        highlight(i);

        if (autoplay !== false) {
            var p = audio.play();
            if (p && p.catch) {
                p.catch(function () {
                    toast("El navegador bloqueo la reproduccion automatica.", "error");
                });
            }
        }
    }

    function highlight(i) {
        queue.forEach(function (s, k) {
            if (!s.row) { return; }
            var btn = $(".js-play", s.row);
            if (k === i) {
                s.row.classList.add("playing");
                if (btn) { btn.classList.add("is-playing"); }
            } else {
                s.row.classList.remove("playing");
                if (btn) { btn.classList.remove("is-playing"); }
            }
        });
    }

    function toggle() {
        if (index < 0) {
            var first = queue.findIndex(function (s) { return !!s.src; });
            if (first < 0) {
                toast("No hay canciones disponibles para reproducir.", "error");
                return;
            }
            loadTrack(first, true);
            return;
        }
        if (audio.paused) {
            audio.play().catch(function () {});
        } else {
            audio.pause();
        }
    }

    function nextTrack() {
        if (!queue.length) { return; }
        var i = index, tries = 0;
        do {
            i = (i + 1) % queue.length;
            tries++;
        } while (!queue[i].src && tries < queue.length);
        if (queue[i].src) { loadTrack(i, true); }
    }

    function prevTrack() {
        if (!queue.length) { return; }
        if (audio.currentTime > 4) { audio.currentTime = 0; return; }
        var i = index, tries = 0;
        do {
            i = i - 1;
            if (i < 0) { i = queue.length - 1; }
            tries++;
        } while (!queue[i].src && tries < queue.length);
        if (queue[i].src) { loadTrack(i, true); }
    }

    function nextShuffled() {
        if (!queue.length) { return; }
        var candidates = [];
        queue.forEach(function (s, k) {
            if (s.src && k !== index) { candidates.push(k); }
        });
        if (!candidates.length) { nextTrack(); return; }
        loadTrack(candidates[Math.floor(Math.random() * candidates.length)], true);
    }

    function registerPlay(song) {
        if (!song || !song.id || countedFor === song.id) { return; }
        countedFor = song.id;
        try {
            var url = CFG.root + "/api/play.asp?id=" + encodeURIComponent(song.id);
            if (window.fetch) {
                window.fetch(url, { credentials: "same-origin" });
            } else {
                var xhr = new XMLHttpRequest();
                xhr.open("GET", url, true);
                xhr.send();
            }
        } catch (e) { /* el contador es accesorio */ }
    }

    /* ------------------------- Interfaz ------------------------- */
    function setPlayIcon(playing) {
        var a = $("#icoPlay"), b = $("#icoPause"), btn = $("#btnPlay");
        if (a) { a.classList.toggle("hidden", playing); }
        if (b) { b.classList.toggle("hidden", !playing); }
        if (btn) { btn.setAttribute("title", playing ? "Pausar" : "Reproducir"); }
    }

    function bindBars() {
        var seek = $("#seekBar"), fill = $("#seekFill"), knob = $("#seekKnob");
        var vol = $("#volBar"), vfill = $("#volFill"), vknob = $("#volKnob");

        function ratioFromEvent(el, ev) {
            var r = el.getBoundingClientRect();
            var x = (ev.touches ? ev.touches[0].clientX : ev.clientX) - r.left;
            var v = x / r.width;
            return v < 0 ? 0 : v > 1 ? 1 : v;
        }

        if (seek) {
            var seekTo = function (ev) {
                if (!audio.duration || !isFinite(audio.duration)) { return; }
                var v = ratioFromEvent(seek, ev);
                audio.currentTime = v * audio.duration;
                paintProgress();
            };
            seek.addEventListener("mousedown", function (ev) {
                seeking = true;
                seekTo(ev);
                ev.preventDefault();
            });
            document.addEventListener("mousemove", function (ev) { if (seeking) { seekTo(ev); } });
            document.addEventListener("mouseup", function () { seeking = false; });
            seek.addEventListener("click", seekTo);
            seek.addEventListener("keydown", function (ev) {
                if (ev.key === "ArrowRight") { audio.currentTime = Math.min(audio.duration || 0, audio.currentTime + 5); }
                if (ev.key === "ArrowLeft") { audio.currentTime = Math.max(0, audio.currentTime - 5); }
            });
        }

        if (vol) {
            var setVol = function (ev) {
                volumeValue = ratioFromEvent(vol, ev);
                audio.volume = volumeValue;
                if (vfill) { vfill.style.width = (volumeValue * 100) + "%"; }
                if (vknob) { vknob.style.left = (volumeValue * 100) + "%"; }
            };
            var dragging = false;
            vol.addEventListener("mousedown", function (ev) { dragging = true; setVol(ev); ev.preventDefault(); });
            document.addEventListener("mousemove", function (ev) { if (dragging) { setVol(ev); } });
            document.addEventListener("mouseup", function () { dragging = false; });
            vol.addEventListener("click", setVol);
        }

        function paintProgress() {
            if (!audio.duration || !isFinite(audio.duration)) { return; }
            var pct = (audio.currentTime / audio.duration) * 100;
            if (fill) { fill.style.width = pct + "%"; }
            if (knob) { knob.style.left = pct + "%"; }
            var tc = $("#tCur");
            if (tc) { tc.textContent = fmtTime(audio.currentTime); }
        }
        PM._paint = paintProgress;
    }

    function bindEvents() {
        audio = $("#audio");
        if (!audio) { return; }
        audio.volume = volumeValue;

        audio.addEventListener("play", function () { setPlayIcon(true); });
        audio.addEventListener("pause", function () { setPlayIcon(false); });
        audio.addEventListener("timeupdate", function () {
            if (PM._paint) { PM._paint(); }
            if (index >= 0 && audio.currentTime > 2) { registerPlay(queue[index]); }
        });
        audio.addEventListener("loadedmetadata", function () {
            var d = $("#tDur");
            if (d) { d.textContent = fmtTime(audio.duration); }
            if (PM._paint) { PM._paint(); }
        });
        audio.addEventListener("ended", function () {
            if (repeat) {
                audio.currentTime = 0;
                audio.play().catch(function () {});
            } else if (shuffle) {
                nextShuffled();
            } else {
                nextTrack();
            }
        });
        audio.addEventListener("error", function () {
            if (audio.src) { toast("No se pudo cargar el archivo de audio.", "error"); }
        });

        var bp = $("#btnPlay"); if (bp) { bp.addEventListener("click", toggle); }
        var bn = $("#btnNext"); if (bn) { bn.addEventListener("click", shuffle ? nextShuffled : nextTrack); }
        var bv = $("#btnPrev"); if (bv) { bv.addEventListener("click", prevTrack); }

        var bs = $("#btnShuffle");
        if (bs) {
            bs.addEventListener("click", function () {
                shuffle = !shuffle;
                bs.classList.toggle("active", shuffle);
                toast(shuffle ? "Reproduccion aleatoria activada" : "Reproduccion aleatoria desactivada");
            });
        }
        var br = $("#btnRepeat");
        if (br) {
            br.addEventListener("click", function () {
                repeat = !repeat;
                br.classList.toggle("active", repeat);
                toast(repeat ? "Repeticion activada" : "Repeticion desactivada");
            });
        }

        // Botones de reproduccion dentro de las tablas
        document.addEventListener("click", function (ev) {
            var playBtn = ev.target.closest ? ev.target.closest(".js-play") : null;
            if (playBtn) {
                var tr = playBtn.closest("tr.song-row");
                var i = queue.findIndex(function (s) { return s.row === tr; });
                if (i >= 0) {
                    if (i === index && !audio.paused) {
                        audio.pause();
                    } else {
                        loadTrack(i, true);
                    }
                }
                ev.preventDefault();
                return;
            }

            var playAll = ev.target.closest ? ev.target.closest(".js-play-all") : null;
            if (playAll) {
                collectQueue();
                var first = queue.findIndex(function (s) { return !!s.src; });
                if (first < 0) { toast("No hay archivos de audio disponibles.", "error"); }
                else { loadTrack(first, true); }
                ev.preventDefault();
                return;
            }

            var addBtn = ev.target.closest ? ev.target.closest(".js-add") : null;
            if (addBtn) {
                var songId = addBtn.getAttribute("data-song-id");
                var songName = addBtn.getAttribute("data-song-name") || "";
                var idInput = $("#plSongId");
                var nameOut = $("#plSongName");
                if (idInput) { idInput.value = songId; }
                if (nameOut) { nameOut.textContent = songName; }
                var modal = $("#plModal");
                if (modal) { modal.classList.add("open"); }
                ev.preventDefault();
                return;
            }

            var closer = ev.target.closest ? ev.target.closest("[data-close-modal]") : null;
            if (closer) {
                var m = closer.closest(".modal-back");
                if (m) { m.classList.remove("open"); }
                return;
            }

            var back = ev.target.closest ? ev.target.closest(".modal-back") : null;
            if (back && ev.target === back) {
                back.classList.remove("open");
            }
        });

        document.addEventListener("keydown", function (ev) {
            var tag = (ev.target.tagName || "").toLowerCase();
            if (tag === "input" || tag === "select" || tag === "textarea") { return; }
            if (ev.code === "Space") { toggle(); ev.preventDefault(); }
            if (ev.key === "ArrowRight" && ev.altKey) { nextTrack(); }
            if (ev.key === "ArrowLeft" && ev.altKey) { prevTrack(); }
        });

        var mt = $("#menuToggle"), sb = $("#sidebar");
        if (mt && sb) {
            mt.addEventListener("click", function (ev) {
                sb.classList.toggle("open");
                ev.stopPropagation();
            });
        }
    }

    /* ------------------------- Filtro rapido de tablas ------------------------- */
    function bindQuickFilter() {
        $$("[data-filter-input]").forEach(function (input) {
            var targetSel = input.getAttribute("data-filter-input");
            var table = $(targetSel);
            if (!table) { return; }
            input.addEventListener("input", function () {
                var q = input.value.toLowerCase().trim();
                var visible = 0;
                $$("tbody tr.song-row, tbody tr.data-row", table).forEach(function (tr) {
                    var text = tr.textContent.toLowerCase();
                    var match = !q || text.indexOf(q) >= 0;
                    tr.style.display = match ? "" : "none";
                    if (match) { visible++; }
                });
                var counter = $(input.getAttribute("data-filter-count") || "");
                if (counter) {
                    counter.textContent = visible;
                }
            });
        });
    }

    /* ------------------------- Arranque ------------------------- */
    PM.boot = function (options) {
        CFG = options || {};
        collectQueue();
        bindBars();
        bindEvents();
        bindQuickFilter();
        if (queue.length) {
            var info = $("#queueInfo");
            if (info) {
                var playable = queue.filter(function (s) { return !!s.src; }).length;
                info.textContent = playable + " de " + queue.length + " disponibles";
            }
        }
    };

    PM.toast = toast;
    PM.recollect = collectQueue;
    window.PM = PM;
})(window, document);
