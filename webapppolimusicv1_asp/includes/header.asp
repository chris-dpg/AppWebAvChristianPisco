<%
' =====================================================================
'  PoliMusic - header.asp
'  Cabecera comun: <head>, barra lateral y barra superior.
'  La pagina que incluye este archivo debe definir PAGE_TITLE y
'  PAGE_ACTIVE antes de la inclusion.
' =====================================================================
If IsEmpty(PAGE_TITLE) Then PAGE_TITLE = APP_NAME
If IsEmpty(PAGE_ACTIVE) Then PAGE_ACTIVE = ""

' Mensajes recibidos por cadena de consulta
If Len(QStr("err")) > 0 Then SetFlash "error", QStr("err")
If Len(QStr("msg")) > 0 Then SetFlash "info", QStr("msg")
If Len(QStr("ok")) > 0 Then SetFlash "ok", QStr("ok")

Dim HD_navClass
Function HD_nav(page)
    If PAGE_ACTIVE = page Then
        HD_nav = "nav-link active"
    Else
        HD_nav = "nav-link"
    End If
End Function
%><!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><%=H(PAGE_TITLE)%> &middot; <%=H(APP_NAME)%></title>
<link rel="icon" href="<%=APP_ROOT%>/assets/img/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="<%=APP_ROOT%>/assets/css/style.css">
</head>
<body>
<div class="shell">

    <aside class="sidebar" id="sidebar">
        <a class="brand" href="<%=APP_ROOT%>/home.asp">
            <span class="brand-mark">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg>
            </span>
            <span class="brand-text">
                <span class="brand-name">Poli<em>Music</em></span>
                <span class="brand-tag"><%=H(APP_TAGLINE)%></span>
            </span>
        </a>

        <nav class="nav-group">
            <div class="nav-title">Explorar</div>
            <a class="<%=HD_nav("home")%>" href="<%=APP_ROOT%>/home.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10.5 12 3l9 7.5"/><path d="M5 9.5V21h14V9.5"/></svg>
                Inicio
            </a>
            <a class="<%=HD_nav("songs")%>" href="<%=APP_ROOT%>/songs.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg>
                Canciones
            </a>
            <a class="<%=HD_nav("albums")%>" href="<%=APP_ROOT%>/albums.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2.6"/></svg>
                Albumes
            </a>
            <a class="<%=HD_nav("artists")%>" href="<%=APP_ROOT%>/artists.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/></svg>
                Artistas
            </a>
        </nav>

        <nav class="nav-group">
            <div class="nav-title">Mi musica</div>
            <a class="<%=HD_nav("playlists")%>" href="<%=APP_ROOT%>/playlists.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/><circle cx="19" cy="16" r="2.6"/><path d="M21.6 16V8"/></svg>
                Mis playlists
            </a>
            <a class="<%=HD_nav("profile")%>" href="<%=APP_ROOT%>/profile.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/></svg>
                Mi perfil
            </a>
        </nav>

        <% If IsAdmin() Then %>
        <nav class="nav-group">
            <div class="nav-title">Administracion</div>
            <a class="nav-link admin-link<% If PAGE_ACTIVE = "admin" Then Response.Write " active" %>" href="<%=APP_ROOT%>/admin/index.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l8 4v5c0 5-3.4 8.6-8 9.9C7.4 20.6 4 17 4 12V7z"/><path d="M9 12l2 2 4-4"/></svg>
                Panel de control
            </a>
        </nav>
        <% End If %>

        <div class="sidebar-foot">
            <a class="user-chip" href="<%=APP_ROOT%>/profile.asp">
                <img src="<%=H(ImgUrl(CurrentUserPhoto(), CFG_DIR_USERS & "/default.jpg"))%>" alt="Foto de perfil">
                <span style="min-width:0">
                    <span class="u-name"><%=H(CurrentUserName())%></span>
                    <span class="u-role"><%=H(UserTypeLabel(CurrentUserType()))%></span>
                </span>
            </a>
            <a class="btn btn-ghost btn-block" style="margin-top:10px" href="<%=APP_ROOT%>/logout.asp">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><path d="M10 17l5-5-5-5"/><path d="M15 12H3"/></svg>
                Cerrar sesion
            </a>
        </div>
    </aside>

    <main class="main">
        <div class="topbar">
            <button class="btn-icon menu-toggle" id="menuToggle" type="button" aria-label="Abrir menu">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M3 6h18M3 12h18M3 18h18"/></svg>
            </button>
            <div class="page-title">
                <%=H(PAGE_TITLE)%>
                <span>Hola, <%=H(CurrentUserName())%></span>
            </div>
            <form class="search-box" action="<%=APP_ROOT%>/songs.asp" method="get" role="search">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input type="search" name="q" placeholder="Buscar canciones, artistas..." value="<%=H(QStr("q"))%>" aria-label="Buscar">
            </form>
        </div>

        <div class="content">
            <%=TakeFlashHtml()%>
