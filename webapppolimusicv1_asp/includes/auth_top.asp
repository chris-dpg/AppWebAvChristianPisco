<%
' =====================================================================
'  PoliMusic - auth_top.asp
'  Cabecera compartida de las pantallas de autenticacion.
'  Requiere definir AUTH_TITLE y AUTH_SUB antes de incluir.
' =====================================================================
If IsEmpty(AUTH_TITLE) Then AUTH_TITLE = "Acceso"
If IsEmpty(AUTH_SUB) Then AUTH_SUB = ""
%><!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><%=H(AUTH_TITLE)%> &middot; <%=H(APP_NAME)%></title>
<link rel="icon" href="<%=APP_ROOT%>/assets/img/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="<%=APP_ROOT%>/assets/css/style.css">
</head>
<body>
<div class="auth-page">

    <section class="auth-visual">
        <a class="brand" href="<%=APP_ROOT%>/login.asp">
            <span class="brand-mark">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg>
            </span>
            <span class="brand-text">
                <span class="brand-name">Poli<em>Music</em></span>
                <span class="brand-tag"><%=H(APP_TAGLINE)%></span>
            </span>
        </a>

        <div>
            <div class="eq" aria-hidden="true"><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div>
            <h2 style="margin-top:26px">Toda tu musica, en <em>amarillo</em>.</h2>
            <p class="lead">Explora el catalogo, arma tus playlists y escucha tus canciones favoritas desde un solo lugar.</p>

            <div class="auth-features">
                <div class="auth-feature">
                    <span class="dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/></svg></span>
                    Catalogo de canciones, albumes y artistas
                </div>
                <div class="auth-feature">
                    <span class="dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h13M3 12h13M3 18h9"/></svg></span>
                    Playlists propias: crea, edita y comparte
                </div>
                <div class="auth-feature">
                    <span class="dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l8 4v5c0 5-3.4 8.6-8 9.9C7.4 20.6 4 17 4 12V7z"/></svg></span>
                    Administracion completa del catalogo
                </div>
            </div>
        </div>

        <p class="muted" style="font-size:12.5px;margin:0">
            &copy; <%=Year(Now())%> <%=H(APP_NAME)%> &middot; Aplicacion web ASP Clasico + SQL Server
        </p>
    </section>

    <section class="auth-form-wrap">
        <div class="auth-form">
            <h1><%=H(AUTH_TITLE)%></h1>
            <% If Len(AUTH_SUB) > 0 Then %><p class="sub"><%=H(AUTH_SUB)%></p><% End If %>
