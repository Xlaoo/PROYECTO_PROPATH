<%!
    private String escaparHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private long getLongStat(java.util.Map<String, Object> m, String key) {
        if (m == null || !m.containsKey(key) || m.get(key) == null) return 0L;
        Object val = m.get(key);
        if (val instanceof Number) return ((Number) val).longValue();
        try { return Long.parseLong(val.toString()); } catch (Exception e) { return 0L; }
    }

    private double getDoubleStat(java.util.Map<String, Object> m, String key) {
        if (m == null || !m.containsKey(key) || m.get(key) == null) return 0.0;
        Object val = m.get(key);
        if (val instanceof Number) return ((Number) val).doubleValue();
        try { return Double.parseDouble(val.toString()); } catch (Exception e) { return 0.0; }
    }

    private String badgeEstadoOferta(String est) {
        if ("ACTIVA".equalsIgnoreCase(est)) return "bg-success-subtle text-success border-success-subtle";
        if ("PENDIENTE".equalsIgnoreCase(est)) return "bg-warning-subtle text-warning border-warning-subtle";
        if ("RECHAZADA".equalsIgnoreCase(est)) return "bg-danger-subtle text-danger border-danger-subtle";
        return "bg-secondary-subtle text-secondary border-secondary-subtle";
    }

    private String badgeEstadoPostulacion(String est) {
        if ("SELECCIONADO".equalsIgnoreCase(est)) return "badge-seleccionado";
        if ("EN_REVISION".equalsIgnoreCase(est)) return "badge-en-revision";
        if ("NO_SELECCIONADO".equalsIgnoreCase(est)) return "badge-bloqueado";
        return "badge-postulado";
    }

    private String labelEstadoPostulacion(String est) {
        if ("EN_REVISION".equalsIgnoreCase(est)) return "EN REVISIÓN";
        if ("NO_SELECCIONADO".equalsIgnoreCase(est)) return "NO SELECCIONADO";
        if (est == null || est.trim().isEmpty()) return "POSTULADO";
        return est.toUpperCase();
    }

    private String badgeEstadoEntrevista(String est) {
        if ("REALIZADA".equalsIgnoreCase(est)) return "badge-seleccionado";
        if ("CANCELADA".equalsIgnoreCase(est)) return "badge-bloqueado";
        return "badge-activo";
    }
%>
<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@page import="com.propath.modelo.Usuario" %>
<%@page import="com.propath.modelo.Empresa" %>
<%@page import="com.propath.modelo.OfertaPractica" %>
<%@page import="com.propath.modelo.Postulacion" %>
<%@page import="com.propath.modelo.Entrevista" %>
<%@page import="com.propath.modelo.Carrera" %>
<%@page import="com.propath.dao.CatalogoDAO" %>
<%@page import="com.propath.servicio.BackendCliente" %>
<%@page import="java.util.List" %>
<%@page import="java.util.ArrayList" %>
<%@page import="java.util.Map" %>
<%@page import="java.util.HashMap" %>
<%@page import="java.time.LocalDate" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Empresa miEmpresa = null;
    if (usuario.getIdEmpresa() != null && usuario.getIdEmpresa() > 0) {
        miEmpresa = BackendCliente.obtenerEmpresaPorId(usuario.getIdEmpresa());
    }
    if (miEmpresa == null) {
        com.propath.dao.EmpresaDAO empresaDaoLookup = new com.propath.dao.EmpresaDAO();
        if (usuario.getId() > 0) {
            miEmpresa = empresaDaoLookup.obtenerPorUsuarioId(usuario.getId());
        }
        if (miEmpresa == null && usuario.getCorreo() != null) {
            miEmpresa = empresaDaoLookup.obtenerPorCorreo(usuario.getCorreo());
        }
        if (miEmpresa != null) {
            usuario.setIdEmpresa(miEmpresa.getId());
        }
    }

    int idEmpresa = miEmpresa != null ? miEmpresa.getId()
            : (usuario.getIdEmpresa() != null ? usuario.getIdEmpresa() : 0);
    String razon = miEmpresa != null && miEmpresa.getRazonSocial() != null ? miEmpresa.getRazonSocial()
            : (usuario.getRazonSocial() != null ? usuario.getRazonSocial() : usuario.getNombre());

    String estadoEmpresa = (miEmpresa != null && miEmpresa.getEstado() != null)
            ? miEmpresa.getEstado().trim() : "PENDIENTE";
    String estadoCuenta = (miEmpresa != null && miEmpresa.getEstadoCuenta() != null)
            ? miEmpresa.getEstadoCuenta().trim()
            : (usuario.getEstado() != null ? usuario.getEstado().trim() : "ACTIVO");
    boolean esActivo = "ACTIVO".equalsIgnoreCase(estadoCuenta);
    boolean esAprobada = "APROBADA".equalsIgnoreCase(estadoEmpresa);
    boolean puedeOperar = esActivo && esAprobada;

    List<OfertaPractica> misOfertas = idEmpresa > 0
            ? BackendCliente.listarOfertasPorEmpresa(idEmpresa) : new ArrayList<>();
    List<Postulacion> misPostulaciones = idEmpresa > 0
            ? BackendCliente.listarPostulacionesPorEmpresa(idEmpresa) : new ArrayList<>();
    List<Entrevista> misEntrevistas = idEmpresa > 0
            ? BackendCliente.listarEntrevistasPorEmpresa(idEmpresa) : new ArrayList<>();
    List<Entrevista> recordatoriosEmp = idEmpresa > 0
            ? BackendCliente.listarRecordatoriosEmpresa(idEmpresa) : new ArrayList<>();
    CatalogoDAO catDAOEmp = new CatalogoDAO();
    List<Carrera> listaCarrerasEmp = catDAOEmp.listarCarrerasActivas();
    Map<String, Object> statsEmpresa = idEmpresa > 0
            ? BackendCliente.obtenerEstadisticasEmpresa(idEmpresa) : new HashMap<>();

    long totalOfertasStat = getLongStat(statsEmpresa, "totalOfertas");
    long ofertasActivasStat = getLongStat(statsEmpresa, "ofertasActivas");
    long ofertasCerradasStat = getLongStat(statsEmpresa, "ofertasCerradas");
    long totalVacantesActivas = getLongStat(statsEmpresa, "totalVacantesActivas");

    long totalPostStat = getLongStat(statsEmpresa, "totalPostulaciones");
    long postuladosStat = getLongStat(statsEmpresa, "postulados");
    long enRevisionStat = getLongStat(statsEmpresa, "enRevision");
    long seleccionadosStat = getLongStat(statsEmpresa, "seleccionados");
    long noSeleccionadosStat = getLongStat(statsEmpresa, "noSeleccionados");
    double tasaSeleccionStat = getDoubleStat(statsEmpresa, "tasaSeleccion");
    double tasaRevisionStat = getDoubleStat(statsEmpresa, "tasaRevision");

    long totalEntStat = getLongStat(statsEmpresa, "totalEntrevistas");
    long entProgramadasStat = getLongStat(statsEmpresa, "entrevistasProgramadas");
    long entRealizadasStat = getLongStat(statsEmpresa, "entrevistasRealizadas");
    long entCanceladasStat = getLongStat(statsEmpresa, "entrevistasCanceladas");
    double tasaEntRealizadaStat = getDoubleStat(statsEmpresa, "tasaEntrevistaRealizada");

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> resumenOfertas = (List<Map<String, Object>>) statsEmpresa.get("resumenOfertas");
    if (resumenOfertas == null) resumenOfertas = new ArrayList<>();

    String tabParam = request.getParameter("tab");
    String activeTab = "resumen";
    if ("ofertas".equalsIgnoreCase(tabParam) || "postulantes".equalsIgnoreCase(tabParam)
            || "entrevistas".equalsIgnoreCase(tabParam) || "estadisticas".equalsIgnoreCase(tabParam)
            || "soporte".equalsIgnoreCase(tabParam) || "actividad".equalsIgnoreCase(tabParam)) {
        activeTab = tabParam.toLowerCase();
    }

    String exito = request.getParameter("exito");
    String error = request.getParameter("error");
    String hoyIso = LocalDate.now().toString();
%>
<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel de Empresa | ProPath</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="" />
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css?v=upn7">
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
</head>
<body>
<div class="admin-layout">
    <!-- Sidebar Empresarial -->
    <aside class="admin-sidebar">
        <div class="sidebar-brand">
            <div class="sidebar-logo-container">
                <a href="${pageContext.request.contextPath}/empresa/dashboard.jsp" class="d-block text-decoration-none">
                    <img src="${pageContext.request.contextPath}/img/logo-propath.png" alt="ProPath" class="sidebar-logo" style="object-fit: contain;">
                </a>
            </div>
        </div>

        <div class="sidebar-nav-container">
            <div class="sidebar-heading">Gestión Empresarial</div>
            <nav class="nav flex-column" id="empresaSidebarNav">
                <button type="button" class="nav-link-admin btn-nav-section <%= "resumen".equals(activeTab) ? "active" : "" %>"
                        data-section="resumen" onclick="cambiarSeccionEmpresa('resumen')">
                    <i class="bi bi-grid-1x2-fill"></i>
                    <span>Inicio</span>
                </button>
                <button type="button" class="nav-link-admin btn-nav-section <%= "ofertas".equals(activeTab) ? "active" : "" %>"
                        data-section="ofertas" onclick="cambiarSeccionEmpresa('ofertas')">
                    <i class="bi bi-briefcase-fill"></i>
                    <span>Mis Ofertas</span>
                    <span class="nav-badge-count"><%= misOfertas.size() %></span>
                </button>
                <%
                    int postulantesPendientesBadge = 0;
                    for (Postulacion pBadge : misPostulaciones) {
                        String estP = pBadge.getEstado() != null ? pBadge.getEstado().trim().toUpperCase() : "";
                        if ("POSTULADO".equals(estP) || "EN_REVISION".equals(estP)) {
                            postulantesPendientesBadge++;
                        }
                    }
                %>
                <button type="button" class="nav-link-admin btn-nav-section <%= "postulantes".equals(activeTab) ? "active" : "" %>"
                        data-section="postulantes" onclick="cambiarSeccionEmpresa('postulantes')">
                    <i class="bi bi-people-fill"></i>
                    <span>Postulantes</span>
                    <span class="nav-badge-count"><%= postulantesPendientesBadge %></span>
                </button>
                <button type="button" class="nav-link-admin btn-nav-section <%= "entrevistas".equals(activeTab) ? "active" : "" %>"
                        data-section="entrevistas" onclick="cambiarSeccionEmpresa('entrevistas')">
                    <i class="bi bi-calendar-check-fill"></i>
                    <span>Entrevistas</span>
                    <span class="nav-badge-count"><%= entProgramadasStat %></span>
                </button>
                <button type="button" class="nav-link-admin btn-nav-section <%= "estadisticas".equals(activeTab) ? "active" : "" %>"
                        data-section="estadisticas" onclick="cambiarSeccionEmpresa('estadisticas')">
                    <i class="bi bi-bar-chart-line-fill"></i>
                    <span>Reportes y Estadísticas</span>
                </button>
                <button type="button" class="nav-link-admin btn-nav-section <%= "soporte".equals(activeTab) ? "active" : "" %>"
                        data-section="soporte" onclick="cambiarSeccionEmpresa('soporte')">
                    <i class="bi bi-headset"></i>
                    <span>Soporte con Admin</span>
                </button>
                <button type="button" class="nav-link-admin btn-nav-section <%= "actividad".equals(activeTab) ? "active" : "" %>"
                        data-section="actividad" onclick="cambiarSeccionEmpresa('actividad')">
                    <i class="bi bi-clock-history"></i>
                    <span>Mi Actividad</span>
                </button>
            </nav>

            <div class="sidebar-heading mt-3">Mi Cuenta</div>
            <button type="button" class="nav-link-admin btn-nav-section" data-bs-toggle="modal" data-bs-target="#modalEditarPerfilEmpresa">
                <i class="bi bi-building-gear"></i>
                <span>Perfil de Empresa</span>
            </button>
        </div>

        <div class="sidebar-footer">
            <a class="nav-link-admin nav-link-logout" href="${pageContext.request.contextPath}/logout">
                <i class="bi bi-box-arrow-right"></i>
                <span>Cerrar sesión</span>
            </a>
        </div>
    </aside>

    <!-- Contenido Principal -->
    <main class="admin-main">
<% boolean esCuentaInactivaEmp = Boolean.TRUE.equals(session.getAttribute("cuentaInactiva")) || (usuario != null && "INACTIVO".equalsIgnoreCase(usuario.getEstado())); %>
<% if (esCuentaInactivaEmp) { %>
<div class="alert alert-warning border-warning shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-3 mb-4" role="alert">
    <div>
        <h5 class="alert-heading fw-bold mb-1"><i class="bi bi-exclamation-triangle-fill me-2"></i>Cuenta en modo restringido (INACTIVO)</h5>
        <p class="mb-0 small">Tu cuenta se encuentra inactiva. Únicamente puedes visualizar tu perfil y reactivar tu cuenta para volver a gestionar ofertas, postulaciones, entrevistas o mensajes.</p>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/empresa/oferta" class="m-0">
        <input type="hidden" name="accion" value="activarCuenta">
        <button type="submit" class="btn btn-success fw-bold rounded-pill px-4 shadow-sm">
            <i class="bi bi-check-circle-fill me-1"></i> ACTIVAR MI CUENTA
        </button>
    </form>
</div>
<script>
document.addEventListener('DOMContentLoaded', function() {
    document.querySelectorAll('.sidebar-nav a, .nav-link, [data-sec]').forEach(function(el) {
        var href = el.getAttribute('href') || '';
        var sec = el.getAttribute('data-sec') || '';
        if (sec && sec !== 'perfil') { el.style.display = 'none'; }
        else if (href.indexOf('tab=') !== -1 && href.indexOf('tab=perfil') === -1) { el.style.display = 'none'; }
    });
    if (typeof mostrarSeccion === 'function') { mostrarSeccion('perfil'); }
});
</script>
<% } %>
        <header class="admin-topbar">
            <div class="topbar-left">
                <button class="sidebar-toggle-btn" id="sidebarToggle" type="button" aria-label="Abrir menú">
                    <i class="bi bi-list"></i>
                </button>
                <div class="topbar-welcome">
                    <h1 class="welcome-title h5 mb-0"><%= escaparHtml(razon) %></h1>
                    <span class="welcome-date"><i class="bi bi-building me-1"></i>Portal de Empresa &bull; RUC <%= miEmpresa != null && miEmpresa.getRuc() != null ? escaparHtml(miEmpresa.getRuc()) : "—" %></span>
                </div>
            </div>

            <div class="topbar-right">
                <span class="badge <%= esAprobada ? "bg-success-subtle text-success border border-success-subtle" : "bg-warning-subtle text-warning border border-warning-subtle" %> rounded-pill px-3 py-2 fw-semibold d-none d-sm-inline-flex align-items-center">
                    <i class="bi <%= esAprobada ? "bi-patch-check-fill" : "bi-hourglass-split" %> me-1"></i>
                    <%= escaparHtml(estadoEmpresa) %>
                </span>
                <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3 fw-semibold"
                        data-bs-toggle="modal" data-bs-target="#modalEditarPerfilEmpresa">
                    <i class="bi bi-pencil-square me-1"></i>Editar Empresa
                </button>
            </div>
        </header>

        <% if (!recordatoriosEmp.isEmpty()) { %>
        <!-- BANNER RECORDATORIO DE ENTREVISTAS PRÓXIMAS PARA LA EMPRESA (HOY / MAÑANA) -->
        <div class="px-4 pt-3">
            <% for (Entrevista rEnt : recordatoriosEmp) {
                java.time.LocalDate hoy = java.time.LocalDate.now();
                java.time.LocalDate manana = hoy.plusDays(1);
                String tagDia = "HOY";
                String badgeColor = "bg-danger text-white";
                try {
                    java.time.LocalDate fEnt = java.time.LocalDate.parse(rEnt.getFecha());
                    if (fEnt.equals(manana)) {
                        tagDia = "MAÑANA";
                        badgeColor = "bg-warning text-dark";
                    }
                } catch (Exception ignored) {}
                String horaFmt = (rEnt.getHora() != null && rEnt.getHora().length() >= 5) ? rEnt.getHora().substring(0, 5) : rEnt.getHora();
                boolean esVirtual = "VIRTUAL".equalsIgnoreCase(rEnt.getModalidad());
            %>
            <div class="alert alert-warning border border-warning-subtle shadow-sm rounded-3 d-flex align-items-center justify-content-between flex-wrap gap-2 mb-3 py-2 px-3">
                <div class="d-flex align-items-center gap-2">
                    <span class="badge <%= badgeColor %> px-2 py-1 fs-7 fw-bold rounded-pill">
                        <i class="bi bi-bell-fill me-1"></i>ENTREVISTA <%= tagDia %>
                    </span>
                    <span class="small text-dark fw-medium">
                        Tienes una entrevista programada con el postulante <strong><%= escaparHtml(rEnt.getEstudiante()) %></strong> para la vacante <em>"<%= escaparHtml(rEnt.getOferta()) %>"</em> a las <strong><%= escaparHtml(horaFmt) %> hrs</strong> (<%= escaparHtml(rEnt.getModalidad()) %>).
                    </span>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <% if (esVirtual && rEnt.getEnlaceLugar() != null && rEnt.getEnlaceLugar().startsWith("http")) { %>
                    <a href="<%= escaparHtml(rEnt.getEnlaceLugar()) %>" target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-primary rounded-pill px-3">
                        <i class="bi bi-camera-video me-1"></i>Ingresar a sala
                    </a>
                    <% } %>
                    <button type="button" class="btn btn-sm btn-outline-dark rounded-pill px-3"
                            data-bs-toggle="modal"
                            data-bs-target="#modalEntrevista"
                            data-id="<%= rEnt.getId() %>"
                            data-postulacion="<%= rEnt.getIdPostulacion() %>"
                            data-estudiante="<%= escaparHtml(rEnt.getEstudiante()) %>"
                            data-oferta="<%= escaparHtml(rEnt.getOferta()) %>"
                            data-fecha="<%= escaparHtml(rEnt.getFecha()) %>"
                            data-hora="<%= escaparHtml(rEnt.getHora()) %>"
                            data-modalidad="<%= escaparHtml(rEnt.getModalidad()) %>"
                            data-lugar="<%= escaparHtml(rEnt.getEnlaceLugar()) %>"
                            data-estado="<%= escaparHtml(rEnt.getEstado()) %>"
                            data-observaciones="<%= escaparHtml(rEnt.getObservaciones()) %>"
                            onclick="editarEntrevista(this)">
                        <i class="bi bi-pencil-square me-1"></i>Gestionar
                    </button>
                    <form action="${pageContext.request.contextPath}/empresa/entrevista" method="POST" class="m-0"
                          onsubmit="event.preventDefault(); const f = this; mostrarModalConfirmacion('Marcar Entrevista como Realizada', '¿Confirmas que esta entrevista con <%= escaparHtml(rEnt.getEstudiante()) %> ya fue realizada satisfactoriamente?', function(){ f.submit(); });">
                        <input type="hidden" name="accion" value="cambiarEstado">
                        <input type="hidden" name="idEntrevista" value="<%= rEnt.getId() %>">
                        <input type="hidden" name="estado" value="REALIZADA">
                        <button type="submit" class="btn btn-sm btn-success rounded-pill px-3 fw-semibold">
                            <i class="bi bi-check2-circle me-1"></i>Marcar Realizada
                        </button>
                    </form>
                </div>
            </div>
            <% } %>
        </div>
        <% } %>

        <div class="admin-content">
            <% if (exito != null && !exito.isEmpty()) {
                String msgExito = "Operación completada exitosamente.";
                if ("cerrada_por_postulaciones".equalsIgnoreCase(exito)) {
                    msgExito = "La oferta tiene postulaciones registradas, por lo que fue cerrada (CERRADA) para preservar el historial de postulantes.";
                } else if ("publicada".equalsIgnoreCase(exito)) {
                    msgExito = "Oferta de práctica publicada exitosamente con estado ACTIVA.";
                } else if ("actualizada".equalsIgnoreCase(exito)) {
                    msgExito = "Oferta de práctica actualizada exitosamente.";
                } else if ("eliminada".equalsIgnoreCase(exito)) {
                    msgExito = "Oferta de práctica eliminada exitosamente.";
                } else if ("oferta_cerrada".equalsIgnoreCase(exito)) {
                    msgExito = "La convocatoria ha sido cerrada correctamente. Ya no recibirá nuevas postulaciones.";
                } else if ("oferta_reactivada".equalsIgnoreCase(exito)) {
                    msgExito = "La convocatoria ha sido reactivada exitosamente.";
                } else if ("perfil_actualizado".equalsIgnoreCase(exito)) {
                    msgExito = "Perfil corporativo actualizado exitosamente.";
                } else if ("estado_actualizado".equalsIgnoreCase(exito)) {
                    msgExito = "Estado de la postulación actualizado exitosamente.";
                } else if ("entrevista_guardada".equalsIgnoreCase(exito)) {
                    msgExito = "Entrevista programada/actualizada exitosamente.";
                } else if ("entrevista_eliminada".equalsIgnoreCase(exito)) {
                    msgExito = "Entrevista eliminada del registro.";
                } else if ("entrevista_estado_actualizado".equalsIgnoreCase(exito)) {
                    msgExito = "Estado de la entrevista actualizado exitosamente.";
                }
            %>
            <div class="alert alert-success alert-dismissible fade show rounded-3 mb-4 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i><%= escaparHtml(msgExito) %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
            </div>
            <% } %>

            <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-danger alert-dismissible fade show rounded-3 mb-4 shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i><%= escaparHtml(error) %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
            </div>
            <% } %>

            <% if (!puedeOperar) { %>
            <div class="alert <%= !esActivo || "RECHAZADA".equalsIgnoreCase(estadoEmpresa) ? "alert-danger" : "alert-warning" %> rounded-3 mb-4 shadow-sm" role="alert">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi <%= !esActivo ? "bi-shield-x" : ("RECHAZADA".equalsIgnoreCase(estadoEmpresa) ? "bi-x-octagon-fill" : "bi-hourglass-split") %> fs-3"></i>
                    <div>
                        <h2 class="h6 fw-bold mb-1">
                            <%= !esActivo ? "Cuenta Inactiva" : ("RECHAZADA".equalsIgnoreCase(estadoEmpresa) ? "Empresa No Aprobada" : ("SUSPENDIDA".equalsIgnoreCase(estadoEmpresa) ? "Empresa Suspendida" : "Aprobación Institucional Pendiente")) %>
                        </h2>
                        <p class="mb-0 small">
                            <%= !esActivo ? "Tu cuenta corporativa se encuentra inactiva. No puedes realizar operaciones hasta ser reactivada."
                                    : ("RECHAZADA".equalsIgnoreCase(estadoEmpresa) ? "Tu empresa no ha sido aprobada. Las funciones de publicación y gestión están deshabilitadas."
                                    : ("SUSPENDIDA".equalsIgnoreCase(estadoEmpresa) ? "Tu empresa se encuentra suspendida por el administrador."
                                    : "Tu empresa está pendiente de aprobación por el administrador de PROPATH. Puedes editar tu perfil corporativo, pero aún no puedes publicar ofertas ni evaluar postulantes.")) %>
                        </p>
                    </div>
                </div>
            </div>
            <% } %>

            <!-- ============================================================== -->
            <!-- SECCIÓN 1: RESUMEN / INICIO                                    -->
            <!-- ============================================================== -->
            <section id="sec-resumen" class="dashboard-section <%= "resumen".equals(activeTab) ? "active" : "" %>">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                    <div>
                        <h2 class="h4 fw-bold text-dark mb-1">Resumen de Reclutamiento</h2>
                        <p class="text-muted small mb-0">Estado general de tus convocatorias, postulantes y entrevistas en tiempo real.</p>
                    </div>
                    <div class="d-flex gap-2 flex-wrap">
                        <button type="button" class="btn btn-primary rounded-pill px-4 fw-semibold" onclick="cambiarSeccionEmpresa('ofertas')">
                            <i class="bi bi-plus-circle me-1"></i>Publicar Oferta
                        </button>
                        <button type="button" class="btn btn-outline-primary rounded-pill px-4 fw-semibold" onclick="cambiarSeccionEmpresa('postulantes')">
                            <i class="bi bi-people me-1"></i>Revisar Postulantes
                        </button>
                    </div>
                </div>

                <!-- KPIs -->
                <div class="row g-4 mb-4">
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="stat-card stat-card-blue">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="stat-value"><%= ofertasActivasStat %></div>
                                    <h3 class="stat-label">Ofertas Activas</h3>
                                </div>
                                <div class="stat-icon-wrapper"><i class="bi bi-briefcase-fill"></i></div>
                            </div>
                            <div class="mt-2 small text-muted"><%= totalOfertasStat %> totales &bull; <%= totalVacantesActivas %> vacantes</div>
                        </div>
                    </div>
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="stat-card stat-card-turquoise">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="stat-value"><%= totalPostStat %></div>
                                    <h3 class="stat-label">Postulaciones Recibidas</h3>
                                </div>
                                <div class="stat-icon-wrapper"><i class="bi bi-people-fill"></i></div>
                            </div>
                            <div class="mt-2 small text-muted"><%= postuladosStat %> por revisar &bull; <%= enRevisionStat %> en revisión</div>
                        </div>
                    </div>
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="stat-card stat-card-teal">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="stat-value"><%= seleccionadosStat %></div>
                                    <h3 class="stat-label">Preseleccionados</h3>
                                </div>
                                <div class="stat-icon-wrapper"><i class="bi bi-person-check-fill"></i></div>
                            </div>
                            <div class="mt-2 small text-muted">Tasa de selección: <strong><%= tasaSeleccionStat %>%</strong></div>
                        </div>
                    </div>
                    <div class="col-12 col-sm-6 col-xl-3">
                        <div class="stat-card stat-card-indigo">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="stat-value"><%= entProgramadasStat %></div>
                                    <h3 class="stat-label">Entrevistas Pendientes</h3>
                                </div>
                                <div class="stat-icon-wrapper"><i class="bi bi-calendar-event-fill"></i></div>
                            </div>
                            <div class="mt-2 small text-muted"><%= entRealizadasStat %> realizadas &bull; <%= totalEntStat %> registradas</div>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-12 col-lg-7">
                        <!-- Embudo rápido -->
                        <div class="propath-card mb-4">
                            <div class="propath-card-header">
                                <h2 class="propath-card-title"><i class="bi bi-funnel-fill"></i><span>Embudo del Proceso de Selección</span></h2>
                                <button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cambiarSeccionEmpresa('estadisticas')">
                                    Ver reporte completo <i class="bi bi-arrow-right ms-1"></i>
                                </button>
                            </div>
                            <div class="propath-card-body">
                                <%
                                    long basePost = totalPostStat > 0 ? totalPostStat : 1L;
                                    int pctPost = (int) Math.round((postuladosStat * 100.0) / basePost);
                                    int pctRev = (int) Math.round((enRevisionStat * 100.0) / basePost);
                                    int pctSel = (int) Math.round((seleccionadosStat * 100.0) / basePost);
                                    int pctRech = (int) Math.round((noSeleccionadosStat * 100.0) / basePost);
                                %>
                                <div class="mb-3">
                                    <div class="d-flex justify-content-between small fw-semibold mb-1">
                                        <span>Recibidas / Pendientes (<%= postuladosStat %>)</span>
                                        <span class="text-primary"><%= totalPostStat > 0 ? pctPost : 0 %>%</span>
                                    </div>
                                    <div class="propath-progress-track">
                                        <div class="propath-progress-fill bg-primary" style="width: <%= totalPostStat > 0 ? pctPost : 0 %>%"></div>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <div class="d-flex justify-content-between small fw-semibold mb-1">
                                        <span>En Revisión (<%= enRevisionStat %>)</span>
                                        <span class="text-warning"><%= totalPostStat > 0 ? pctRev : 0 %>%</span>
                                    </div>
                                    <div class="propath-progress-track">
                                        <div class="propath-progress-fill bg-warning" style="width: <%= totalPostStat > 0 ? pctRev : 0 %>%"></div>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <div class="d-flex justify-content-between small fw-semibold mb-1">
                                        <span>Seleccionados para Entrevista (<%= seleccionadosStat %>)</span>
                                        <span class="text-success"><%= totalPostStat > 0 ? pctSel : 0 %>%</span>
                                    </div>
                                    <div class="propath-progress-track">
                                        <div class="propath-progress-fill bg-success" style="width: <%= totalPostStat > 0 ? pctSel : 0 %>%"></div>
                                    </div>
                                </div>
                                <div>
                                    <div class="d-flex justify-content-between small fw-semibold mb-1">
                                        <span>No Seleccionados (<%= noSeleccionadosStat %>)</span>
                                        <span class="text-danger"><%= totalPostStat > 0 ? pctRech : 0 %>%</span>
                                    </div>
                                    <div class="propath-progress-track">
                                        <div class="propath-progress-fill bg-danger" style="width: <%= totalPostStat > 0 ? pctRech : 0 %>%"></div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Próximas Entrevistas -->
                        <div class="propath-card mb-0">
                            <div class="propath-card-header">
                                <h2 class="propath-card-title"><i class="bi bi-calendar2-week-fill"></i><span>Próximas Entrevistas Programadas</span></h2>
                                <button type="button" class="btn btn-sm btn-outline-info rounded-pill" onclick="cambiarSeccionEmpresa('entrevistas')">Ver historial</button>
                            </div>
                            <div class="propath-card-body">
                                <%
                                    List<Entrevista> proximas = new ArrayList<>();
                                    for (Entrevista en : misEntrevistas) {
                                        if ("PROGRAMADA".equalsIgnoreCase(en.getEstado())) {
                                            proximas.add(en);
                                            if (proximas.size() >= 4) break;
                                        }
                                    }
                                    if (proximas.isEmpty()) {
                                %>
                                <div class="text-center py-4 text-muted small">
                                    <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                                    No tienes entrevistas pendientes programadas.
                                </div>
                                <% } else { %>
                                <div class="d-flex flex-column gap-2">
                                    <% for (Entrevista en : proximas) { %>
                                    <div class="p-3 border rounded-3 bg-light d-flex justify-content-between align-items-center flex-wrap gap-2">
                                        <div>
                                            <div class="fw-bold text-dark"><%= escaparHtml(en.getEstudiante()) %></div>
                                            <div class="small text-muted">
                                                <i class="bi bi-briefcase me-1"></i><%= escaparHtml(en.getOferta()) %> &bull;
                                                <i class="bi bi-calendar3 ms-1 me-1"></i><%= escaparHtml(en.getFecha()) %>
                                                <i class="bi bi-clock ms-1 me-1"></i><%= en.getHora() != null && en.getHora().length() >= 5 ? escaparHtml(en.getHora().substring(0, 5)) : escaparHtml(en.getHora()) %>
                                            </div>
                                        </div>
                                        <div class="d-flex gap-2 align-items-center">
                                            <span class="badge-modalidad"><%= escaparHtml(en.getModalidad()) %></span>
                                            <button type="button" class="btn btn-sm btn-outline-primary rounded-pill"
                                                    data-id="<%= en.getId() %>"
                                                    data-estudiante="<%= escaparHtml(en.getEstudiante()) %>"
                                                    data-oferta="<%= escaparHtml(en.getOferta()) %>"
                                                    data-fecha="<%= escaparHtml(en.getFecha()) %>"
                                                    data-hora="<%= escaparHtml(en.getHora()) %>"
                                                    data-modalidad="<%= escaparHtml(en.getModalidad()) %>"
                                                    data-lugar="<%= escaparHtml(en.getEnlaceLugar()) %>"
                                                    data-estado="<%= escaparHtml(en.getEstado()) %>"
                                                    data-observaciones="<%= escaparHtml(en.getObservaciones()) %>"
                                                    onclick="verDetalleEntrevistaEmpresa(this)">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                        </div>
                                    </div>
                                    <% } %>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>

                    <div class="col-12 col-lg-5">
                        <!-- Datos corporativos -->
                        <div class="propath-card mb-4">
                            <div class="propath-card-header">
                                <h2 class="propath-card-title"><i class="bi bi-building-fill"></i><span>Perfil Corporativo</span></h2>
                                <span class="badge <%= badgeEstadoOferta(esAprobada ? "ACTIVA" : estadoEmpresa) %> border rounded-pill"><%= escaparHtml(estadoEmpresa) %></span>
                            </div>
                            <div class="propath-card-body">
                                <h3 class="h5 fw-bold text-dark mb-1"><%= escaparHtml(razon) %></h3>
                                <p class="small text-muted mb-3"><i class="bi bi-envelope me-1"></i><%= escaparHtml(usuario.getCorreo()) %></p>
                                <div class="small text-secondary mb-2"><i class="bi bi-card-text me-2 text-primary"></i><strong>RUC:</strong> <%= miEmpresa != null && miEmpresa.getRuc() != null ? escaparHtml(miEmpresa.getRuc()) : "—" %></div>
                                <div class="small text-secondary mb-2"><i class="bi bi-telephone me-2 text-primary"></i><strong>Celular:</strong> <%= (miEmpresa != null && miEmpresa.getTelefono() != null && !miEmpresa.getTelefono().isEmpty()) ? escaparHtml(miEmpresa.getTelefono()) : "No registrado" %></div>
                                <div class="small text-secondary mb-2"><i class="bi bi-geo-alt me-2 text-primary"></i><strong>Dirección:</strong> <%= (miEmpresa != null && miEmpresa.getDireccion() != null && !miEmpresa.getDireccion().isEmpty()) ? escaparHtml(miEmpresa.getDireccion()) : "No registrada" %></div>
                                <% if (miEmpresa != null && miEmpresa.getDescripcion() != null && !miEmpresa.getDescripcion().isEmpty()) { %>
                                <div class="small text-muted mt-2 pt-2 border-top"><%= escaparHtml(miEmpresa.getDescripcion()) %></div>
                                <% } %>
                                <button type="button" class="btn btn-sm btn-outline-primary w-100 rounded-pill mt-3 fw-semibold"
                                        data-bs-toggle="modal" data-bs-target="#modalEditarPerfilEmpresa">
                                    <i class="bi bi-pencil-square me-1"></i>Actualizar Información
                                </button>
                            </div>
                        </div>

                        <!-- Postulantes recientes pendientes -->
                        <div class="propath-card mb-0">
                            <div class="propath-card-header">
                                <h2 class="propath-card-title"><i class="bi bi-inbox-fill"></i><span>Postulantes Recientes</span></h2>
                                <button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cambiarSeccionEmpresa('postulantes')">Ver todos</button>
                            </div>
                            <div class="propath-card-body">
                                <%
                                    List<Postulacion> recientes = new ArrayList<>();
                                    for (Postulacion p : misPostulaciones) {
                                        if ("POSTULADO".equalsIgnoreCase(p.getEstado()) || "EN_REVISION".equalsIgnoreCase(p.getEstado())) {
                                            recientes.add(p);
                                            if (recientes.size() >= 4) break;
                                        }
                                    }
                                    if (recientes.isEmpty()) {
                                %>
                                <div class="text-center py-4 text-muted small">
                                    <i class="bi bi-check2-all fs-2 d-block mb-2"></i>
                                    No hay postulaciones pendientes de evaluación.
                                </div>
                                <% } else { %>
                                <div class="d-flex flex-column gap-2">
                                    <% for (Postulacion p : recientes) { %>
                                    <div class="p-3 border rounded-3 bg-light d-flex justify-content-between align-items-center gap-2">
                                        <div>
                                            <div class="fw-bold text-dark small"><%= escaparHtml(p.getEstudiante()) %></div>
                                            <div class="text-muted" style="font-size: 0.78rem;"><%= escaparHtml(p.getOferta()) %></div>
                                        </div>
                                        <button type="button" class="btn btn-sm btn-primary rounded-pill px-3"
                                                data-id-postulacion="<%= p.getId() %>"
                                                data-estudiante="<%= escaparHtml(p.getEstudiante()) %>"
                                                data-oferta="<%= escaparHtml(p.getOferta()) %>"
                                                data-estado="<%= escaparHtml(p.getEstado()) %>"
                                                data-evaluado="false"
                                                data-bs-toggle="modal"
                                                data-bs-target="#modalEvaluacion"
                                                onclick="abrirEvaluacion(this)"
                                                <%= !puedeOperar ? "disabled" : "" %>>
                                            Evaluar
                                        </button>
                                    </div>
                                    <% } %>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>
            </section>

            <!-- ============================================================== -->
            <!-- SECCIÓN 2: MIS OFERTAS LABORALES                               -->
            <!-- ============================================================== -->
            <section id="sec-ofertas" class="dashboard-section <%= "ofertas".equals(activeTab) ? "active" : "" %>">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                    <div>
                        <h2 class="h4 fw-bold text-dark mb-1">Gestión de Ofertas Laborales</h2>
                        <p class="text-muted small mb-0">Publica nuevas convocatorias, edita requisitos, cierra o elimina tus ofertas.</p>
                    </div>
                    <button type="button" class="btn btn-primary rounded-pill px-4 fw-semibold"
                            data-bs-toggle="collapse" data-bs-target="#collapseNuevaOferta"
                            <%= !puedeOperar ? "disabled" : "" %>>
                        <i class="bi bi-plus-lg me-1"></i>Nueva Convocatoria
                    </button>
                </div>

                <!-- Formulario Publicar Nueva Oferta -->
                <div class="collapse show mb-4" id="collapseNuevaOferta">
                    <div class="propath-card mb-0">
                        <div class="propath-card-header">
                            <h3 class="propath-card-title"><i class="bi bi-plus-circle-fill"></i><span>Publicar Nueva Oferta de Prácticas</span></h3>
                            <% if (!puedeOperar) { %>
                            <span class="badge bg-warning-subtle text-warning border border-warning-subtle rounded-pill">
                                <i class="bi bi-lock-fill me-1"></i>Requiere aprobación de empresa
                            </span>
                            <% } %>
                        </div>
                        <div class="propath-card-body">
                            <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST"
                                  onsubmit="const b = this.querySelector('button[type=submit]'); if (b && b.dataset.submitted) return false; if (b) { b.dataset.submitted='true'; b.disabled=true; b.innerHTML='<span class=\'spinner-border spinner-border-sm me-1\'></span>Publicando...'; } return true;"
                                  class="row g-3">
                                <input type="hidden" name="accion" value="crear">
                                <div class="col-12 col-md-6">
                                    <label class="form-label small fw-semibold text-secondary">Título de la Convocatoria *</label>
                                    <input type="text" class="form-control" name="titulo" maxlength="150"
                                           placeholder="Ej. Practicante de Desarrollo Java" <%= !puedeOperar ? "disabled" : "" %> required>
                                </div>
                                <div class="col-12 col-md-6">
                                    <label class="form-label small fw-semibold text-secondary">Carrera Profesional Principal o Dirigida *</label>
                                    <input type="text" class="form-control" name="carrera" id="inputCarreraNuevaOferta" maxlength="150"
                                           placeholder="Ej. Ingeniería de Sistemas / Software" <%= !puedeOperar ? "disabled" : "" %> required>
                                    <div class="mt-2">
                                        <label class="form-label small fw-semibold text-muted d-block mb-1">
                                            <i class="bi bi-tags me-1"></i>Vincular carreras del catálogo (Selección múltiple):
                                        </label>
                                        <div class="d-flex flex-wrap gap-1 p-2 border rounded bg-light" style="max-height: 120px; overflow-y: auto;">
                                            <% for (Carrera car : listaCarrerasEmp) { %>
                                            <div class="form-check form-check-inline m-1">
                                                <input class="form-check-input check-carrera-nueva" type="checkbox" name="carrerasSeleccionadas"
                                                       value="<%= car.getId() %>" id="chkCarN_<%= car.getId() %>" data-nombre="<%= escaparHtml(car.getNombre()) %>"
                                                       onchange="actualizarTextoCarreraNueva()">
                                                <label class="form-check-label small" for="chkCarN_<%= car.getId() %>">
                                                    <%= escaparHtml(car.getNombre()) %>
                                                </label>
                                            </div>
                                            <% } %>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12 col-md-4">
                                    <label class="form-label small fw-semibold text-secondary">Modalidad *</label>
                                    <select class="form-select" name="modalidad" <%= !puedeOperar ? "disabled" : "" %>>
                                        <option value="PRESENCIAL">Presencial</option>
                                        <option value="HIBRIDA" selected>Híbrida</option>
                                        <option value="VIRTUAL">Virtual / Remota</option>
                                    </select>
                                </div>
                                <div class="col-12 col-md-4">
                                    <label class="form-label small fw-semibold text-secondary">Vacantes Disponibles *</label>
                                    <input type="number" class="form-control" name="vacantes" min="1" max="100" value="1" <%= !puedeOperar ? "disabled" : "" %> required>
                                </div>
                                <div class="col-12 col-md-4">
                                    <label class="form-label small fw-semibold text-secondary">Fecha Límite de Postulación *</label>
                                    <input type="date" class="form-control" name="fechaLimite" min="<%= hoyIso %>" <%= !puedeOperar ? "disabled" : "" %> required>
                                </div>
                                <div class="col-12 col-md-6">
                                    <label class="form-label small fw-semibold text-secondary">Ubicación / Distrito</label>
                                    <input type="text" class="form-control" name="ubicacion" maxlength="150"
                                           placeholder="Ej. San Isidro, Lima" <%= !puedeOperar ? "disabled" : "" %>>
                                </div>
                                <div class="col-12 col-md-6">
                                    <label class="form-label small fw-semibold text-secondary">Subvención Económica Mensual (Opcional)</label>
                                    <div class="input-group">
                                        <span class="input-group-text">S/</span>
                                        <input type="number" class="form-control" name="remuneracion" min="0" step="0.01"
                                               placeholder="1025.00" <%= !puedeOperar ? "disabled" : "" %>>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label small fw-semibold text-secondary">Descripción de Funciones *</label>
                                    <textarea class="form-control" name="descripcion" rows="3"
                                              placeholder="Describe las actividades principales, equipo de trabajo y objetivos del puesto..." <%= !puedeOperar ? "disabled" : "" %> required></textarea>
                                </div>
                                <div class="col-12">
                                    <label class="form-label small fw-semibold text-secondary">Requisitos y Conocimientos</label>
                                    <textarea class="form-control" name="requisitos" rows="2"
                                              placeholder="Ciclo mínimo, tecnologías, herramientas, idiomas o competencias deseables..." <%= !puedeOperar ? "disabled" : "" %>></textarea>
                                </div>
                                <div class="col-12 d-flex justify-content-end">
                                    <button type="submit" class="btn btn-primary rounded-pill px-4 fw-semibold"
                                            <%= !puedeOperar ? "disabled style='opacity:0.5;cursor:not-allowed;'" : "" %>>
                                        <i class="bi bi-send-plus me-1"></i>Publicar Oferta
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Lista de Ofertas Publicadas -->
                <div class="propath-card mb-0">
                    <div class="propath-card-header">
                        <h3 class="propath-card-title"><i class="bi bi-list-check"></i><span>Mis Ofertas Publicadas (<%= misOfertas.size() %>)</span></h3>
                        <div class="d-flex flex-wrap gap-2 align-items-center">
                            <div class="search-box-custom" style="max-width: 240px;">
                                <i class="bi bi-search search-icon"></i>
                                <input type="text" id="buscarOfertaEmpresa" class="form-control" placeholder="Buscar oferta o carrera..." oninput="filtrarOfertasEmpresa()">
                            </div>
                            <select id="filtroEstadoOfertaEmpresa" class="form-select" style="width: auto;" onchange="filtrarOfertasEmpresa()">
                                <option value="TODAS">Todos los estados</option>
                                <option value="ACTIVA">Activas</option>
                                <option value="CERRADA">Cerradas</option>
                                <option value="PENDIENTE">Pendientes</option>
                                <option value="RECHAZADA">Rechazadas</option>
                            </select>
                        </div>
                    </div>
                    <div class="propath-card-body">
                        <% if (misOfertas.isEmpty()) { %>
                        <div class="text-center py-5 text-muted">
                            <i class="bi bi-inbox fs-1 d-block mb-2"></i>
                            Aún no has publicado ofertas de prácticas. Utiliza el formulario superior para crear tu primera convocatoria.
                        </div>
                        <% } else { %>
                        <div class="d-flex flex-column gap-3" id="listaOfertasEmpresa">
                            <% for (OfertaPractica o : misOfertas) {
                                String estOferta = o.getEstado() != null ? o.getEstado().trim().toUpperCase() : "ACTIVA";
                            %>
                            <div class="p-3 border rounded-3 bg-light bg-opacity-50 oferta-empresa-card"
                                 data-estado="<%= escaparHtml(estOferta) %>"
                                 data-texto="<%= escaparHtml((o.getTitulo() + " " + o.getCarrera() + " " + o.getModalidad() + " " + o.getUbicacion()).toLowerCase()) %>">
                                <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                                    <div>
                                        <span class="badge bg-primary-subtle text-primary mb-1"><%= escaparHtml(o.getCarrera()) %></span>
                                        <h4 class="h6 fw-bold text-dark mb-1"><%= escaparHtml(o.getTitulo()) %></h4>
                                        <div class="d-flex flex-wrap gap-2 mt-1">
                                            <span class="offer-meta-chip"><i class="bi bi-laptop"></i><%= escaparHtml(o.getModalidad()) %></span>
                                            <span class="offer-meta-chip"><i class="bi bi-people"></i><%= o.getVacantes() %> vacante(s)</span>
                                            <span class="offer-meta-chip"><i class="bi bi-file-earmark-person"></i><%= o.getTotalPostulaciones() %> postulante(s)</span>
                                            <% if (o.getUbicacion() != null && !o.getUbicacion().trim().isEmpty()) { %>
                                            <span class="offer-meta-chip"><i class="bi bi-geo-alt"></i><%= escaparHtml(o.getUbicacion()) %></span>
                                            <% } %>
                                            <% if (o.getRemuneracion() != null && !o.getRemuneracion().trim().isEmpty()) {
                                                String remTxt = o.getRemuneracion().trim();
                                                String remMostrar = remTxt.toUpperCase().startsWith("S/") ? remTxt : "S/ " + remTxt;
                                            %>
                                            <span class="offer-meta-chip"><i class="bi bi-cash-stack"></i><%= escaparHtml(remMostrar) %></span>
                                            <% } %>
                                            <span class="offer-meta-chip"><i class="bi bi-calendar-x"></i>Límite: <%= o.getFechaLimite() != null ? escaparHtml(o.getFechaLimite()) : "—" %></span>
                                        </div>
                                    </div>
                                    <span class="badge <%= badgeEstadoOferta(estOferta) %> border rounded-pill px-3 py-2"><%= escaparHtml(estOferta) %></span>
                                </div>

                                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-2 border-top mt-2">
                                    <span class="small text-muted">Publicado: <%= o.getFechaPublicacion() != null ? escaparHtml(o.getFechaPublicacion()) : "—" %></span>
                                    <div class="d-flex flex-wrap gap-2">
                                        <button type="button" class="btn btn-sm btn-outline-info rounded-pill px-3"
                                                onclick="verPostulantesDeOferta(<%= o.getId() %>)">
                                            <i class="bi bi-people me-1"></i>Postulantes (<%= o.getTotalPostulaciones() %>)
                                        </button>
                                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3"
                                                data-id="<%= o.getId() %>"
                                                data-titulo="<%= escaparHtml(o.getTitulo()) %>"
                                                data-carrera="<%= escaparHtml(o.getCarrera()) %>"
                                                data-empresa="<%= escaparHtml(o.getEmpresa() != null ? o.getEmpresa() : razon) %>"
                                                data-modalidad="<%= escaparHtml(o.getModalidad()) %>"
                                                data-vacantes="<%= o.getVacantes() %>"
                                                data-publicacion="<%= escaparHtml(o.getFechaPublicacion()) %>"
                                                data-fecha="<%= o.getFechaLimite() != null ? escaparHtml(o.getFechaLimite().trim()) : "" %>"
                                                data-ubicacion="<%= escaparHtml(o.getUbicacion()) %>"
                                                data-descripcion="<%= escaparHtml(o.getDescripcion()) %>"
                                                data-estado="<%= escaparHtml(estOferta) %>"
                                                data-requisitos="<%= escaparHtml(o.getRequisitos()) %>"
                                                data-remuneracion="<%= escaparHtml(o.getRemuneracion()) %>"
                                                onclick="verDetalleOfertaEmpresa(this)">
                                            <i class="bi bi-eye me-1"></i>Ver detalle
                                        </button>
                                        <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3"
                                                <%= !puedeOperar ? "disabled" : "" %>
                                                data-id="<%= o.getId() %>"
                                                data-titulo="<%= escaparHtml(o.getTitulo()) %>"
                                                data-carrera="<%= escaparHtml(o.getCarrera()) %>"
                                                data-modalidad="<%= escaparHtml(o.getModalidad()) %>"
                                                data-vacantes="<%= o.getVacantes() %>"
                                                data-fecha="<%= o.getFechaLimite() != null ? escaparHtml(o.getFechaLimite().trim()) : "" %>"
                                                data-ubicacion="<%= escaparHtml(o.getUbicacion()) %>"
                                                data-descripcion="<%= escaparHtml(o.getDescripcion()) %>"
                                                data-estado="<%= escaparHtml(estOferta) %>"
                                                data-requisitos="<%= escaparHtml(o.getRequisitos()) %>"
                                                data-remuneracion="<%= escaparHtml(o.getRemuneracion()) %>"
                                                onclick="<%= puedeOperar ? "abrirModalEditarOferta(this)" : "" %>">
                                            <i class="bi bi-pencil-square me-1"></i>Editar
                                        </button>
                                        <% if (puedeOperar && !"RECHAZADA".equals(estOferta)) {
                                            boolean estaActiva = "ACTIVA".equals(estOferta);
                                        %>
                                        <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST" class="m-0"
                                              onsubmit="event.preventDefault(); const f = this; mostrarModalConfirmacion('<%= estaActiva ? "Cerrar Convocatoria" : "Reactivar Convocatoria" %>', '<%= estaActiva ? "¿Deseas cerrar esta oferta para dejar de recibir postulaciones?" : "¿Deseas reactivar esta oferta para volver a recibir postulaciones?" %>', function(){ f.submit(); });">
                                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") != null ? session.getAttribute("csrfToken") : "" %>">
                                            <input type="hidden" name="accion" value="cambiarEstadoOferta">
                                            <input type="hidden" name="id" value="<%= o.getId() %>">
                                            <input type="hidden" name="nuevoEstado" value="<%= estaActiva ? "CERRADA" : "ACTIVA" %>">
                                            <button type="submit" class="btn btn-sm <%= estaActiva ? "btn-outline-warning text-dark" : "btn-outline-success" %> rounded-pill px-3">
                                                <i class="bi <%= estaActiva ? "bi-lock" : "bi-unlock" %> me-1"></i><%= estaActiva ? "Cerrar" : "Reactivar" %>
                                            </button>
                                        </form>
                                        <% } %>
                                        <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST" class="m-0"
                                              onsubmit="event.preventDefault(); const f = this; mostrarModalConfirmacion('Eliminar Oferta', '¿Seguro que deseas eliminar esta oferta de práctica? Si ya tiene postulantes, se cerrará para proteger el historial.', function(){ f.submit(); });">
                                            <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") != null ? session.getAttribute("csrfToken") : "" %>">
                                            <input type="hidden" name="accion" value="eliminar">
                                            <input type="hidden" name="id" value="<%= o.getId() %>">
                                            <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3" <%= !puedeOperar ? "disabled" : "" %>>
                                                <i class="bi bi-trash me-1"></i>Eliminar
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                    </div>
                </div>
            </section>

            <!-- ============================================================== -->
            <!-- SECCIÓN 3: POSTULANTES Y GESTIÓN DE ESTADOS                   -->
            <!-- ============================================================== -->
            <section id="sec-postulantes" class="dashboard-section <%= "postulantes".equals(activeTab) ? "active" : "" %>">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                    <div>
                        <h2 class="h4 fw-bold text-dark mb-1">Revisión y Gestión de Postulantes</h2>
                        <p class="text-muted small mb-0">Evalúa el CV, documentos y respuestas del cuestionario; actualiza estados y programa entrevistas.</p>
                    </div>
                    <span class="badge bg-info-subtle text-info border border-info-subtle rounded-pill px-3 py-2 fw-semibold">
                        <%= misPostulaciones.size() %> postulación(es) en total
                    </span>
                </div>

                <!-- Filtros de Postulantes -->
                <div class="propath-card mb-4">
                    <div class="propath-card-body py-3">
                        <div class="row g-3 align-items-center">
                            <div class="col-12 col-md-4">
                                <div class="search-box-custom" style="max-width: 100%;">
                                    <i class="bi bi-search search-icon"></i>
                                    <input type="text" id="buscarPostulanteEmpresa" class="form-control"
                                           placeholder="Buscar estudiante, carrera u oferta..." oninput="filtrarPostulantesEmpresa()">
                                </div>
                            </div>
                            <div class="col-12 col-md-4">
                                <select id="filtroOfertaPostulantes" class="form-select" onchange="filtrarPostulantesEmpresa()">
                                    <option value="TODAS">Todas mis ofertas (<%= misOfertas.size() %>)</option>
                                    <% for (OfertaPractica o : misOfertas) { %>
                                    <option value="<%= o.getId() %>"><%= escaparHtml(o.getTitulo()) %></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-12 col-md-4">
                                <select id="filtroEstadoPostulantes" class="form-select" onchange="filtrarPostulantesEmpresa()">
                                    <option value="TODOS">Todos los estados (<%= totalPostStat %>)</option>
                                    <option value="POSTULADO">Postulado (<%= postuladosStat %>)</option>
                                    <option value="EN_REVISION">En Revisión (<%= enRevisionStat %>)</option>
                                    <option value="SELECCIONADO">Seleccionado (<%= seleccionadosStat %>)</option>
                                    <option value="NO_SELECCIONADO">No Seleccionado (<%= noSeleccionadosStat %>)</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Lista de Postulantes -->
                <div class="propath-card mb-0">
                    <div class="propath-card-body">
                        <% if (misPostulaciones.isEmpty()) { %>
                        <div class="text-center py-5 text-muted">
                            <i class="bi bi-person-x fs-1 d-block mb-2"></i>
                            Aún no hay postulaciones registradas en tus ofertas.
                        </div>
                        <% } else { %>
                        <div class="d-flex flex-column gap-3" id="listaPostulantesEmpresa">
                            <% for (Postulacion p : misPostulaciones) {
                                String estPost = p.getEstado() != null ? p.getEstado().trim().toUpperCase() : "POSTULADO";
                                boolean esSeleccionado = "SELECCIONADO".equals(estPost);
                                boolean esRechazado = "NO_SELECCIONADO".equals(estPost);
                                Entrevista entrevistaActiva = null;
                                boolean tieneEntrevistaNoCancelada = false;
                                for (Entrevista en : misEntrevistas) {
                                    if (en.getIdPostulacion() == p.getId()) {
                                        if (entrevistaActiva == null) entrevistaActiva = en;
                                        if (!"CANCELADA".equalsIgnoreCase(en.getEstado())) {
                                            tieneEntrevistaNoCancelada = true;
                                            entrevistaActiva = en;
                                            break;
                                        }
                                    }
                                }
                            %>
                            <div class="p-3 border rounded-3 bg-light bg-opacity-25 postulante-empresa-card"
                                 data-id-oferta="<%= p.getIdOferta() %>"
                                 data-estado="<%= escaparHtml(estPost) %>"
                                 data-texto="<%= escaparHtml((p.getEstudiante() + " " + p.getOferta() + " " + p.getCarreraEstudiante() + " " + p.getUniversidadEstudiante()).toLowerCase()) %>">
                                <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                                    <div class="d-flex align-items-center gap-3">
                                        <!-- Avatar / Foto de Perfil PNG del estudiante -->
                                        <div class="flex-shrink-0">
                                            <div class="rounded-circle overflow-hidden shadow-sm border border-2 border-primary position-relative d-block"
                                                 style="width: 52px; height: 52px; background-color: #f1f5f9;">
                                                <% if (p.getFotoPerfilEstudiante() != null && !p.getFotoPerfilEstudiante().trim().isEmpty()) { %>
                                                <img src="${pageContext.request.contextPath}/foto-perfil?id=<%= p.getIdEstudiante() %>&v=<%= System.currentTimeMillis() %>"
                                                     alt="Foto de <%= escaparHtml(p.getEstudiante()) %>"
                                                     class="rounded-circle"
                                                     style="width: 100%; height: 100%; object-fit: cover; object-position: center; display: block;"
                                                     onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                                                <div class="w-100 h-100 rounded-circle bg-dark text-white align-items-center justify-content-center fs-5" style="display:none;">
                                                    <i class="bi bi-person-fill"></i>
                                                </div>
                                                <% } else { %>
                                                <div class="w-100 h-100 rounded-circle bg-dark text-white d-flex align-items-center justify-content-center fs-5">
                                                    <i class="bi bi-person-fill"></i>
                                                </div>
                                                <% } %>
                                            </div>
                                        </div>

                                        <div>
                                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                                <h3 class="h6 fw-bold text-dark mb-0"><%= escaparHtml(p.getEstudiante()) %></h3>
                                                <span class="badge-status <%= badgeEstadoPostulacion(estPost) %>"><%= labelEstadoPostulacion(estPost) %></span>
                                                <% if (p.isCvDisponible()) { %>
                                                <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill small">
                                                    <i class="bi bi-file-earmark-pdf me-1"></i>CV PDF
                                                </span>
                                                <% } %>
                                            </div>
                                            <div class="small text-muted mt-1">
                                                <i class="bi bi-briefcase me-1 text-primary"></i>Oferta: <strong><%= escaparHtml(p.getOferta()) %></strong>
                                                <% if (p.getCarreraEstudiante() != null && !p.getCarreraEstudiante().isEmpty()) { %>
                                                &bull; <i class="bi bi-mortarboard ms-1 me-1"></i><%= escaparHtml(p.getCarreraEstudiante()) %>
                                                <% } %>
                                                <% if (p.getUniversidadEstudiante() != null && !p.getUniversidadEstudiante().isEmpty()) { %>
                                                (<%= escaparHtml(p.getUniversidadEstudiante()) %>)
                                                <% } %>
                                            </div>
                                        </div>
                                    </div>
                                    <span class="small text-secondary"><i class="bi bi-calendar3 me-1"></i><%= escaparHtml(p.getFechaPostulacion()) %></span>
                                </div>

                                <% if (esRechazado && p.getMotivoRechazo() != null && !p.getMotivoRechazo().trim().isEmpty()) { %>
                                <div class="alert alert-danger py-2 px-3 small mb-2">
                                    <strong>Motivo registrado:</strong> <%= escaparHtml(p.getMotivoRechazo()) %>
                                </div>
                                <% } %>

                                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-2 border-top">
                                    <div class="d-flex flex-wrap gap-2">
                                        <!-- Ver Expediente y CV -->
                                        <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3"
                                                data-id-postulacion="<%= p.getId() %>"
                                                data-estudiante="<%= escaparHtml(p.getEstudiante()) %>"
                                                data-oferta="<%= escaparHtml(p.getOferta()) %>"
                                                data-estado="<%= escaparHtml(estPost) %>"
                                                data-evaluado="<%= tieneEntrevistaNoCancelada %>"
                                                data-bs-toggle="modal"
                                                data-bs-target="#modalEvaluacion"
                                                onclick="abrirEvaluacion(this)">
                                            <i class="bi bi-file-earmark-text me-1"></i><%= ("POSTULADO".equals(estPost) || "EN_REVISION".equals(estPost)) ? "Evaluar postulante" : "Ver expediente y CV" %>
                                        </button>

                                        <!-- Botón de Chat con el Estudiante -->
                                        <button type="button" class="btn btn-sm btn-outline-dark rounded-pill px-3"
                                                data-id-postulacion="<%= p.getId() %>"
                                                data-estudiante="<%= escaparHtml(p.getEstudiante()) %>"
                                                data-oferta="<%= escaparHtml(p.getOferta()) %>"
                                                data-estado="<%= escaparHtml(estPost) %>"
                                                data-primer-mensaje="<%= p.isPrimerMensajeEnviado() %>"
                                                onclick="abrirChatPostulacionEmpresa(this)">
                                            <i class="bi bi-chat-dots-fill me-1 text-primary"></i>Mensaje
                                        </button>

                                        <% if (puedeOperar && "POSTULADO".equals(estPost)) { %>
                                        <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST" class="m-0">
                                            <input type="hidden" name="accion" value="cambiarEstadoPostulacion">
                                            <input type="hidden" name="idPostulacion" value="<%= p.getId() %>">
                                            <input type="hidden" name="estado" value="EN_REVISION">
                                            <button type="submit" class="btn btn-sm btn-outline-warning text-dark rounded-pill px-3">
                                                <i class="bi bi-hourglass-split me-1"></i>Marcar En Revisión
                                            </button>
                                        </form>
                                        <% } %>

                                        <% if (puedeOperar && esSeleccionado) { %>
                                            <% if (tieneEntrevistaNoCancelada && entrevistaActiva != null) { %>
                                            <button type="button" class="btn btn-sm btn-outline-info rounded-pill px-3"
                                                    data-id="<%= entrevistaActiva.getId() %>"
                                                    data-estudiante="<%= escaparHtml(entrevistaActiva.getEstudiante()) %>"
                                                    data-oferta="<%= escaparHtml(entrevistaActiva.getOferta()) %>"
                                                    data-fecha="<%= escaparHtml(entrevistaActiva.getFecha()) %>"
                                                    data-hora="<%= escaparHtml(entrevistaActiva.getHora()) %>"
                                                    data-modalidad="<%= escaparHtml(entrevistaActiva.getModalidad()) %>"
                                                    data-lugar="<%= escaparHtml(entrevistaActiva.getEnlaceLugar()) %>"
                                                    data-estado="<%= escaparHtml(entrevistaActiva.getEstado()) %>"
                                                    data-observaciones="<%= escaparHtml(entrevistaActiva.getObservaciones()) %>"
                                                    onclick="verDetalleEntrevistaEmpresa(this)">
                                                <i class="bi bi-calendar-check me-1"></i>Entrevista (<%= escaparHtml(entrevistaActiva.getEstado()) %>)
                                            </button>
                                            <% } else { %>
                                            <button type="button" class="btn btn-sm btn-primary rounded-pill px-3"
                                                    data-id-postulacion="<%= p.getId() %>"
                                                    data-bs-toggle="modal"
                                                    data-bs-target="#modalEntrevista"
                                                    onclick="abrirEntrevista(this.dataset.idPostulacion, 'postulantes')">
                                                <i class="bi bi-calendar-plus me-1"></i>Programar Entrevista
                                            </button>
                                            <% } %>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                    </div>
                </div>
            </section>

            <!-- ============================================================== -->
            <!-- SECCIÓN 4: HISTORIAL Y AGENDA DE ENTREVISTAS                   -->
            <!-- ============================================================== -->
            <section id="sec-entrevistas" class="dashboard-section <%= "entrevistas".equals(activeTab) ? "active" : "" %>">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                    <div>
                        <h2 class="h4 fw-bold text-dark mb-1">Entrevistas y Seguimiento</h2>
                        <p class="text-muted small mb-0">Gestiona citas programadas, actualiza fechas u horarios y consulta el historial completo.</p>
                    </div>
                </div>

                <!-- Mini KPIs de Entrevistas -->
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-4">
                        <div class="bg-white p-3 rounded-4 border shadow-sm d-flex justify-content-between align-items-center">
                            <div>
                                <div class="small text-muted fw-semibold">Programadas</div>
                                <div class="fs-3 fw-bold text-primary"><%= entProgramadasStat %></div>
                            </div>
                            <div class="rounded-circle bg-primary-subtle text-primary p-3"><i class="bi bi-calendar-event fs-4"></i></div>
                        </div>
                    </div>
                    <div class="col-12 col-sm-4">
                        <div class="bg-white p-3 rounded-4 border shadow-sm d-flex justify-content-between align-items-center">
                            <div>
                                <div class="small text-muted fw-semibold">Realizadas</div>
                                <div class="fs-3 fw-bold text-success"><%= entRealizadasStat %></div>
                            </div>
                            <div class="rounded-circle bg-success-subtle text-success p-3"><i class="bi bi-check-circle fs-4"></i></div>
                        </div>
                    </div>
                    <div class="col-12 col-sm-4">
                        <div class="bg-white p-3 rounded-4 border shadow-sm d-flex justify-content-between align-items-center">
                            <div>
                                <div class="small text-muted fw-semibold">Canceladas</div>
                                <div class="fs-3 fw-bold text-danger"><%= entCanceladasStat %></div>
                            </div>
                            <div class="rounded-circle bg-danger-subtle text-danger p-3"><i class="bi bi-x-circle fs-4"></i></div>
                        </div>
                    </div>
                </div>

                <!-- Filtro + Listado Historial de Entrevistas -->
                <div class="propath-card mb-0">
                    <div class="propath-card-header">
                        <h3 class="propath-card-title"><i class="bi bi-clock-history"></i><span>Historial de Entrevistas (<%= misEntrevistas.size() %>)</span></h3>
                        <div class="d-flex flex-wrap gap-2 align-items-center">
                            <div class="btn-group btn-group-sm" role="group" aria-label="Modo vista entrevistas empresa">
                                <button type="button" class="btn btn-primary" id="btnVistaListaEntEmp" onclick="cambiarVistaEntrevistasEmp('lista')">
                                    <i class="bi bi-list-ul me-1"></i>Lista
                                </button>
                                <button type="button" class="btn btn-outline-primary" id="btnVistaCalEntEmp" onclick="cambiarVistaEntrevistasEmp('calendario')">
                                    <i class="bi bi-calendar3 me-1"></i>Calendario
                                </button>
                            </div>
                            <div class="search-box-custom" style="max-width: 240px;">
                                <i class="bi bi-search search-icon"></i>
                                <input type="text" id="buscarEntrevistaEmpresa" class="form-control" placeholder="Buscar estudiante o puesto..." oninput="filtrarEntrevistasEmpresa()">
                            </div>
                            <select id="filtroEstadoEntrevistaEmpresa" class="form-select" style="width: auto;" onchange="filtrarEntrevistasEmpresa()">
                                <option value="TODAS">Todos los estados</option>
                                <option value="PROGRAMADA">Programadas</option>
                                <option value="REALIZADA">Realizadas</option>
                                <option value="CANCELADA">Canceladas</option>
                            </select>
                        </div>
                    </div>
                    <div class="propath-card-body">
                        <div id="contenedorCalendarioEntEmp" class="d-none mb-3">
                            <div id="calendarioEntrevistasEmp"></div>
                        </div>
                        <div id="contenedorListaEntEmp">
                        <% if (misEntrevistas.isEmpty()) { %>
                        <div class="text-center py-5 text-muted">
                            <i class="bi bi-calendar2-x fs-1 d-block mb-2"></i>
                            Aún no hay entrevistas registradas. Selecciona a un postulante desde la pestaña <strong>Postulantes</strong> para agendar su entrevista.
                        </div>
                        <% } else { %>
                        <div class="d-flex flex-column gap-3" id="listaEntrevistasEmpresa">
                            <% for (Entrevista en : misEntrevistas) {
                                String estEn = en.getEstado() != null ? en.getEstado().trim().toUpperCase() : "PROGRAMADA";
                                String horaFmt = (en.getHora() != null && en.getHora().length() >= 5) ? en.getHora().substring(0, 5) : en.getHora();
                            %>
                            <div class="p-3 border rounded-3 bg-light bg-opacity-50 entrevista-empresa-card"
                                 data-estado="<%= escaparHtml(estEn) %>"
                                 data-texto="<%= escaparHtml((en.getEstudiante() + " " + en.getOferta() + " " + en.getModalidad() + " " + en.getEnlaceLugar()).toLowerCase()) %>">
                                <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                                    <div>
                                        <div class="d-flex align-items-center gap-2 flex-wrap">
                                            <h4 class="h6 fw-bold text-dark mb-0"><%= escaparHtml(en.getEstudiante()) %></h4>
                                            <span class="badge-status <%= badgeEstadoEntrevista(estEn) %>"><%= escaparHtml(estEn) %></span>
                                            <span class="badge-modalidad"><i class="bi <%= "VIRTUAL".equalsIgnoreCase(en.getModalidad()) ? "bi-camera-video" : "bi-geo-alt" %> me-1"></i><%= escaparHtml(en.getModalidad()) %></span>
                                        </div>
                                        <div class="small text-muted mt-1">
                                            <i class="bi bi-briefcase me-1 text-primary"></i>Oferta: <strong><%= escaparHtml(en.getOferta()) %></strong>
                                            &bull; <i class="bi bi-calendar3 ms-1 me-1"></i><strong><%= escaparHtml(en.getFecha()) %></strong> a las <strong><%= escaparHtml(horaFmt) %></strong>
                                        </div>
                                    </div>
                                    <% if ("VIRTUAL".equalsIgnoreCase(en.getModalidad()) && en.getEnlaceLugar() != null && en.getEnlaceLugar().startsWith("http")) { %>
                                    <a href="<%= escaparHtml(en.getEnlaceLugar()) %>" target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-outline-primary rounded-pill px-3">
                                        <i class="bi bi-camera-video me-1"></i>Abrir reunión
                                    </a>
                                    <% } %>
                                </div>

                                <% if (en.getObservaciones() != null && !en.getObservaciones().trim().isEmpty()) { %>
                                <div class="small text-secondary bg-white border rounded p-2 mb-2">
                                    <i class="bi bi-chat-left-text me-1 text-primary"></i><strong>Observaciones:</strong> <%= escaparHtml(en.getObservaciones()) %>
                                </div>
                                <% } else if (!"VIRTUAL".equalsIgnoreCase(en.getModalidad()) && en.getEnlaceLugar() != null) { %>
                                <div class="small text-secondary mb-2">
                                    <i class="bi bi-geo-alt me-1 text-primary"></i><strong>Sede:</strong> <%= escaparHtml(en.getEnlaceLugar()) %>
                                </div>
                                <% } %>

                                <div class="d-flex flex-wrap gap-2 pt-2 border-top">
                                    <button type="button" class="btn btn-sm btn-outline-info rounded-pill px-3"
                                            data-id="<%= en.getId() %>"
                                            data-estudiante="<%= escaparHtml(en.getEstudiante()) %>"
                                            data-oferta="<%= escaparHtml(en.getOferta()) %>"
                                            data-fecha="<%= escaparHtml(en.getFecha()) %>"
                                            data-hora="<%= escaparHtml(en.getHora()) %>"
                                            data-modalidad="<%= escaparHtml(en.getModalidad()) %>"
                                            data-lugar="<%= escaparHtml(en.getEnlaceLugar()) %>"
                                            data-estado="<%= escaparHtml(estEn) %>"
                                            data-observaciones="<%= escaparHtml(en.getObservaciones()) %>"
                                            onclick="verDetalleEntrevistaEmpresa(this)">
                                        <i class="bi bi-eye me-1"></i>Ver detalle
                                    </button>
                                    <% if (puedeOperar) { %>
                                    <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEntrevista"
                                            data-id="<%= en.getId() %>"
                                            data-postulacion="<%= en.getIdPostulacion() %>"
                                            data-fecha="<%= escaparHtml(en.getFecha()) %>"
                                            data-hora="<%= escaparHtml(en.getHora()) %>"
                                            data-modalidad="<%= escaparHtml(en.getModalidad()) %>"
                                            data-lugar="<%= escaparHtml(en.getEnlaceLugar()) %>"
                                            data-estado="<%= escaparHtml(estEn) %>"
                                            data-observaciones="<%= escaparHtml(en.getObservaciones()) %>"
                                            onclick="editarEntrevista(this)">
                                        <i class="bi bi-pencil-square me-1"></i>Reprogramar / Editar
                                    </button>
                                    <% if ("PROGRAMADA".equals(estEn)) { %>
                                    <form action="${pageContext.request.contextPath}/empresa/entrevista" method="POST" class="m-0">
                                        <input type="hidden" name="accion" value="cambiarEstado">
                                        <input type="hidden" name="idEntrevista" value="<%= en.getId() %>">
                                        <input type="hidden" name="estado" value="REALIZADA">
                                        <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-3">
                                            <i class="bi bi-check2-circle me-1"></i>Marcar Realizada
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/empresa/entrevista" method="POST" class="m-0"
                                          onsubmit="event.preventDefault(); const f = this; mostrarModalConfirmacion('Cancelar Entrevista', '¿Seguro que deseas marcar esta entrevista como CANCELADA?', function(){ f.submit(); });">
                                        <input type="hidden" name="accion" value="cambiarEstado">
                                        <input type="hidden" name="idEntrevista" value="<%= en.getId() %>">
                                        <input type="hidden" name="estado" value="CANCELADA">
                                        <button type="submit" class="btn btn-sm btn-outline-warning text-dark rounded-pill px-3">
                                            <i class="bi bi-slash-circle me-1"></i>Cancelar
                                        </button>
                                    </form>
                                    <% } %>
                                    <form action="${pageContext.request.contextPath}/empresa/entrevista" method="POST" class="m-0"
                                          onsubmit="event.preventDefault(); const f = this; mostrarModalConfirmacion('Eliminar Entrevista', '¿Seguro que deseas eliminar definitivamente esta entrevista?', function(){ f.submit(); });">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="idEntrevista" value="<%= en.getId() %>">
                                        <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                            <i class="bi bi-trash me-1"></i>Eliminar
                                        </button>
                                    </form>
                                    <% } %>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                        </div>
                    </div>
                </div>
            </section>

            <!-- ============================================================== -->
            <!-- SECCIÓN 5: REPORTES Y ESTADÍSTICAS DE SELECCIÓN                -->
            <!-- ============================================================== -->
            <section id="sec-estadisticas" class="dashboard-section <%= "estadisticas".equals(activeTab) ? "active" : "" %>">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                    <div>
                        <h2 class="h4 fw-bold text-dark mb-1">Reportes y Estadísticas del Proceso de Selección</h2>
                        <p class="text-muted small mb-0">Indicadores de conversión, evaluación por etapa, desempeño de entrevistas y desglose por oferta.</p>
                    </div>
                </div>

                <!-- Indicadores de Tasa -->
                <div class="row g-4 mb-4">
                    <div class="col-12 col-md-4">
                        <div class="bg-white p-4 rounded-4 border shadow-sm h-100">
                            <div class="small text-muted fw-semibold mb-1">Tasa de Revisión / Respuesta</div>
                            <div class="fs-2 fw-bold text-primary mb-2"><%= tasaRevisionStat %>%</div>
                            <div class="propath-progress-track mb-2">
                                <div class="propath-progress-fill bg-primary" style="width: <%= tasaRevisionStat %>%"></div>
                            </div>
                            <div class="small text-muted"><%= enRevisionStat + seleccionadosStat + noSeleccionadosStat %> de <%= totalPostStat %> postulantes evaluados.</div>
                        </div>
                    </div>
                    <div class="col-12 col-md-4">
                        <div class="bg-white p-4 rounded-4 border shadow-sm h-100">
                            <div class="small text-muted fw-semibold mb-1">Tasa de Selección</div>
                            <div class="fs-2 fw-bold text-success mb-2"><%= tasaSeleccionStat %>%</div>
                            <div class="propath-progress-track mb-2">
                                <div class="propath-progress-fill bg-success" style="width: <%= tasaSeleccionStat %>%"></div>
                            </div>
                            <div class="small text-muted"><%= seleccionadosStat %> candidato(s) seleccionados frente a <%= totalVacantesActivas %> vacante(s) activa(s).</div>
                        </div>
                    </div>
                    <div class="col-12 col-md-4">
                        <div class="bg-white p-4 rounded-4 border shadow-sm h-100">
                            <div class="small text-muted fw-semibold mb-1">Efectividad de Entrevistas</div>
                            <div class="fs-2 fw-bold text-info mb-2"><%= tasaEntRealizadaStat %>%</div>
                            <div class="propath-progress-track mb-2">
                                <div class="propath-progress-fill bg-info" style="width: <%= tasaEntRealizadaStat %>%"></div>
                            </div>
                            <div class="small text-muted"><%= entRealizadasStat %> realizadas &bull; <%= entProgramadasStat %> por realizar &bull; <%= entCanceladasStat %> canceladas.</div>
                        </div>
                    </div>
                </div>

                <!-- Tabla Detallada por Oferta -->
                <div class="propath-card mb-0">
                    <div class="propath-card-header">
                        <h3 class="propath-card-title"><i class="bi bi-table"></i><span>Estadísticas por Oferta de Prácticas</span></h3>
                        <span class="badge bg-light text-secondary border rounded-pill px-3 py-2"><%= resumenOfertas.size() %> oferta(s)</span>
                    </div>
                    <div class="table-responsive">
                        <table class="table table-propath mb-0">
                            <thead>
                            <tr>
                                <th>Convocatoria</th>
                                <th>Estado</th>
                                <th class="text-center">Vacantes</th>
                                <th class="text-center">Postulantes</th>
                                <th class="text-center">Pendientes</th>
                                <th class="text-center">En Revisión</th>
                                <th class="text-center">Seleccionados</th>
                                <th class="text-center">No Selec.</th>
                                <th class="text-center">Entrevistas</th>
                                <th class="text-center">Conv. %</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% if (resumenOfertas.isEmpty()) { %>
                            <tr>
                                <td colspan="10" class="text-center py-4 text-muted">No hay ofertas registradas para generar estadísticas.</td>
                            </tr>
                            <% } else {
                                for (Map<String, Object> r : resumenOfertas) {
                                    long totP = getLongStat(r, "totalPostulaciones");
                                    long selP = getLongStat(r, "seleccionados");
                                    long entP = getLongStat(r, "entProgramadas");
                                    long entR = getLongStat(r, "entRealizadas");
                                    double conv = totP > 0 ? Math.round((selP * 1000.0) / totP) / 10.0 : 0.0;
                                    String estR = String.valueOf(r.get("estado"));
                            %>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark"><%= escaparHtml(String.valueOf(r.get("titulo"))) %></div>
                                    <div class="small text-muted">Límite: <%= escaparHtml(String.valueOf(r.get("fechaLimite"))) %></div>
                                </td>
                                <td><span class="badge <%= badgeEstadoOferta(estR) %> border rounded-pill"><%= escaparHtml(estR) %></span></td>
                                <td class="text-center fw-semibold"><%= getLongStat(r, "vacantes") %></td>
                                <td class="text-center fw-bold text-primary"><%= totP %></td>
                                <td class="text-center"><%= getLongStat(r, "postulados") %></td>
                                <td class="text-center text-warning fw-semibold"><%= getLongStat(r, "enRevision") %></td>
                                <td class="text-center text-success fw-bold"><%= selP %></td>
                                <td class="text-center text-danger"><%= getLongStat(r, "noSeleccionados") %></td>
                                <td class="text-center small"><%= entR %> real. / <%= entP %> prog.</td>
                                <td class="text-center fw-bold"><%= conv %>%</td>
                            </tr>
                            <% } } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>

            <!-- ============================================================== -->
            <!-- SECCIÓN 6: SOPORTE CON EL ADMINISTRADOR                       -->
            <!-- ============================================================== -->
            <section id="sec-soporte" class="dashboard-section <%= "soporte".equals(activeTab) ? "active" : "" %>">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                    <div>
                        <h2 class="h4 fw-bold text-dark mb-1">Mesa de Ayuda y Soporte Institucional</h2>
                        <p class="text-muted small mb-0">Comunícate directamente con la administración de PROPATH para resolver consultas, incidencias o solicitudes corporativas.</p>
                    </div>
                    <button type="button" class="btn btn-primary rounded-pill px-4 fw-semibold" data-bs-toggle="modal" data-bs-target="#modalNuevoTicketSoporte">
                        <i class="bi bi-plus-circle me-1"></i>Crear Nueva Consulta
                    </button>
                </div>

                <div class="row g-4">
                    <!-- Lista de Conversaciones de Soporte -->
                    <div class="col-12 col-lg-5">
                        <div class="propath-card mb-0 h-100">
                            <div class="propath-card-header">
                                <h3 class="propath-card-title"><i class="bi bi-chat-left-quote-fill"></i><span>Mis Consultas</span></h3>
                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill" onclick="cargarConversacionesSoporteEmpresa()">
                                    <i class="bi bi-arrow-clockwise"></i>
                                </button>
                            </div>
                            <div class="propath-card-body p-0">
                                <div class="list-group list-group-flush" id="listaTicketsSoporteEmpresa">
                                    <div class="text-center py-5 text-muted">
                                        <div class="spinner-border spinner-border-sm text-primary mb-2" role="status"></div>
                                        <div>Cargando consultas de soporte...</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Panel de Conversación Activa con Admin -->
                    <div class="col-12 col-lg-7">
                        <div class="propath-card mb-0 h-100 d-flex flex-column" id="panelChatSoporteEmpresa">
                            <div class="propath-card-header d-flex justify-content-between align-items-center">
                                <div>
                                    <h3 class="propath-card-title mb-0" id="soporteTituloActivo"><i class="bi bi-headset"></i><span>Selecciona una consulta</span></h3>
                                    <span class="small text-muted" id="soporteSubtituloActivo">Conversación oficial con Administrador</span>
                                </div>
                                <span class="badge bg-secondary rounded-pill px-3 py-1" id="soporteEstadoBadge">—</span>
                            </div>
                            <div class="propath-card-body flex-grow-1 p-3 overflow-auto" id="cajaMensajesSoporteEmpresa" style="min-height: 380px; max-height: 480px; background-color: #f8fafc;">
                                <div class="text-center py-5 text-muted">
                                    <i class="bi bi-chat-square-dots fs-1 d-block mb-2 text-secondary opacity-50"></i>
                                    Selecciona una consulta del listado para ver el historial y responder.
                                </div>
                            </div>
                            <div class="p-3 border-top bg-white">
                                <form id="formEnviarMensajeSoporte" onsubmit="enviarMensajeSoporteEmpresa(event)">
                                    <input type="hidden" id="soporteConversacionIdActiva" value="">
                                    <div class="input-group">
                                        <textarea class="form-control" id="soporteInputTexto" rows="1" placeholder="Escribe un mensaje para el administrador..." disabled required></textarea>
                                        <button class="btn btn-primary px-4" type="submit" id="btnEnviarSoporteEmpresa" disabled>
                                            <i class="bi bi-send-fill"></i>
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </section>

            <%@include file="/includes/seccion-mi-actividad.jsp"%>
        </div>
    </main>
</div>

<!-- ====================================================================== -->
<!-- MODALES                                                                -->
<!-- ====================================================================== -->

<!-- Modal Evaluación del Postulante -->
<div class="modal fade" id="modalEvaluacion" tabindex="-1" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered modal-lg modal-dialog-scrollable">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title"><i class="bi bi-file-earmark-person me-2"></i>Evaluación del Postulante</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <div class="modal-body modal-body-propath">
                <div class="card border-0 bg-light p-3 mb-3 rounded-3">
                    <div class="d-flex justify-content-between align-items-start flex-wrap gap-3 mb-2">
                        <div class="d-flex align-items-center gap-3">
                            <!-- Avatar / Foto de Perfil PNG del estudiante en Evaluación -->
                            <div class="flex-shrink-0">
                                <div class="rounded-circle overflow-hidden shadow-sm border border-2 border-primary position-relative d-block"
                                     style="width: 58px; height: 58px; background-color: #f1f5f9;">
                                    <img id="evaluacionFotoImg" src="" alt="Foto" class="rounded-circle d-none" style="width: 100%; height: 100%; object-fit: cover; object-position: center; display: block;">
                                    <div id="evaluacionAvatarFallback" class="w-100 h-100 rounded-circle bg-dark text-white d-flex align-items-center justify-content-center fs-4">
                                        <i class="bi bi-person-fill"></i>
                                    </div>
                                </div>
                            </div>
                            <div>
                                <h5 class="fw-bold mb-1 text-dark" id="evaluacionEstudiante">Cargando postulante...</h5>
                                <div class="text-secondary small d-flex flex-wrap gap-3 mt-1">
                                    <span><i class="bi bi-envelope me-1 text-primary"></i><span id="evaluacionCorreo">—</span></span>
                                    <span><i class="bi bi-bank me-1 text-primary"></i><span id="evaluacionUniversidad">—</span></span>
                                    <span><i class="bi bi-mortarboard me-1 text-primary"></i><span id="evaluacionCarrera">—</span></span>
                                    <span><i class="bi bi-bookmark me-1 text-primary"></i>Ciclo <span id="evaluacionCiclo">—</span></span>
                                    <span><i class="bi bi-telephone me-1 text-primary"></i><span id="evaluacionTelefono">—</span></span>
                                </div>
                            </div>
                        </div>
                        <span class="badge bg-primary rounded-pill px-3 py-2" id="evaluacionEstado">POSTULADO</span>
                    </div>
                    <div class="pt-2 border-top small text-muted d-flex justify-content-between flex-wrap gap-2">
                        <span><i class="bi bi-briefcase me-1 text-secondary"></i><strong id="evaluacionOferta">—</strong></span>
                        <span><i class="bi bi-calendar-event me-1 text-secondary"></i>Postulación: <span id="evaluacionFecha">—</span></span>
                    </div>
                </div>

                <div id="evaluacionMotivoRechazoBox" class="alert alert-danger small mb-3" style="display:none;">
                    <strong>Motivo de rechazo registrado:</strong> <span id="evaluacionMotivoRechazoTexto"></span>
                </div>

                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-file-earmark-pdf me-2 text-danger"></i>Currículum Vitae y Documentos</h6>
                </div>
                <div id="evaluacionCV" class="mb-3 p-2 border rounded bg-white">
                    <span class="text-muted small">Cargando CV...</span>
                </div>
                <div id="evaluacionDocsAdicionales" class="mb-4"></div>

                <h6 class="fw-bold mb-2 text-dark"><i class="bi bi-patch-question me-2 text-info"></i>Cuestionario de Postulación (12 Preguntas y Respuestas)</h6>
                <div id="evaluacionRespuestas" class="mb-2">
                    <span class="text-muted small">Cargando respuestas...</span>
                </div>
            </div>
            <div class="modal-footer bg-light border-0 d-flex justify-content-between flex-wrap gap-2">
                <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST" class="d-flex flex-wrap gap-2">
                    <input type="hidden" name="accion" value="cambiarEstadoPostulacion">
                    <input type="hidden" name="idPostulacion" id="evaluacionIdPostulacion">
                    <button type="submit" name="estado" value="EN_REVISION" id="btnEvalRevision" class="btn btn-warning text-dark rounded-pill px-3">
                        <i class="bi bi-hourglass-split me-1"></i>En Revisión
                    </button>
                    <button type="submit" name="estado" value="SELECCIONADO" id="btnEvalSeleccionar" class="btn btn-success rounded-pill px-3">
                        <i class="bi bi-check2-circle me-1"></i>Seleccionar
                    </button>
                    <button type="button" id="btnEvalRechazar" class="btn btn-danger rounded-pill px-3" onclick="abrirModalRechazo()">
                        <i class="bi bi-x-circle me-1"></i>Rechazar
                    </button>
                </form>
                <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cerrar</button>
            </div>
        </div>
    </div>
</div>

<!-- Modal Rechazar Postulante -->
<div class="modal fade" id="modalRechazo" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST">
                <div class="modal-header modal-header-propath">
                    <h5 class="modal-title"><i class="bi bi-x-circle me-2"></i>Rechazar Postulante</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body modal-body-propath">
                    <p class="small text-secondary">Escribe un motivo constructivo que podrá consultar el estudiante en su historial.</p>
                    <input type="hidden" name="accion" value="cambiarEstadoPostulacion">
                    <input type="hidden" name="estado" value="NO_SELECCIONADO">
                    <input type="hidden" name="idPostulacion" id="rechazoIdPostulacion">
                    <textarea name="motivoRechazo" class="form-control" maxlength="1000" rows="4"
                              placeholder="Ej. Buscamos disponibilidad horaria en turno mañana..." required></textarea>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-danger rounded-pill px-4">Confirmar Rechazo</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Programar / Editar Entrevista -->
<div class="modal fade" id="modalEntrevista" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <form action="${pageContext.request.contextPath}/empresa/entrevista" method="POST" id="formModalEntrevista" onsubmit="sincronizarLugarFinal(); return true;">
                <div class="modal-header modal-header-propath">
                    <h5 class="modal-title" id="modalEntrevistaTitulo"><i class="bi bi-calendar-plus me-2"></i>Programar Entrevista</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body modal-body-propath">
                    <input type="hidden" name="accion" id="entrevistaAccion" value="crear">
                    <input type="hidden" name="idPostulacion" id="entrevistaPostulacion">
                    <input type="hidden" name="idEntrevista" id="entrevistaId">
                    <input type="hidden" name="redirectTab" id="entrevistaRedirectTab" value="entrevistas">

                    <div class="row g-3">
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Fecha *</label>
                            <input type="date" name="fecha" id="entrevistaFecha" class="form-control" required>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Hora *</label>
                            <input type="time" name="hora" id="entrevistaHora" class="form-control" required>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Modalidad *</label>
                            <select name="modalidad" id="entrevistaModalidad" class="form-select" onchange="cambiarModalidadEntrevista()">
                                <option value="VIRTUAL">Virtual</option>
                                <option value="PRESENCIAL">Presencial</option>
                            </select>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Estado</label>
                            <select name="estado" id="entrevistaEstado" class="form-select">
                                <option value="PROGRAMADA">Programada</option>
                                <option value="REALIZADA">Realizada</option>
                                <option value="CANCELADA">Cancelada</option>
                            </select>
                        </div>
                        <div class="col-12" id="boxEnlaceVirtual">
                            <label class="form-label small fw-semibold" id="entrevistaLugarLabel">Enlace de reunión virtual *</label>
                            <input type="url" name="enlaceLugarVirtual" id="entrevistaLugarVirtual" class="form-control" placeholder="https://meet.google.com/..." maxlength="500">
                            <small class="text-muted">Introduce el enlace de Google Meet, Zoom o Microsoft Teams para la entrevista.</small>
                        </div>
                        <div class="col-12 d-none" id="boxLugarPresencial">
                            <label class="form-label small fw-semibold">Ubicación y Sede Presencial *</label>
                            <div class="input-group mb-2">
                                <input type="text" id="buscadorDireccionMapa" class="form-control" placeholder="Buscar dirección, sede o referencia en el mapa...">
                                <button type="button" class="btn btn-outline-secondary" onclick="buscarDireccionEnMapa()">
                                    <i class="bi bi-search me-1"></i>Buscar
                                </button>
                            </div>
                            <div class="mb-2">
                                <input type="text" id="entrevistaLugarTexto" class="form-control" placeholder="Nombre del lugar o dirección física (ej: Av. Javier Prado Este 123, San Isidro)">
                            </div>
                            <div id="mapaEntrevistaEmpresa" style="height: 240px; border-radius: 8px; border: 1px solid #cbd5e1;" class="mb-2"></div>
                            <small class="text-muted d-block"><i class="bi bi-info-circle me-1"></i>Puedes buscar una dirección o hacer clic directamente en el mapa para marcar el punto exacto.</small>
                        </div>
                        <!-- Campo hidden que se envía al backend manteniendo compatibilidad -->
                        <input type="hidden" name="enlaceLugar" id="entrevistaLugar" value="">
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Observaciones / Indicaciones</label>
                            <textarea name="observaciones" id="entrevistaObservaciones" class="form-control" maxlength="1000" rows="3" placeholder="Indicaciones previas para el candidato o comentarios tras la entrevista..."></textarea>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0 d-flex justify-content-between flex-wrap gap-2">
                    <button type="button" class="btn btn-sm btn-outline-success rounded-pill px-3" id="btnModalMarcarRealizada" style="display:none;" onclick="marcarRealizadaDesdeModal()">
                        <i class="bi bi-check2-circle me-1"></i>Marcar como Realizada
                    </button>
                    <div class="d-flex gap-2 ms-auto">
                        <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-primary rounded-pill px-4">Guardar Entrevista</button>
                    </div>
                </div>
            </form>
            <form id="formMarcarRealizadaModal" action="${pageContext.request.contextPath}/empresa/entrevista" method="POST" style="display:none;">
                <input type="hidden" name="accion" value="cambiarEstado">
                <input type="hidden" name="idEntrevista" id="realizadaModalIdEntrevista">
                <input type="hidden" name="estado" value="REALIZADA">
            </form>
        </div>
    </div>
</div>

<!-- Modal Editar Oferta -->
<div class="modal fade" id="modalEditarOferta" tabindex="-1" aria-labelledby="modalEditarOfertaLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h2 class="modal-title h5" id="modalEditarOfertaLabel"><i class="bi bi-pencil-square me-2"></i>Editar Oferta de Prácticas</h2>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <form action="${pageContext.request.contextPath}/empresa/oferta" method="POST">
                <input type="hidden" name="accion" value="actualizar">
                <input type="hidden" name="id" id="editOfertaId">
                <div class="modal-body modal-body-propath">
                    <div class="row g-3">
                        <div class="col-12 col-md-6">
                            <label class="form-label small fw-semibold">Título de la Convocatoria *</label>
                            <input type="text" class="form-control" name="titulo" id="editOfertaTitulo" maxlength="150" required>
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label small fw-semibold">Carrera Profesional *</label>
                            <input type="text" class="form-control" name="carrera" id="editOfertaCarrera" maxlength="150" required>
                            <div class="mt-2">
                                <label class="form-label small fw-semibold text-muted d-block mb-1">
                                    <i class="bi bi-tags me-1"></i>Vincular carreras del catálogo (Selección múltiple):
                                </label>
                                <div class="d-flex flex-wrap gap-1 p-2 border rounded bg-light" style="max-height: 120px; overflow-y: auto;">
                                    <% for (Carrera car : listaCarrerasEmp) { %>
                                    <div class="form-check form-check-inline m-1">
                                        <input class="form-check-input check-carrera-edit" type="checkbox" name="carrerasSeleccionadas"
                                               value="<%= car.getId() %>" id="chkCarE_<%= car.getId() %>" data-nombre="<%= escaparHtml(car.getNombre()) %>"
                                               onchange="actualizarTextoCarreraEdit()">
                                        <label class="form-check-label small" for="chkCarE_<%= car.getId() %>">
                                            <%= escaparHtml(car.getNombre()) %>
                                        </label>
                                    </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-md-4">
                            <label class="form-label small fw-semibold">Modalidad</label>
                            <select class="form-select" name="modalidad" id="editOfertaModalidad">
                                <option value="PRESENCIAL">Presencial</option>
                                <option value="HIBRIDA">Híbrida</option>
                                <option value="VIRTUAL">Virtual / Remota</option>
                            </select>
                        </div>
                        <div class="col-12 col-md-4">
                            <label class="form-label small fw-semibold">Vacantes Disponibles *</label>
                            <input type="number" class="form-control" name="vacantes" id="editOfertaVacantes" min="1" max="100" required>
                        </div>
                        <div class="col-12 col-md-4">
                            <label class="form-label small fw-semibold">Fecha Límite *</label>
                            <input type="date" class="form-control" name="fechaLimite" id="editOfertaFecha" required>
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label small fw-semibold">Ubicación / Distrito</label>
                            <input type="text" class="form-control" name="ubicacion" id="editOfertaUbicacion" maxlength="150">
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label small fw-semibold">Subvención Económica (Opcional)</label>
                            <div class="input-group">
                                <span class="input-group-text">S/</span>
                                <input type="number" class="form-control" name="remuneracion" id="editOfertaRemuneracion" min="0" step="0.01">
                            </div>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Estado Actual</label>
                            <input type="text" class="form-control" id="editOfertaEstado" readonly>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Descripción</label>
                            <textarea class="form-control" name="descripcion" id="editOfertaDescripcion" rows="2" required></textarea>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Requisitos</label>
                            <textarea class="form-control" name="requisitos" id="editOfertaRequisitos" rows="3"></textarea>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary rounded-pill px-4"><i class="bi bi-check2 me-1"></i>Guardar Cambios</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Editar Perfil Empresa -->
<div class="modal fade" id="modalEditarPerfilEmpresa" tabindex="-1" aria-labelledby="modalEditarPerfilEmpresaLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h2 class="modal-title h5" id="modalEditarPerfilEmpresaLabel"><i class="bi bi-building-gear me-2"></i>Actualizar Mi Empresa</h2>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <form id="formEditarPerfilEmpresa" action="${pageContext.request.contextPath}/empresa/oferta" method="POST">
                <input type="hidden" name="accion" value="actualizarPerfilEmpresa">
                <div class="modal-body modal-body-propath">
                    <div class="row g-3">
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Nombres del Representante *</label>
                            <input type="text" class="form-control" name="representanteNombre"
                                   value="<%= escaparHtml((miEmpresa != null && miEmpresa.getRepresentanteNombre() != null && !miEmpresa.getRepresentanteNombre().isEmpty()) ? miEmpresa.getRepresentanteNombre() : usuario.getNombre()) %>" required>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Apellidos del Representante *</label>
                            <input type="text" class="form-control" name="representanteApellidos"
                                   value="<%= escaparHtml((miEmpresa != null && miEmpresa.getRepresentanteApellidos() != null && !miEmpresa.getRepresentanteApellidos().isEmpty()) ? miEmpresa.getRepresentanteApellidos() : usuario.getApellidos()) %>" required>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Correo Electrónico *</label>
                            <input type="email" class="form-control" id="correoPerfilEmpresa" name="correo"
                                   data-correo-actual="<%= escaparHtml(usuario.getCorreo()) %>"
                                   value="<%= escaparHtml(usuario.getCorreo()) %>" autocomplete="email" required>
                            <button type="button" class="btn btn-primary d-none fw-semibold mt-2" id="btnValidarCorreoEmpresa">
                                <i class="bi bi-patch-check me-1"></i> VALIDAR CORREO
                            </button>
                            <div class="d-none mt-1 small text-success fw-semibold" id="estadoCorreoEmpresa">
                                <i class="bi bi-check-circle-fill me-1"></i> Correo verificado correctamente
                            </div>
                        </div>
                        <div class="col-12 pt-2 border-top">
                            <div class="small fw-bold text-secondary mb-2"><i class="bi bi-shield-lock me-1"></i>Cambio de Contraseña (Opcional)</div>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold text-secondary">Nueva Contraseña</label>
                            <input type="password" class="form-control" name="contrasena" placeholder="Mínimo 8 caracteres" minlength="8">
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold text-secondary">Confirmar Nueva Contraseña</label>
                            <input type="password" class="form-control" name="confirmarContrasena" placeholder="Repite la contraseña" minlength="8">
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Razón Social *</label>
                            <input type="text" class="form-control" name="razonSocial" value="<%= escaparHtml(razon) %>" required>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">RUC (11 dígitos) *</label>
                            <input type="text" class="form-control" name="ruc" value="<%= miEmpresa != null ? escaparHtml(miEmpresa.getRuc()) : "" %>" pattern="[0-9]{11}" maxlength="11" inputmode="numeric" required>
                        </div>
                        <div class="col-sm-6">
                            <label class="form-label small fw-semibold">Celular</label>
                            <input type="text" class="form-control" name="telefono" value="<%= miEmpresa != null ? escaparHtml(miEmpresa.getTelefono()) : "" %>">
                        </div>
                        <div class="col-12">
                            <div class="d-flex justify-content-between align-items-center mb-1 flex-wrap gap-1">
                                <label class="form-label small fw-semibold mb-0">Dirección</label>
                                <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-0" style="font-size: 0.78rem;" onclick="abrirModalMapaEdicionEmpresa()">
                                    <i class="bi bi-geo-alt-fill me-1"></i>Seleccionar ubicación en el mapa
                                </button>
                            </div>
                            <input type="text" class="form-control" id="direccionEmpresaEdicion" name="direccion" value="<%= miEmpresa != null ? escaparHtml(miEmpresa.getDireccion()) : "" %>">
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Descripción Corporativa</label>
                            <textarea class="form-control" name="descripcion" rows="2"><%= miEmpresa != null ? escaparHtml(miEmpresa.getDescripcion()) : "" %></textarea>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0 d-flex justify-content-between">
                    <button type="button" class="btn btn-outline-danger rounded-pill px-3"
                            onclick="mostrarModalConfirmacion('Dar de baja empresa', '¿Seguro que deseas solicitar la baja de tu cuenta corporativa?', function() { document.getElementById('formBajaEmpresa').submit(); });">
                        <i class="bi bi-person-x me-1"></i>Dar de baja
                    </button>
                    <div class="d-flex gap-2">
                        <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" id="btnGuardarPerfilEmpresa" class="btn btn-primary rounded-pill px-4"><i class="bi bi-check2 me-1"></i>Guardar Cambios</button>
                    </div>
                </div>
            </form>
            <form id="formBajaEmpresa" action="${pageContext.request.contextPath}/empresa/oferta" method="POST" style="display:none;">
                <input type="hidden" name="accion" value="darDeBaja">
            </form>
        </div>
    </div>
</div>

<!-- =========================================================================
     MODAL SELECTOR DE UBICACIÓN EN MAPA (EDICIÓN PERFIL EMPRESA)
     ========================================================================= -->
<div class="modal fade" id="modalMapaEdicionEmpresa" tabindex="-1" aria-labelledby="modalMapaEdicionLabel" aria-hidden="true" style="z-index: 1065;">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content modal-content-propath shadow border-0 rounded-4 overflow-hidden">
            <div class="modal-header bg-light border-bottom p-3">
                <h5 class="modal-title h6 mb-0 text-dark fw-bold" id="modalMapaEdicionLabel">
                    <i class="bi bi-geo-alt-fill me-2 text-primary"></i>Actualizar Ubicación de la Empresa
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <div class="modal-body p-3">
                <p class="small text-muted mb-2">Busca una dirección o haz clic directamente en el mapa para actualizar la ubicación física de tu sede principal.</p>
                
                <div class="input-group mb-2">
                    <input type="text" id="buscadorMapaEdicion" class="form-control" placeholder="Buscar dirección, distrito o avenida (ej: Av. República de Panamá 3500, San Isidro)">
                    <button type="button" class="btn btn-outline-primary px-3" onclick="buscarDireccionEnMapaEdicion()">
                        <i class="bi bi-search me-1"></i>Buscar
                    </button>
                </div>

                <div id="mapaEdicionEmpresa" style="height: 350px; border-radius: 10px; border: 1px solid #cbd5e1;" class="mb-2"></div>
                
                <div class="p-2 rounded bg-light border">
                    <label class="small text-secondary fw-semibold d-block mb-1">Dirección seleccionada:</label>
                    <input type="text" id="direccionTemporalEdicion" class="form-control form-control-sm bg-white" placeholder="Haz clic en el mapa para capturar la dirección...">
                    <small class="text-muted d-block mt-1" style="font-size: 0.75rem;">
                        <i class="bi bi-info-circle me-1"></i>Puedes ajustar la ubicación arrastrando el marcador o haciendo clic en cualquier parte del mapa.
                    </small>
                </div>
            </div>
            <div class="modal-footer bg-light border-top p-3 d-flex justify-content-between">
                <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                <button type="button" class="btn btn-primary rounded-pill px-4" onclick="confirmarUbicacionEdicion()">
                    <i class="bi bi-check-circle-fill me-1"></i>Confirmar ubicación
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Modal Chat de Postulación (Empresa <-> Estudiante) -->
<div class="modal fade" id="modalChatPostulacionEmpresa" tabindex="-1" aria-labelledby="modalChatPostulacionEmpresaLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath d-flex justify-content-between align-items-center">
                <div>
                    <h5 class="modal-title h6 mb-0" id="modalChatPostulacionEmpresaLabel">
                        <i class="bi bi-chat-dots-fill me-2 text-primary"></i>Mensajes con <span id="chatPostEstudianteNombre" class="fw-bold"></span>
                    </h5>
                    <div class="small text-muted" id="chatPostOfertaTitulo"></div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge rounded-pill" id="chatPostEstadoBadge">—</span>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
            </div>
            <div class="modal-body p-0">
                <!-- Banner de Alerta / Restricción de Regla de Primer Mensaje o Rechazo -->
                <div id="chatPostAlertaRegla" class="alert alert-info border-0 rounded-0 m-0 py-2 px-3 small d-none">
                    <i class="bi bi-info-circle me-1"></i><span id="chatPostAlertaTexto"></span>
                </div>

                <!-- Historial de Mensajes -->
                <div id="chatPostMensajesContainer" class="p-3 overflow-auto" style="min-height: 320px; max-height: 420px; background-color: #f8fafc;">
                    <div class="text-center py-5 text-muted">
                        <div class="spinner-border spinner-border-sm text-primary mb-2" role="status"></div>
                        <div>Cargando conversación...</div>
                    </div>
                </div>

                <!-- Input y Envío -->
                <div class="p-3 border-top bg-white">
                    <form id="formChatPostulacionEmpresa" onsubmit="enviarMensajeChatPostulacionEmpresa(event)">
                        <input type="hidden" id="chatPostIdPostulacion" value="">
                        <div class="input-group">
                            <textarea class="form-control" id="chatPostInputMensaje" rows="1" maxlength="2000"
                                      placeholder="Escribe un mensaje para el candidato..." required></textarea>
                            <button class="btn btn-primary px-4 fw-semibold" type="submit" id="btnChatPostEnviar">
                                <i class="bi bi-send-fill me-1"></i>Enviar
                            </button>
                        </div>
                        <div class="form-text small mt-1 text-muted" id="chatPostInfoReglaTexto">
                            * Si la postulación está en revisión o seleccionada, la comunicación es fluida.
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modal Crear Nuevo Ticket de Soporte con Admin -->
<div class="modal fade" id="modalNuevoTicketSoporte" tabindex="-1" aria-labelledby="modalNuevoTicketSoporteLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <form id="formCrearTicketSoporte" onsubmit="crearTicketSoporteEmpresa(event)">
                <div class="modal-header modal-header-propath">
                    <h5 class="modal-title h6 mb-0" id="modalNuevoTicketSoporteLabel">
                        <i class="bi bi-headset me-2 text-primary"></i>Nueva Consulta a Soporte PROPATH
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body modal-body-propath">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Asunto de la consulta *</label>
                        <input type="text" class="form-control" id="soporteNuevoAsunto" maxlength="200"
                               placeholder="Ej. Duda con publicación de vacantes / Validación de RUC" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Detalle del mensaje *</label>
                        <textarea class="form-control" id="soporteNuevoMensaje" rows="4" maxlength="2000"
                                  placeholder="Describe de forma clara tu requerimiento, duda o problema..." required></textarea>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary rounded-pill px-4 fw-semibold" id="btnCrearTicketSoporte">
                        <i class="bi bi-send me-1"></i>Enviar Consulta
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Detalle Oferta Empresa -->
<div class="modal fade" id="modalDetalleOfertaEmpresa" tabindex="-1" aria-labelledby="modalDetalleOfertaEmpresaLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg modal-dialog-scrollable">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title" id="modalDetalleOfertaEmpresaLabel"><i class="bi bi-briefcase me-2"></i>Detalle de la Convocatoria</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <div class="modal-body modal-body-propath">
                <div class="card border-0 bg-light p-3 mb-3 rounded-3">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <span class="badge bg-primary-subtle text-primary mb-1" id="detOfrCarrera">—</span>
                            <h4 class="h5 fw-bold text-dark mb-1" id="detOfrTitulo">—</h4>
                            <div class="small text-muted"><i class="bi bi-building me-1"></i><span id="detOfrEmpresa">—</span></div>
                        </div>
                        <span class="badge-status badge-activo" id="detOfrEstado">ACTIVA</span>
                    </div>
                </div>
                <div class="row g-3 mb-3">
                    <div class="col-sm-6 col-md-4"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Modalidad</span><strong class="text-dark small" id="detOfrModalidad">—</strong></div></div>
                    <div class="col-sm-6 col-md-4"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Vacantes</span><strong class="text-dark small" id="detOfrVacantes">—</strong></div></div>
                    <div class="col-sm-6 col-md-4"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Subvención</span><strong class="text-dark small" id="detOfrRemuneracion">—</strong></div></div>
                    <div class="col-sm-6 col-md-4"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Ubicación</span><strong class="text-dark small" id="detOfrUbicacion">—</strong></div></div>
                    <div class="col-sm-6 col-md-4"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Publicado</span><strong class="text-dark small" id="detOfrPublicacion">—</strong></div></div>
                    <div class="col-sm-6 col-md-4"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Fecha Límite</span><strong class="text-danger small" id="detOfrFechaLimite">—</strong></div></div>
                </div>
                <div class="mb-3">
                    <h6 class="fw-bold text-dark small mb-1">Descripción del Puesto</h6>
                    <div class="p-3 border rounded bg-white text-secondary small" id="detOfrDescripcion" style="white-space:pre-wrap;">—</div>
                </div>
                <div>
                    <h6 class="fw-bold text-dark small mb-1">Requisitos y Competencias</h6>
                    <div class="p-3 border rounded bg-white text-secondary small" id="detOfrRequisitos" style="white-space:pre-wrap;">—</div>
                </div>
            </div>
            <div class="modal-footer bg-light border-0">
                <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cerrar</button>
            </div>
        </div>
    </div>
</div>

<!-- Modal Detalle Entrevista Empresa -->
<div class="modal fade" id="modalDetalleEntrevistaEmpresa" tabindex="-1" aria-labelledby="modalDetalleEntrevistaEmpresaLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title" id="modalDetalleEntrevistaEmpresaLabel"><i class="bi bi-calendar2-check me-2"></i>Detalle de la Entrevista</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <div class="modal-body modal-body-propath">
                <div class="card border-0 bg-light p-3 mb-3 rounded-3">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <span class="text-muted small d-block">Postulante Convocado</span>
                            <h5 class="fw-bold mb-1 text-dark" id="detEntEstudiante">—</h5>
                            <span class="small text-muted"><i class="bi bi-briefcase me-1"></i><strong id="detEntOferta">—</strong></span>
                        </div>
                        <span class="badge-status badge-activo" id="detEntEstado">PROGRAMADA</span>
                    </div>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-6"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Fecha</span><strong class="text-dark small" id="detEntFecha">—</strong></div></div>
                    <div class="col-6"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Hora</span><strong class="text-dark small" id="detEntHora">—</strong></div></div>
                    <div class="col-12"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block">Modalidad</span><strong class="text-dark small" id="detEntModalidad">—</strong></div></div>
                    <div class="col-12"><div class="p-2 border rounded bg-white"><span class="text-muted small d-block" id="detEntLugarLabel">Lugar o Enlace</span><div class="small mt-1" id="detEntLugar">—</div></div></div>
                    <div class="col-12 d-none" id="boxMapaEmpresaDetalle">
                        <div id="mapaEntrevistaEmpresaDetalle" style="height: 220px; border-radius: 8px; border: 1px solid #cbd5e1;" class="mb-2"></div>
                        <div id="btnAbrirGoogleMapsEmp" class="text-end"></div>
                    </div>
                </div>
                <div>
                    <span class="text-muted small d-block mb-1">Observaciones</span>
                    <div class="p-2 border rounded bg-white text-secondary small" id="detEntObservaciones">—</div>
                </div>
            </div>
            <div class="modal-footer bg-light border-0">
                <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cerrar</button>
            </div>
        </div>
    </div>
</div>

<script>
const HOY_ISO = "<%= hoyIso %>";
const PUEDE_OPERAR = <%= puedeOperar %>;

function cambiarSeccionEmpresa(seccion) {
    document.querySelectorAll('.dashboard-section').forEach(s => s.classList.remove('active'));
    const target = document.getElementById('sec-' + seccion);
    if (target) target.classList.add('active');

    document.querySelectorAll('#empresaSidebarNav .btn-nav-section').forEach(btn => {
        btn.classList.toggle('active', btn.getAttribute('data-section') === seccion);
    });

    const sidebar = document.querySelector('.admin-sidebar');
    const backdrop = document.querySelector('.sidebar-backdrop');
    if (sidebar) sidebar.classList.remove('show');
    if (backdrop) backdrop.classList.remove('show');

    if (window.history && window.history.replaceState) {
        const url = new URL(window.location.href);
        url.searchParams.set('tab', seccion);
        window.history.replaceState({}, '', url.toString());
    }
}

function verPostulantesDeOferta(idOferta) {
    const sel = document.getElementById('filtroOfertaPostulantes');
    if (sel) sel.value = String(idOferta);
    const estSel = document.getElementById('filtroEstadoPostulantes');
    if (estSel) estSel.value = 'TODOS';
    filtrarPostulantesEmpresa();
    cambiarSeccionEmpresa('postulantes');
}

function filtrarOfertasEmpresa() {
    const q = (document.getElementById('buscarOfertaEmpresa').value || '').trim().toLowerCase();
    const est = document.getElementById('filtroEstadoOfertaEmpresa').value;
    document.querySelectorAll('.oferta-empresa-card').forEach(card => {
        const cardEst = (card.getAttribute('data-estado') || '').toUpperCase();
        const cardTxt = card.getAttribute('data-texto') || '';
        const matchEst = est === 'TODAS' || cardEst === est;
        const matchTxt = !q || cardTxt.includes(q);
        card.style.display = (matchEst && matchTxt) ? '' : 'none';
    });
}

function filtrarPostulantesEmpresa() {
    const q = (document.getElementById('buscarPostulanteEmpresa').value || '').trim().toLowerCase();
    const idOfr = document.getElementById('filtroOfertaPostulantes').value;
    const est = document.getElementById('filtroEstadoPostulantes').value;
    document.querySelectorAll('.postulante-empresa-card').forEach(card => {
        const cardOfr = card.getAttribute('data-id-oferta');
        const cardEst = (card.getAttribute('data-estado') || '').toUpperCase();
        const cardTxt = card.getAttribute('data-texto') || '';
        const matchOfr = idOfr === 'TODAS' || cardOfr === idOfr;
        const matchEst = est === 'TODOS' || cardEst === est;
        const matchTxt = !q || cardTxt.includes(q);
        card.style.display = (matchOfr && matchEst && matchTxt) ? '' : 'none';
    });
}

function filtrarEntrevistasEmpresa() {
    const q = (document.getElementById('buscarEntrevistaEmpresa').value || '').trim().toLowerCase();
    const est = document.getElementById('filtroEstadoEntrevistaEmpresa').value;
    document.querySelectorAll('.entrevista-empresa-card').forEach(card => {
        const cardEst = (card.getAttribute('data-estado') || '').toUpperCase();
        const cardTxt = card.getAttribute('data-texto') || '';
        const matchEst = est === 'TODAS' || cardEst === est;
        const matchTxt = !q || cardTxt.includes(q);
        card.style.display = (matchEst && matchTxt) ? '' : 'none';
    });
}

function actualizarTextoCarreraNueva() {
    const seleccionadas = Array.from(document.querySelectorAll('.check-carrera-nueva:checked')).map(cb => cb.getAttribute('data-nombre'));
    const inputTexto = document.getElementById('inputCarreraNuevaOferta');
    if (seleccionadas.length > 0 && inputTexto) {
        inputTexto.value = seleccionadas.join(' / ');
    }
}

function actualizarTextoCarreraEdit() {
    const seleccionadas = Array.from(document.querySelectorAll('.check-carrera-edit:checked')).map(cb => cb.getAttribute('data-nombre'));
    const inputTexto = document.getElementById('editOfertaCarrera');
    if (seleccionadas.length > 0 && inputTexto) {
        inputTexto.value = seleccionadas.join(' / ');
    }
}

function abrirModalEditarOferta(btn) {
    document.getElementById('editOfertaId').value = (btn.getAttribute('data-id') || '').trim();
    document.getElementById('editOfertaTitulo').value = (btn.getAttribute('data-titulo') || '').trim();
    document.getElementById('editOfertaCarrera').value = (btn.getAttribute('data-carrera') || '').trim();
    document.getElementById('editOfertaModalidad').value = (btn.getAttribute('data-modalidad') || 'PRESENCIAL').trim();
    document.getElementById('editOfertaVacantes').value = (btn.getAttribute('data-vacantes') || '1').trim();
    let fecVal = (btn.getAttribute('data-fecha') || '').trim();
    if (fecVal.length > 10) fecVal = fecVal.substring(0, 10);
    document.getElementById('editOfertaFecha').value = fecVal;
    document.getElementById('editOfertaUbicacion').value = (btn.getAttribute('data-ubicacion') || '').trim();
    document.getElementById('editOfertaDescripcion').value = (btn.getAttribute('data-descripcion') || '').trim();
    document.getElementById('editOfertaEstado').value = (btn.getAttribute('data-estado') || 'ACTIVA').trim();
    document.getElementById('editOfertaRequisitos').value = (btn.getAttribute('data-requisitos') || '').trim();
    const remGuardada = (btn.getAttribute('data-remuneracion') || '').trim();
    document.getElementById('editOfertaRemuneracion').value = remGuardada.replace(/^S\/\s*/, '').trim();

    const modalEl = document.getElementById('modalEditarOferta');
    if (window.bootstrap && window.bootstrap.Modal) {
        window.bootstrap.Modal.getOrCreateInstance(modalEl).show();
    }
}

function verDetalleOfertaEmpresa(btn) {
    const d = btn.dataset;
    document.getElementById('detOfrTitulo').textContent = d.titulo || '—';
    document.getElementById('detOfrCarrera').textContent = d.carrera || '—';
    document.getElementById('detOfrEmpresa').textContent = d.empresa || '—';
    document.getElementById('detOfrModalidad').textContent = d.modalidad || '—';
    document.getElementById('detOfrVacantes').textContent = (d.vacantes || '1') + ' vacante(s)';
    let rem = (d.remuneracion || '').trim();
    if (rem && !rem.toUpperCase().startsWith('S/')) rem = 'S/ ' + rem;
    document.getElementById('detOfrRemuneracion').textContent = rem || 'A convenir';
    document.getElementById('detOfrUbicacion').textContent = d.ubicacion || 'No especificada';
    document.getElementById('detOfrPublicacion').textContent = d.publicacion || '—';
    document.getElementById('detOfrFechaLimite').textContent = d.fecha || 'Sin fecha límite';
    document.getElementById('detOfrDescripcion').textContent = d.descripcion || 'Sin descripción detallada.';
    document.getElementById('detOfrRequisitos').textContent = d.requisitos || 'Sin requisitos específicos.';

    const badge = document.getElementById('detOfrEstado');
    const est = (d.estado || 'ACTIVA').toUpperCase();
    badge.textContent = est;
    badge.className = 'badge-status ' + (est === 'ACTIVA' ? 'badge-activo' : 'badge-bloqueado');

    window.bootstrap.Modal.getOrCreateInstance(document.getElementById('modalDetalleOfertaEmpresa')).show();
}

function verDetalleEntrevistaEmpresa(btn) {
    const d = btn.dataset;
    document.getElementById('detEntEstudiante').textContent = d.estudiante || '—';
    document.getElementById('detEntOferta').textContent = d.oferta || '—';
    document.getElementById('detEntFecha').textContent = d.fecha || '—';
    document.getElementById('detEntHora').textContent = d.hora ? d.hora.substring(0, 5) : '—';
    document.getElementById('detEntModalidad').textContent = d.modalidad || '—';

    const badge = document.getElementById('detEntEstado');
    const estNorm = (d.estado || 'PROGRAMADA').toUpperCase();
    badge.textContent = estNorm;
    badge.className = 'badge-status ' + (estNorm === 'REALIZADA' ? 'badge-seleccionado' : (estNorm === 'CANCELADA' ? 'badge-bloqueado' : 'badge-activo'));

    const lugarEl = document.getElementById('detEntLugar');
    const lugarLabel = document.getElementById('detEntLugarLabel');
    const boxMapa = document.getElementById('boxMapaEmpresaDetalle');
    const btnGmaps = document.getElementById('btnAbrirGoogleMapsEmp');
    const lugarVal = (d.lugar || '').trim();

    if (d.modalidad === 'VIRTUAL') {
        lugarLabel.textContent = 'Enlace de Reunión';
        if (boxMapa) boxMapa.classList.add('d-none');
        if (lugarVal.startsWith('http://') || lugarVal.startsWith('https://')) {
            lugarEl.replaceChildren();
            const link = document.createElement('a');
            link.href = lugarVal;
            link.target = '_blank';
            link.rel = 'noopener noreferrer';
            link.className = 'btn btn-sm btn-outline-primary rounded-pill';
            link.innerHTML = '<i class="bi bi-camera-video me-1"></i>Abrir enlace de reunión';
            lugarEl.appendChild(link);
        } else {
            lugarEl.textContent = lugarVal || 'Enlace no registrado';
        }
    } else {
        lugarLabel.textContent = 'Dirección o Sede Presencial';
        const geoInfo = parsearLugarYGeo(lugarVal);
        lugarEl.textContent = geoInfo.texto || 'Dirección no registrada';

        if (geoInfo.lat !== null && geoInfo.lng !== null) {
            if (boxMapa) boxMapa.classList.remove('d-none');
            const gmapsUrl = "https://www.google.com/maps/search/?api=1&query=" + geoInfo.lat + "," + geoInfo.lng;
            if (btnGmaps) {
                btnGmaps.innerHTML = '<a href="' + gmapsUrl + '" target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-outline-success rounded-pill"><i class="bi bi-geo-alt-fill me-1"></i>Abrir en Google Maps</a>';
            }

            setTimeout(() => {
                if (!mapaEmpresaDetalle) {
                    mapaEmpresaDetalle = L.map('mapaEntrevistaEmpresaDetalle').setView([geoInfo.lat, geoInfo.lng], 16);
                    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                        maxZoom: 19,
                        attribution: '© OpenStreetMap'
                    }).addTo(mapaEmpresaDetalle);
                    marcadorEmpresaDetalle = L.marker([geoInfo.lat, geoInfo.lng]).addTo(mapaEmpresaDetalle);
                } else {
                    mapaEmpresaDetalle.invalidateSize();
                    mapaEmpresaDetalle.setView([geoInfo.lat, geoInfo.lng], 16);
                    marcadorEmpresaDetalle.setLatLng([geoInfo.lat, geoInfo.lng]);
                }
            }, 300);
        } else {
            if (boxMapa) boxMapa.classList.add('d-none');
            if (lugarVal) {
                const gmapsQueryUrl = "https://www.google.com/maps/search/?api=1&query=" + encodeURIComponent(lugarVal);
                lugarEl.innerHTML = lugarVal + ' <a href="' + gmapsQueryUrl + '" target="_blank" rel="noopener noreferrer" class="badge bg-light text-primary border text-decoration-none ms-2"><i class="bi bi-geo-alt me-1"></i>Buscar en Google Maps</a>';
            }
        }
    }
    document.getElementById('detEntObservaciones').textContent = d.observaciones || 'Sin observaciones.';
    window.bootstrap.Modal.getOrCreateInstance(document.getElementById('modalDetalleEntrevistaEmpresa')).show();
}

function abrirModalRechazo() {
    document.getElementById("rechazoIdPostulacion").value = document.getElementById("evaluacionIdPostulacion").value;
    bootstrap.Modal.getOrCreateInstance(document.getElementById("modalEvaluacion")).hide();
    bootstrap.Modal.getOrCreateInstance(document.getElementById("modalRechazo")).show();
}

async function abrirEvaluacion(boton) {
    const id = boton.dataset.idPostulacion;
    const cv = document.getElementById("evaluacionCV");
    const docsExtra = document.getElementById("evaluacionDocsAdicionales");
    const respuestas = document.getElementById("evaluacionRespuestas");
    const preguntas = [
        "¿Por qué te interesa esta oportunidad?",
        "¿Qué conocimientos puedes aportar?",
        "¿Qué herramientas o tecnologías manejas?",
        "¿Has desarrollado proyectos relacionados?",
        "¿Qué esperas aprender?",
        "¿Cuál es tu disponibilidad horaria?",
        "¿Cuáles son tus principales fortalezas?",
        "¿Cómo organizas tus responsabilidades?",
        "¿Cómo reaccionas ante un problema inesperado?",
        "¿Cómo trabajas en equipo?",
        "¿Qué aspecto profesional deseas mejorar?",
        "¿Cuáles son tus objetivos profesionales?"
    ];

    const estadoActual = (boton.dataset.estado || "POSTULADO").toUpperCase();
    const tieneEntrevista = boton.dataset.evaluado === "true";

    document.getElementById("btnEvalRevision").disabled = !PUEDE_OPERAR || estadoActual !== "POSTULADO";
    document.getElementById("btnEvalSeleccionar").disabled = !PUEDE_OPERAR || estadoActual === "SELECCIONADO" || estadoActual === "NO_SELECCIONADO";
    document.getElementById("btnEvalRechazar").disabled = !PUEDE_OPERAR || estadoActual === "NO_SELECCIONADO" || tieneEntrevista;

    document.getElementById("evaluacionIdPostulacion").value = id;
    document.getElementById("evaluacionEstudiante").textContent = boton.dataset.estudiante || "Postulante";
    document.getElementById("evaluacionOferta").textContent = boton.dataset.oferta || "";
    document.getElementById("evaluacionEstado").textContent = estadoActual.replace('_', ' ');
    document.getElementById("evaluacionMotivoRechazoBox").style.display = "none";

    cv.textContent = "Cargando CV...";
    docsExtra.replaceChildren();
    respuestas.textContent = "Cargando respuestas...";

    const ruta = "${pageContext.request.contextPath}/empresa/oferta";
    try {
        const resultado = await fetch(ruta + "?accion=evaluacion&idPostulacion=" + encodeURIComponent(id), {
            credentials: "same-origin", cache: "no-store"
        });
        if (!resultado.ok) throw new Error("HTTP " + resultado.status);
        const datos = await resultado.json();

        document.getElementById("evaluacionEstudiante").textContent = datos.estudiante || "Postulante";
        document.getElementById("evaluacionCorreo").textContent = datos.correo || "—";
        document.getElementById("evaluacionUniversidad").textContent = datos.universidad || "—";
        document.getElementById("evaluacionCarrera").textContent = datos.carrera || "—";
        document.getElementById("evaluacionCiclo").textContent = datos.ciclo > 0 ? datos.ciclo : "—";
        document.getElementById("evaluacionTelefono").textContent = datos.telefono || "—";
        document.getElementById("evaluacionFecha").textContent = datos.fecha || "—";
        const estReal = (datos.estado || estadoActual).toUpperCase();
        const badgeEst = document.getElementById("evaluacionEstado");
        badgeEst.textContent = estReal.replace('_', ' ');
        badgeEst.className = "badge rounded-pill px-3 py-2 " + (estReal === "SELECCIONADO" ? "bg-success" : (estReal === "EN_REVISION" ? "bg-warning text-dark" : (estReal === "NO_SELECCIONADO" ? "bg-danger" : "bg-primary")));

        if (datos.motivoRechazo) {
            document.getElementById("evaluacionMotivoRechazoTexto").textContent = datos.motivoRechazo;
            document.getElementById("evaluacionMotivoRechazoBox").style.display = "block";
        }

        // Cargar foto de perfil en el modal de Evaluación
        const imgEval = document.getElementById("evaluacionFotoImg");
        const fallbackEval = document.getElementById("evaluacionAvatarFallback");
        if (datos.fotoPerfil && datos.fotoPerfil.trim() !== "") {
            imgEval.onerror = function () {
                imgEval.classList.add("d-none");
                fallbackEval.classList.remove("d-none");
            };
            imgEval.src = "${pageContext.request.contextPath}/foto-perfil?id=" + encodeURIComponent(datos.idEstudiante) + "&t=" + new Date().getTime();
            imgEval.classList.remove("d-none");
            fallbackEval.classList.add("d-none");
        } else {
            imgEval.src = "";
            imgEval.classList.add("d-none");
            fallbackEval.classList.remove("d-none");
        }

        cv.replaceChildren();
        if (datos.cvDisponible) {
            const iframe = document.createElement("iframe");
            iframe.src = ruta + "?accion=cv&idPostulacion=" + encodeURIComponent(id);
            iframe.title = "CV del postulante";
            iframe.style.width = "100%";
            iframe.style.height = "400px";
            iframe.style.border = "1px solid #ddd";
            cv.appendChild(iframe);

            const accionesCv = document.createElement("div");
            accionesCv.className = "d-flex flex-wrap gap-2 mt-2";
            const enlaceVer = document.createElement("a");
            enlaceVer.href = iframe.src;
            enlaceVer.target = "_blank";
            enlaceVer.rel = "noopener";
            enlaceVer.className = "btn btn-sm btn-outline-primary rounded-pill";
            enlaceVer.innerHTML = '<i class="bi bi-box-arrow-up-right me-1"></i>Abrir en nueva pestaña';
            const enlaceDesc = document.createElement("a");
            enlaceDesc.href = iframe.src + "&download=1";
            enlaceDesc.className = "btn btn-sm btn-outline-secondary rounded-pill";
            enlaceDesc.innerHTML = '<i class="bi bi-download me-1"></i>Descargar CV';
            accionesCv.append(enlaceVer, enlaceDesc);
            cv.appendChild(accionesCv);
        } else {
            cv.textContent = "Este postulante no tiene CV registrado.";
        }

        const otrosDocs = Array.isArray(datos.documentos)
            ? datos.documentos.filter(d => (d.tipoDocumento || '').toUpperCase() !== 'CV') : [];
        if (otrosDocs.length > 0) {
            const tituloDocs = document.createElement("div");
            tituloDocs.className = "small fw-bold text-secondary mb-2";
            tituloDocs.textContent = "Documentos complementarios del postulante:";
            docsExtra.appendChild(tituloDocs);
            otrosDocs.forEach(doc => {
                const row = document.createElement("div");
                row.className = "d-flex justify-content-between align-items-center p-2 border rounded mb-1 bg-light small";
                const info = document.createElement("span");
                info.textContent = "[" + (doc.tipoDocumento || "DOC") + "] " + (doc.nombreArchivo || "Archivo") + " (" + (doc.tamanio || "") + ")";
                const btns = document.createElement("div");
                btns.className = "d-flex gap-2";
                const urlDoc = ruta + "?accion=documento&idPostulacion=" + encodeURIComponent(id) + "&idDocumento=" + encodeURIComponent(doc.id);
                const aVer = document.createElement("a");
                aVer.href = urlDoc;
                aVer.target = "_blank";
                aVer.className = "btn btn-sm btn-outline-primary rounded-pill py-0 px-2";
                aVer.textContent = "Ver";
                const aDesc = document.createElement("a");
                aDesc.href = urlDoc + "&download=1";
                aDesc.className = "btn btn-sm btn-outline-secondary rounded-pill py-0 px-2";
                aDesc.textContent = "Descargar";
                btns.append(aVer, aDesc);
                row.append(info, btns);
                docsExtra.appendChild(row);
            });
        }

        respuestas.replaceChildren();
        const lista = Array.isArray(datos.respuestas) ? datos.respuestas : [];
        if (lista.length === 0) respuestas.textContent = "No hay respuestas registradas.";
        lista.sort((x, y) => Number(x.numeroPregunta) - Number(y.numeroPregunta));
        lista.forEach(item => {
            const numero = Number(item.numeroPregunta);
            const bloque = document.createElement("div");
            bloque.className = "border rounded p-3 mb-2";
            const pregunta = document.createElement("strong");
            pregunta.textContent = numero + ". " + (preguntas[numero - 1] || "Pregunta");
            const respuesta = document.createElement("p");
            respuesta.className = "mb-0 mt-2 small text-secondary";
            respuesta.textContent = item.respuesta || "Sin respuesta";
            bloque.append(pregunta, respuesta);
            respuestas.appendChild(bloque);
        });
    } catch (err) {
        cv.textContent = "No se pudo cargar el CV.";
        respuestas.textContent = "Error al consultar la evaluación: " + err.message;
    }
}

let mapaEmpresaForm = null;
let marcadorEmpresaForm = null;
let coordsPresencialForm = { lat: -12.046374, lng: -77.042793 }; // Lima, Perú por defecto
let mapaEmpresaDetalle = null;
let marcadorEmpresaDetalle = null;

// =========================================================================
// LÓGICA DE MAPA INTERACTIVO PARA EDICIÓN DE EMPRESA (LEAFLET + NOMINATIM)
// =========================================================================
let mapaEdicionEmpresa = null;
let marcadorEdicionEmpresa = null;
let coordsEdicionEmpresa = { lat: -12.046374, lng: -77.042793 };

function abrirModalMapaEdicionEmpresa() {
    const modalEl = document.getElementById('modalMapaEdicionEmpresa');
    if (!modalEl) return;
    const modal = bootstrap.Modal.getOrCreateInstance(modalEl);

    const dirInput = document.getElementById('direccionEmpresaEdicion');
    const direccionActual = dirInput ? dirInput.value.trim() : "";
    const inputTemp = document.getElementById('direccionTemporalEdicion');
    const buscador = document.getElementById('buscadorMapaEdicion');

    if (direccionActual) {
        inputTemp.value = direccionActual;
        buscador.value = direccionActual;
    } else {
        inputTemp.value = "";
        buscador.value = "";
    }

    modal.show();
}

const modalEdicionEl = document.getElementById('modalMapaEdicionEmpresa');
if (modalEdicionEl) {
    modalEdicionEl.addEventListener('shown.bs.modal', function () {
        inicializarMapaEdicionEmpresa();

        const dirInput = document.getElementById('direccionEmpresaEdicion');
        const direccionActual = dirInput ? dirInput.value.trim() : "";
        if (direccionActual && (!marcadorEdicionEmpresa || marcadorEdicionEmpresa.getLatLng().lat === -12.046374)) {
            buscarDireccionEnMapaEdicion(true);
        }
    });
}

function inicializarMapaEdicionEmpresa() {
    const contenedor = document.getElementById('mapaEdicionEmpresa');
    if (!contenedor) return;

    if (!mapaEdicionEmpresa) {
        mapaEdicionEmpresa = L.map('mapaEdicionEmpresa').setView([coordsEdicionEmpresa.lat, coordsEdicionEmpresa.lng], 14);
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        }).addTo(mapaEdicionEmpresa);

        marcadorEdicionEmpresa = L.marker([coordsEdicionEmpresa.lat, coordsEdicionEmpresa.lng], { draggable: true }).addTo(mapaEdicionEmpresa);

        marcadorEdicionEmpresa.on('dragend', function (e) {
            const pos = e.target.getLatLng();
            actualizarCoordenadasEdicion(pos.lat, pos.lng, true);
        });

        mapaEdicionEmpresa.on('click', function (e) {
            marcadorEdicionEmpresa.setLatLng(e.latlng);
            actualizarCoordenadasEdicion(e.latlng.lat, e.latlng.lng, true);
        });
    }

    setTimeout(() => {
        if (mapaEdicionEmpresa) {
            mapaEdicionEmpresa.invalidateSize();
            mapaEdicionEmpresa.setView([coordsEdicionEmpresa.lat, coordsEdicionEmpresa.lng], 15);
            marcadorEdicionEmpresa.setLatLng([coordsEdicionEmpresa.lat, coordsEdicionEmpresa.lng]);
        }
    }, 200);
}

function actualizarCoordenadasEdicion(lat, lng, obtenerDireccion = false) {
    coordsEdicionEmpresa.lat = lat;
    coordsEdicionEmpresa.lng = lng;

    if (obtenerDireccion) {
        const inputTemp = document.getElementById('direccionTemporalEdicion');
        inputTemp.value = "Obteniendo dirección...";
        fetch('https://nominatim.openstreetmap.org/reverse?format=json&lat=' + lat + '&lon=' + lng + '&zoom=18&addressdetails=1', {
            headers: { 'Accept-Language': 'es' }
        })
        .then(res => res.json())
        .then(data => {
            if (data && data.display_name) {
                const road = data.address && (data.address.road || data.address.pedestrian || data.address.suburb || data.address.neighbourhood);
                const city = data.address && (data.address.city || data.address.town || data.address.county || data.address.state);
                let dirFinal = data.display_name;
                if (road && city) {
                    dirFinal = road + (data.address.house_number ? ' ' + data.address.house_number : '') + ', ' + city + ', Perú';
                }
                inputTemp.value = dirFinal || data.display_name;
            } else {
                inputTemp.value = "Lat: " + lat.toFixed(5) + ", Lng: " + lng.toFixed(5);
            }
        })
        .catch(() => {
            inputTemp.value = "Lat: " + lat.toFixed(5) + ", Lng: " + lng.toFixed(5);
        });
    }
}

function buscarDireccionEnMapaEdicion(silencioso = false) {
    const query = document.getElementById('buscadorMapaEdicion').value.trim();
    if (!query) {
        if (!silencioso) alert('Por favor ingresa una dirección para buscar.');
        return;
    }

    const queryFinal = query.toLowerCase().includes('peru') || query.toLowerCase().includes('perú') 
        ? query 
        : query + ', Perú';

    fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(queryFinal) + '&limit=1', {
        headers: { 'Accept-Language': 'es' }
    })
    .then(res => res.json())
    .then(data => {
        if (data && data.length > 0) {
            const resItem = data[0];
            const lat = parseFloat(resItem.lat);
            const lng = parseFloat(resItem.lon);
            coordsEdicionEmpresa.lat = lat;
            coordsEdicionEmpresa.lng = lng;

            if (mapaEdicionEmpresa) {
                mapaEdicionEmpresa.setView([lat, lng], 16);
                marcadorEdicionEmpresa.setLatLng([lat, lng]);
            }
            document.getElementById('direccionTemporalEdicion').value = resItem.display_name;
        } else if (!silencioso) {
            alert('No se encontró la dirección en el mapa. Puedes seleccionarla manualmente haciendo clic en el mapa.');
        }
    })
    .catch(() => {
        if (!silencioso) alert('Error al consultar el servicio de mapa. Puedes seleccionarla manualmente.');
    });
}

const buscadorEdicionEl = document.getElementById('buscadorMapaEdicion');
if (buscadorEdicionEl) {
    buscadorEdicionEl.addEventListener('keydown', function (e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            buscarDireccionEnMapaEdicion();
        }
    });
}

function confirmarUbicacionEdicion() {
    const dirDetectada = document.getElementById('direccionTemporalEdicion').value.trim();
    if (dirDetectada) {
        const campoForm = document.getElementById('direccionEmpresaEdicion');
        if (campoForm) {
            campoForm.value = dirDetectada;
        }
    }
    const modalEl = document.getElementById('modalMapaEdicionEmpresa');
    const modal = bootstrap.Modal.getInstance(modalEl);
    if (modal) {
        modal.hide();
    }
}

function inicializarMapaEmpresaForm() {
    const contenedor = document.getElementById("mapaEntrevistaEmpresa");
    if (!contenedor) return;

    if (!mapaEmpresaForm) {
        mapaEmpresaForm = L.map('mapaEntrevistaEmpresa').setView([coordsPresencialForm.lat, coordsPresencialForm.lng], 14);
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '© OpenStreetMap'
        }).addTo(mapaEmpresaForm);

        marcadorEmpresaForm = L.marker([coordsPresencialForm.lat, coordsPresencialForm.lng], { draggable: true }).addTo(mapaEmpresaForm);

        marcadorEmpresaForm.on('dragend', function (e) {
            const pos = e.target.getLatLng();
            actualizarCoordenadasForm(pos.lat, pos.lng, true);
        });

        mapaEmpresaForm.on('click', function (e) {
            marcadorEmpresaForm.setLatLng(e.latlng);
            actualizarCoordenadasForm(e.latlng.lat, e.latlng.lng, true);
        });
    }

    setTimeout(() => {
        if (mapaEmpresaForm) {
            mapaEmpresaForm.invalidateSize();
            mapaEmpresaForm.setView([coordsPresencialForm.lat, coordsPresencialForm.lng], 15);
            marcadorEmpresaForm.setLatLng([coordsPresencialForm.lat, coordsPresencialForm.lng]);
        }
    }, 300);
}

function actualizarCoordenadasForm(lat, lng, obtenerDireccion = false) {
    coordsPresencialForm.lat = lat;
    coordsPresencialForm.lng = lng;

    if (obtenerDireccion) {
        // Geocodificación inversa con Nominatim (OpenStreetMap)
        fetch('https://nominatim.openstreetmap.org/reverse?format=json&lat=' + lat + '&lon=' + lng + '&zoom=18&addressdetails=1', {
            headers: { 'Accept-Language': 'es' }
        })
        .then(res => res.json())
        .then(data => {
            if (data && data.display_name) {
                const nombreLugar = data.name || data.address.road || data.address.suburb || "";
                const dirCompleta = data.display_name;
                const textoFinal = nombreLugar ? (nombreLugar + " - " + dirCompleta) : dirCompleta;
                document.getElementById("entrevistaLugarTexto").value = textoFinal;
                sincronizarLugarFinal();
            } else {
                sincronizarLugarFinal();
            }
        })
        .catch(() => sincronizarLugarFinal());
    } else {
        sincronizarLugarFinal();
    }
}

function buscarDireccionEnMapa() {
    const query = document.getElementById("buscadorDireccionMapa").value.trim();
    if (!query) return;

    fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(query) + '&limit=1', {
        headers: { 'Accept-Language': 'es' }
    })
    .then(res => res.json())
    .then(data => {
        if (data && data.length > 0) {
            const res = data[0];
            const lat = parseFloat(res.lat);
            const lng = parseFloat(res.lon);
            coordsPresencialForm.lat = lat;
            coordsPresencialForm.lng = lng;

            if (mapaEmpresaForm) {
                mapaEmpresaForm.setView([lat, lng], 16);
                marcadorEmpresaForm.setLatLng([lat, lng]);
            }
            document.getElementById("entrevistaLugarTexto").value = res.display_name;
            sincronizarLugarFinal();
        } else {
            alert("No se encontró la dirección en el mapa. Puedes seleccionarla manualmente haciendo clic en el mapa.");
        }
    })
    .catch(() => {
        alert("Ocurrió un error al buscar la dirección en el mapa.");
    });
}

function sincronizarLugarFinal() {
    const mod = document.getElementById("entrevistaModalidad").value;
    const campoFinal = document.getElementById("entrevistaLugar");
    if (mod === "VIRTUAL") {
        campoFinal.value = document.getElementById("entrevistaLugarVirtual").value.trim();
    } else {
        const texto = document.getElementById("entrevistaLugarTexto").value.trim();
        const lat = coordsPresencialForm.lat.toFixed(6);
        const lng = coordsPresencialForm.lng.toFixed(6);
        if (texto) {
            campoFinal.value = texto + " [GEO:" + lat + "," + lng + "]";
        } else {
            campoFinal.value = "Ubicación en mapa [GEO:" + lat + "," + lng + "]";
        }
    }
}

function parsearLugarYGeo(lugarRaw) {
    if (!lugarRaw) return { texto: "", lat: null, lng: null };
    const match = lugarRaw.match(/\[GEO:([-\d.]+),([-\d.]+)\]/);
    if (match) {
        const lat = parseFloat(match[1]);
        const lng = parseFloat(match[2]);
        const texto = lugarRaw.replace(/\[GEO:[-\d.]+,[-\d.]+\]/, "").trim();
        return { texto: texto || "Ubicación seleccionada en mapa", lat: lat, lng: lng };
    }
    return { texto: lugarRaw, lat: null, lng: null };
}

function abrirEntrevista(idPostulacion, redirectTab) {
    document.getElementById("modalEntrevistaTitulo").innerHTML = '<i class="bi bi-calendar-plus me-2"></i>Programar Entrevista';
    document.getElementById("entrevistaAccion").value = "crear";
    document.getElementById("entrevistaId").value = "";
    document.getElementById("entrevistaPostulacion").value = idPostulacion;
    document.getElementById("entrevistaRedirectTab").value = redirectTab || "entrevistas";
    const fechaInput = document.getElementById("entrevistaFecha");
    fechaInput.value = "";
    fechaInput.min = HOY_ISO;
    document.getElementById("entrevistaHora").value = "";
    document.getElementById("entrevistaModalidad").value = "VIRTUAL";
    document.getElementById("entrevistaLugar").value = "";
    document.getElementById("entrevistaLugarVirtual").value = "";
    document.getElementById("entrevistaLugarTexto").value = "";
    document.getElementById("buscadorDireccionMapa").value = "";
    document.getElementById("entrevistaEstado").value = "PROGRAMADA";
    document.getElementById("entrevistaObservaciones").value = "";
    cambiarModalidadEntrevista();
}

function editarEntrevista(boton) {
    const d = boton.dataset;
    document.getElementById("modalEntrevistaTitulo").innerHTML = '<i class="bi bi-pencil-square me-2"></i>Editar / Reprogramar Entrevista';
    document.getElementById("entrevistaAccion").value = "actualizar";
    document.getElementById("entrevistaId").value = d.id;
    document.getElementById("entrevistaPostulacion").value = d.postulacion;
    document.getElementById("entrevistaRedirectTab").value = "entrevistas";
    const fechaInput = document.getElementById("entrevistaFecha");
    fechaInput.removeAttribute("min");
    fechaInput.value = d.fecha;
    const h = (d.hora || "").trim();
    document.getElementById("entrevistaHora").value = h.length >= 5 ? h.substring(0, 5) : h;
    const mod = d.modalidad || "VIRTUAL";
    document.getElementById("entrevistaModalidad").value = mod;
    document.getElementById("entrevistaLugar").value = d.lugar || "";

    const rawLugar = d.lugar || "";
    if (mod === "VIRTUAL") {
        document.getElementById("entrevistaLugarVirtual").value = rawLugar;
    } else {
        const geoInfo = parsearLugarYGeo(rawLugar);
        document.getElementById("entrevistaLugarTexto").value = geoInfo.texto;
        if (geoInfo.lat !== null && geoInfo.lng !== null) {
            coordsPresencialForm.lat = geoInfo.lat;
            coordsPresencialForm.lng = geoInfo.lng;
        }
    }

    cambiarModalidadEntrevista();
    const est = d.estado || "PROGRAMADA";
    document.getElementById("entrevistaEstado").value = est;
    document.getElementById("entrevistaObservaciones").value = d.observaciones || "";

    const btnRealizada = document.getElementById("btnModalMarcarRealizada");
    if (btnRealizada) {
        if (d.id && est !== "REALIZADA" && est !== "CANCELADA") {
            btnRealizada.style.display = "inline-block";
            btnRealizada.setAttribute("data-id", d.id);
        } else {
            btnRealizada.style.display = "none";
        }
    }
}

function marcarRealizadaDesdeModal() {
    const idEnt = document.getElementById("entrevistaId").value;
    if (!idEnt) return;
    mostrarModalConfirmacion(
        "Marcar Entrevista como Realizada",
        "¿Confirmas que esta entrevista ya fue realizada satisfactoriamente?",
        function() {
            document.getElementById("realizadaModalIdEntrevista").value = idEnt;
            document.getElementById("formMarcarRealizadaModal").submit();
        }
    );
}

function cambiarModalidadEntrevista() {
    const mod = document.getElementById("entrevistaModalidad").value;
    const esVirtual = mod === "VIRTUAL";
    const boxVirtual = document.getElementById("boxEnlaceVirtual");
    const boxPresencial = document.getElementById("boxLugarPresencial");
    const inputVirtual = document.getElementById("entrevistaLugarVirtual");
    const inputTexto = document.getElementById("entrevistaLugarTexto");

    if (esVirtual) {
        boxVirtual.classList.remove("d-none");
        boxPresencial.classList.add("d-none");
        inputVirtual.required = true;
        inputTexto.required = false;
    } else {
        boxVirtual.classList.add("d-none");
        boxPresencial.classList.remove("d-none");
        inputVirtual.required = false;
        inputTexto.required = true;
        inicializarMapaEmpresaForm();
    }
    sincronizarLugarFinal();
}

// Escuchar cambios en los inputs para sincronizar el campo oculto
document.addEventListener("DOMContentLoaded", function () {
    const inv = document.getElementById("entrevistaLugarVirtual");
    if (inv) inv.addEventListener("input", sincronizarLugarFinal);
    const intx = document.getElementById("entrevistaLugarTexto");
    if (intx) intx.addEventListener("input", sincronizarLugarFinal);

    const modalEnt = document.getElementById("modalEntrevista");
    if (modalEnt) {
        modalEnt.addEventListener("shown.bs.modal", function () {
            if (document.getElementById("entrevistaModalidad").value === "PRESENCIAL") {
                inicializarMapaEmpresaForm();
            }
        });
    }

    // Inicializar soporte si está activa la sección al cargar
    const secSop = document.getElementById("sec-soporte");
    if (secSop && secSop.classList.contains("active")) {
        cargarConversacionesSoporteEmpresa();
    }
});

// =========================================================================
// FUNCIONES DE CHAT POSTULACIÓN (EMPRESA <-> ESTUDIANTE)
// =========================================================================
let intervalPollChatPost = null;
let peticionEnCursoChatPost = false;

function abrirChatPostulacionEmpresa(btn) {
    const idPost = btn.dataset.idPostulacion;
    const estudiante = btn.dataset.estudiante;
    const oferta = btn.dataset.oferta;
    const estado = btn.dataset.estado;

    document.getElementById('chatPostIdPostulacion').value = idPost;
    document.getElementById('chatPostEstudianteNombre').textContent = estudiante;
    document.getElementById('chatPostOfertaTitulo').textContent = 'Oferta: ' + oferta;

    const badge = document.getElementById('chatPostEstadoBadge');
    badge.textContent = estado;
    badge.className = 'badge rounded-pill ' + (estado === 'POSTULADO' ? 'bg-primary' : (estado === 'EN_REVISION' ? 'bg-warning text-dark' : (estado === 'SELECCIONADO' ? 'bg-success' : 'bg-danger')));

    document.getElementById('chatPostInputMensaje').value = '';
    
    // Mostrar spinner inicial de carga
    const cont = document.getElementById('chatPostMensajesContainer');
    cont.innerHTML = '<div class="text-center py-5 text-muted"><div class="spinner-border spinner-border-sm text-primary mb-2" role="status"></div><div>Cargando conversación...</div></div>';

    detenerPollChatPost();
    cargarMensajesChatPostulacionEmpresa(idPost, false);

    const modalEl = document.getElementById('modalChatPostulacionEmpresa');
    modalEl.removeEventListener('hidden.bs.modal', detenerPollChatPost);
    modalEl.addEventListener('hidden.bs.modal', detenerPollChatPost, { once: true });

    window.bootstrap.Modal.getOrCreateInstance(modalEl).show();

    intervalPollChatPost = setInterval(() => {
        cargarMensajesChatPostulacionEmpresa(idPost, true);
    }, 4000);
}

function detenerPollChatPost() {
    if (intervalPollChatPost) {
        clearInterval(intervalPollChatPost);
        intervalPollChatPost = null;
    }
    peticionEnCursoChatPost = false;
}

async function cargarMensajesChatPostulacionEmpresa(idPostulacion, esPoll = false) {
    if (peticionEnCursoChatPost && esPoll) return;
    peticionEnCursoChatPost = true;

    try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 8000);

        const resp = await fetch('${pageContext.request.contextPath}/chat?accion=mensajesPostulacion&idPostulacion=' + encodeURIComponent(idPostulacion), {
            signal: controller.signal,
            credentials: 'same-origin',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        });
        clearTimeout(timeoutId);

        if (resp.status === 401) {
            detenerPollChatPost();
            const cont = document.getElementById('chatPostMensajesContainer');
            cont.innerHTML = '<div class="text-center py-5 text-danger"><i class="bi bi-shield-lock fs-1 d-block mb-2"></i><strong>Tu sesión ha expirado.</strong><p class="small text-muted mb-3">Por seguridad, debes volver a iniciar sesión.</p><a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-sm btn-primary rounded-pill px-4">Ir a Iniciar Sesión</a></div>';
            return;
        }

        if (!resp.ok) {
            if (!esPoll) {
                const cont = document.getElementById('chatPostMensajesContainer');
                cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-exclamation-circle text-warning fs-1 d-block mb-2"></i>No fue posible cargar el historial de mensajes.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="cargarMensajesChatPostulacionEmpresa(' + idPostulacion + ', false)"><i class="bi bi-arrow-clockwise me-1"></i>Reintentar</button></div></div>';
            }
            return;
        }

        const data = await resp.json();
        if (!data.exito) {
            if (!esPoll) {
                const cont = document.getElementById('chatPostMensajesContainer');
                cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-exclamation-triangle text-warning fs-1 d-block mb-2"></i>' + escapeHtmlJs(data.error || 'Error al obtener mensajes.') + '<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="cargarMensajesChatPostulacionEmpresa(' + idPostulacion + ', false)">Reintentar</button></div></div>';
            }
            return;
        }

        const cont = document.getElementById('chatPostMensajesContainer');
        const alerta = document.getElementById('chatPostAlertaRegla');
        const alertaTxt = document.getElementById('chatPostAlertaTexto');
        const input = document.getElementById('chatPostInputMensaje');
        const btnEnviar = document.getElementById('btnChatPostEnviar');
        const infoTxt = document.getElementById('chatPostInfoReglaTexto');

        // Control de permisos de envío y regla del primer mensaje
        if (!data.puedeEnviar) {
            input.disabled = true;
            btnEnviar.disabled = true;
            alerta.classList.remove('d-none');
            alerta.className = 'alert alert-warning border-0 rounded-0 m-0 py-2 px-3 small';
            alertaTxt.textContent = data.motivoBloqueo || 'El envío de mensajes se encuentra temporalmente bloqueado para este estado.';
            infoTxt.textContent = 'Envío bloqueado por reglas de la plataforma.';
        } else {
            input.disabled = false;
            btnEnviar.disabled = false;
            if (data.estadoPostulacion === 'POSTULADO') {
                alerta.classList.remove('d-none');
                alerta.className = 'alert alert-info border-0 rounded-0 m-0 py-2 px-3 small';
                alertaTxt.textContent = 'En estado POSTULADO solo puedes enviar un mensaje inicial al estudiante hasta que responda o pases la postulación a EN REVISIÓN.';
                infoTxt.textContent = '* Primer mensaje introductorio para el candidato.';
            } else {
                alerta.classList.add('d-none');
                infoTxt.textContent = '* La comunicación bidireccional está habilitada para esta etapa.';
            }
        }

        // Renderizar mensajes
        if (data.mensajes.length === 0) {
            cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-chat-heart fs-1 d-block mb-2 text-secondary opacity-50"></i>Aún no hay mensajes. ¡Inicia la conversación con el candidato!</div>';
            return;
        }

        let html = '<div class="d-flex flex-column gap-3">';
        data.mensajes.forEach(m => {
            const esMio = (m.remitenteTipo === 'EMPRESA');
            const alignClass = esMio ? 'align-self-end text-end' : 'align-self-start text-start';
            const bgClass = esMio ? 'bg-primary text-white' : 'bg-white text-dark border shadow-sm';
            const hora = m.fechaEnvio ? m.fechaEnvio.substring(11, 16) : '';
            const fecha = m.fechaEnvio ? m.fechaEnvio.substring(0, 10) : '';

            html += '<div class="' + alignClass + '" style="max-width: 82%;">' +
                '<div class="small fw-semibold mb-1 text-secondary">' + (esMio ? 'Tú (Empresa)' : escapeHtmlJs(m.nombreRemitente)) + '</div>' +
                '<div class="p-3 rounded-4 ' + bgClass + ' text-start" style="white-space: pre-wrap; word-break: break-word;">' +
                escapeHtmlJs(m.mensaje) +
                '</div>' +
                '<div class="text-muted" style="font-size: 0.72rem; margin-top: 2px;">' +
                fecha + ' ' + hora + (esMio ? (m.leido ? ' &bull; <i class="bi bi-check2-all text-primary"></i> Leído' : ' &bull; <i class="bi bi-check2"></i> Enviado') : '') +
                '</div>' +
                '</div>';
        });
        html += '</div>';

        const scrollBottom = cont.scrollHeight - cont.scrollTop - cont.clientHeight < 80;
        cont.innerHTML = html;
        if (!esPoll || scrollBottom) {
            cont.scrollTop = cont.scrollHeight;
        }
    } catch (e) {
        if (!esPoll) {
            const cont = document.getElementById('chatPostMensajesContainer');
            cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-wifi-off text-warning fs-1 d-block mb-2"></i>Tiempo de espera agotado al conectar con el servidor.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="cargarMensajesChatPostulacionEmpresa(' + idPostulacion + ', false)"><i class="bi bi-arrow-clockwise me-1"></i>Reintentar</button></div></div>';
        }
    } finally {
        peticionEnCursoChatPost = false;
    }
}

async function enviarMensajeChatPostulacionEmpresa(e) {
    e.preventDefault();
    const idPost = document.getElementById('chatPostIdPostulacion').value;
    const input = document.getElementById('chatPostInputMensaje');
    const msg = input.value.trim();
    if (!msg) return;

    const btn = document.getElementById('btnChatPostEnviar');
    btn.disabled = true;
    input.disabled = true;

    try {
        const formData = new URLSearchParams();
        formData.append('accion', 'enviarPostulacion');
        formData.append('idPostulacion', idPost);
        formData.append('mensaje', msg);

        const resp = await fetch('${pageContext.request.contextPath}/chat', {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: formData.toString()
        });

        if (resp.status === 401) {
            alert('Tu sesión ha expirado. Por favor vuelve a iniciar sesión.');
            window.location.href = '${pageContext.request.contextPath}/login.jsp';
            return;
        }

        const data = await resp.json();
        if (data.exito) {
            input.value = '';
            await cargarMensajesChatPostulacionEmpresa(idPost, false);
        } else {
            alert(data.error || 'No fue posible enviar el mensaje.');
            await cargarMensajesChatPostulacionEmpresa(idPost, false);
        }
    } catch (err) {
        alert('Error de conexión al enviar el mensaje. Por favor reintenta.');
    } finally {
        btn.disabled = false;
        input.disabled = false;
        input.focus();
    }
}

// =========================================================================
// FUNCIONES DE SOPORTE EMPRESA <-> ADMIN
// =========================================================================
let idSoporteActivo = null;
let pollSoporte = null;
let peticionEnCursoSoporte = false;

async function cargarConversacionesSoporteEmpresa() {
    const listEl = document.getElementById('listaTicketsSoporteEmpresa');
    try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 8000);

        const resp = await fetch('${pageContext.request.contextPath}/chat?accion=listarConversacionesSoporte', {
            signal: controller.signal,
            credentials: 'same-origin',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        });
        clearTimeout(timeoutId);

        if (resp.status === 401) {
            listEl.innerHTML = '<div class="text-center py-5 text-danger p-3"><i class="bi bi-shield-lock fs-2 d-block mb-2"></i>Sesión expirada.<div class="mt-2"><a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-sm btn-primary rounded-pill">Iniciar Sesión</a></div></div>';
            return;
        }

        if (!resp.ok) {
            listEl.innerHTML = '<div class="text-center py-4 text-muted p-3"><i class="bi bi-exclamation-circle text-warning fs-2 d-block mb-2"></i>No se pudieron cargar las consultas.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cargarConversacionesSoporteEmpresa()">Reintentar</button></div></div>';
            return;
        }

        const data = await resp.json();
        if (!data.exito) {
            listEl.innerHTML = '<div class="text-center py-4 text-muted p-3">' + escapeHtmlJs(data.error || 'Error al listar consultas.') + '</div>';
            return;
        }

        if (data.conversaciones.length === 0) {
            listEl.innerHTML = '<div class="text-center py-5 text-muted p-3">' +
                '<i class="bi bi-inbox fs-2 d-block mb-2 text-secondary opacity-50"></i>' +
                'Aún no has creado consultas de soporte. Haz clic en "Crear Nueva Consulta" para comunicarte con los administradores.' +
                '</div>';
            return;
        }

        let html = '';
        data.conversaciones.forEach(c => {
            const activaClass = (idSoporteActivo === c.id) ? 'active bg-primary-subtle text-primary border-primary' : '';
            const badgeEstado = (c.estado === 'ABIERTA') ? '<span class="badge bg-success-subtle text-success">Abierta</span>' : '<span class="badge bg-secondary-subtle text-secondary">Cerrada</span>';
            const badgeNoLeidos = (c.mensajesNoLeidos > 0) ? '<span class="badge bg-danger rounded-pill">' + c.mensajesNoLeidos + '</span>' : '';
            
            // Botón de eliminar papelera: EXCLUSIVAMENTE cuando el estado sea CERRADA
            let botonEliminar = '';
            if (c.estado === 'CERRADA') {
                botonEliminar = '<button type="button" class="btn btn-sm btn-outline-danger border-0 p-1 ms-1 rounded-circle" ' +
                    'title="Eliminar ticket cerrado" ' +
                    'onclick="event.stopPropagation(); confirmarEliminarTicketEmpresa(' + c.id + ', \'' + escapeHtmlJs(c.asunto) + '\')">' +
                    '<i class="bi bi-trash3-fill"></i>' +
                    '</button>';
            }

            html += '<div class="list-group-item list-group-item-action p-3 text-start d-flex justify-content-between align-items-center ' + activaClass + '" ' +
                'style="cursor: pointer;" ' +
                'onclick="seleccionarTicketSoporteEmpresa(' + c.id + ', \'' + escapeHtmlJs(c.asunto) + '\', \'' + c.estado + '\')">' +
                '<div class="flex-grow-1 overflow-hidden me-2">' +
                '<div class="d-flex justify-content-between align-items-start mb-1">' +
                '<strong class="small text-truncate" style="max-width: 70%;">' + escapeHtmlJs(c.asunto) + '</strong>' +
                '<div class="d-flex align-items-center gap-1">' + badgeNoLeidos + badgeEstado + '</div>' +
                '</div>' +
                '<div class="small text-muted d-flex justify-content-between" style="font-size: 0.75rem;">' +
                '<span>ID #' + c.id + '</span>' +
                '<span>' + (c.fechaActualizacion ? c.fechaActualizacion.substring(0, 10) : '') + '</span>' +
                '</div>' +
                '</div>' +
                botonEliminar +
                '</div>';
        });
        listEl.innerHTML = html;

        // Si la conversación actualmente activa ya no existe en la lista (por ejemplo fue eliminada), resetear selección
        const existeActiva = data.conversaciones.some(c => c.id === idSoporteActivo);
        if (!existeActiva) {
            idSoporteActivo = null;
            if (pollSoporte) clearInterval(pollSoporte);
            if (data.conversaciones.length > 0) {
                const first = data.conversaciones[0];
                seleccionarTicketSoporteEmpresa(first.id, first.asunto, first.estado);
            } else {
                limpiarPanelChatSoporteEmpresa();
            }
        }
    } catch (e) {
        listEl.innerHTML = '<div class="text-center py-4 text-muted p-3"><i class="bi bi-wifi-off text-warning fs-2 d-block mb-2"></i>Error de conexión.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cargarConversacionesSoporteEmpresa()">Reintentar</button></div></div>';
    }
}

function seleccionarTicketSoporteEmpresa(idConv, asunto, estado) {
    idSoporteActivo = idConv;
    document.getElementById('soporteConversacionIdActiva').value = idConv;
    document.getElementById('soporteTituloActivo').innerHTML = '<i class="bi bi-headset me-2 text-primary"></i><span>' + escapeHtmlJs(asunto) + '</span>';
    document.getElementById('soporteSubtituloActivo').textContent = 'Consulta #' + idConv + ' &bull; Soporte Administrativo PROPATH';

    const badge = document.getElementById('soporteEstadoBadge');
    badge.textContent = estado;
    badge.className = 'badge rounded-pill px-3 py-1 ' + (estado === 'ABIERTA' ? 'bg-success' : 'bg-secondary');

    const input = document.getElementById('soporteInputTexto');
    const btn = document.getElementById('btnEnviarSoporteEmpresa');
    input.disabled = (estado !== 'ABIERTA');
    btn.disabled = (estado !== 'ABIERTA');

    // Spinner inicial
    const cont = document.getElementById('cajaMensajesSoporteEmpresa');
    cont.innerHTML = '<div class="text-center py-5 text-muted"><div class="spinner-border spinner-border-sm text-primary mb-2" role="status"></div><div>Cargando mensajes...</div></div>';

    cargarMensajesSoporteEmpresa(idConv, false);

    if (pollSoporte) clearInterval(pollSoporte);
    pollSoporte = setInterval(() => {
        if (idSoporteActivo === idConv) {
            cargarMensajesSoporteEmpresa(idConv, true);
        }
    }, 4500);
}

async function cargarMensajesSoporteEmpresa(idConv, esPoll = false) {
    if (peticionEnCursoSoporte && esPoll) return;
    peticionEnCursoSoporte = true;

    try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 8000);

        const resp = await fetch('${pageContext.request.contextPath}/chat?accion=mensajesSoporte&idConversacion=' + encodeURIComponent(idConv), {
            signal: controller.signal,
            credentials: 'same-origin',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        });
        clearTimeout(timeoutId);

        if (resp.status === 401) {
            if (pollSoporte) clearInterval(pollSoporte);
            const cont = document.getElementById('cajaMensajesSoporteEmpresa');
            cont.innerHTML = '<div class="text-center py-5 text-danger"><i class="bi bi-shield-lock fs-1 d-block mb-2"></i>Tu sesión ha expirado.<div class="mt-2"><a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-sm btn-primary rounded-pill">Iniciar Sesión</a></div></div>';
            return;
        }

        if (!resp.ok) {
            if (!esPoll) {
                const cont = document.getElementById('cajaMensajesSoporteEmpresa');
                cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-exclamation-circle text-warning fs-1 d-block mb-2"></i>No fue posible cargar la conversación.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cargarMensajesSoporteEmpresa(' + idConv + ', false)">Reintentar</button></div></div>';
            }
            return;
        }

        const data = await resp.json();
        if (!data.exito) {
            if (!esPoll) {
                const cont = document.getElementById('cajaMensajesSoporteEmpresa');
                cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-exclamation-triangle text-warning fs-1 d-block mb-2"></i>' + escapeHtmlJs(data.error || 'Error al cargar mensajes.') + '</div>';
            }
            return;
        }

        const cont = document.getElementById('cajaMensajesSoporteEmpresa');
        if (data.mensajes.length === 0) {
            cont.innerHTML = '<div class="text-center py-5 text-muted">Aún no hay mensajes en esta consulta.</div>';
            return;
        }

        let html = '<div class="d-flex flex-column gap-3">';
        data.mensajes.forEach(m => {
            const esMio = (m.remitenteTipo === 'EMPRESA');
            const alignClass = esMio ? 'align-self-end text-end' : 'align-self-start text-start';
            const bgClass = esMio ? 'bg-primary text-white' : 'bg-white text-dark border shadow-sm';
            const hora = m.fechaEnvio ? m.fechaEnvio.substring(11, 16) : '';
            const fecha = m.fechaEnvio ? m.fechaEnvio.substring(0, 10) : '';

            html += '<div class="' + alignClass + '" style="max-width: 82%;">' +
                '<div class="small fw-semibold mb-1 text-secondary">' + (esMio ? 'Tú (Empresa)' : escapeHtmlJs(m.nombreRemitente)) + '</div>' +
                '<div class="p-3 rounded-4 ' + bgClass + ' text-start" style="white-space: pre-wrap; word-break: break-word;">' +
                escapeHtmlJs(m.mensaje) +
                '</div>' +
                '<div class="text-muted" style="font-size: 0.72rem; margin-top: 2px;">' +
                fecha + ' ' + hora + (esMio ? (m.leido ? ' &bull; Leído por Admin' : ' &bull; Enviado') : '') +
                '</div>' +
                '</div>';
        });
        html += '</div>';

        const scrollBottom = cont.scrollHeight - cont.scrollTop - cont.clientHeight < 80;
        cont.innerHTML = html;
        if (!esPoll || scrollBottom) {
            cont.scrollTop = cont.scrollHeight;
        }
    } catch (e) {
        if (!esPoll) {
            const cont = document.getElementById('cajaMensajesSoporteEmpresa');
            cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-wifi-off text-warning fs-1 d-block mb-2"></i>Tiempo de espera agotado al conectar con el servidor.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cargarMensajesSoporteEmpresa(' + idConv + ', false)">Reintentar</button></div></div>';
        }
    } finally {
        peticionEnCursoSoporte = false;
    }
}

async function enviarMensajeSoporteEmpresa(e) {
    e.preventDefault();
    if (!idSoporteActivo) return;
    const input = document.getElementById('soporteInputTexto');
    const msg = input.value.trim();
    if (!msg) return;

    const btn = document.getElementById('btnEnviarSoporteEmpresa');
    btn.disabled = true;
    input.disabled = true;

    try {
        const formData = new URLSearchParams();
        formData.append('accion', 'enviarSoporte');
        formData.append('idConversacion', idSoporteActivo);
        formData.append('mensaje', msg);

        const resp = await fetch('${pageContext.request.contextPath}/chat', {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: formData.toString()
        });

        if (resp.status === 401) {
            alert('Tu sesión ha expirado. Por favor inicia sesión nuevamente.');
            window.location.href = '${pageContext.request.contextPath}/login.jsp';
            return;
        }

        const data = await resp.json();
        if (data.exito) {
            input.value = '';
            await cargarMensajesSoporteEmpresa(idSoporteActivo, false);
            cargarConversacionesSoporteEmpresa();
        } else {
            alert(data.error || 'No se pudo enviar el mensaje.');
            await cargarMensajesSoporteEmpresa(idSoporteActivo, false);
        }
    } catch (err) {
        alert('Error de conexión al enviar el mensaje.');
    } finally {
        btn.disabled = false;
        input.disabled = false;
        input.focus();
    }
}

async function crearTicketSoporteEmpresa(e) {
    e.preventDefault();
    const asunto = document.getElementById('soporteNuevoAsunto').value.trim();
    const mensaje = document.getElementById('soporteNuevoMensaje').value.trim();
    if (!asunto || !mensaje) return;

    const btn = document.getElementById('btnCrearTicketSoporte');
    btn.disabled = true;

    try {
        const formData = new URLSearchParams();
        formData.append('accion', 'crearSoporte');
        formData.append('asunto', asunto);
        formData.append('mensaje', mensaje);

        const resp = await fetch('${pageContext.request.contextPath}/chat', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: formData.toString()
        });
        const data = await resp.json();
        if (data.exito) {
            document.getElementById('soporteNuevoAsunto').value = '';
            document.getElementById('soporteNuevoMensaje').value = '';
            bootstrap.Modal.getOrCreateInstance(document.getElementById('modalNuevoTicketSoporte')).hide();
            cambiarSeccionEmpresa('soporte');
            cargarConversacionesSoporteEmpresa();
            seleccionarTicketSoporteEmpresa(data.idConversacion, asunto, 'ABIERTA');
        } else {
            alert(data.error || 'Error al crear la consulta.');
        }
    } catch (err) {
        alert('Error de conexión.');
    } finally {
        btn.disabled = false;
    }
}

function limpiarPanelChatSoporteEmpresa() {
    idSoporteActivo = null;
    document.getElementById('soporteConversacionIdActiva').value = '';
    document.getElementById('soporteTituloActivo').innerHTML = '<i class="bi bi-headset"></i><span>Selecciona una consulta</span>';
    document.getElementById('soporteSubtituloActivo').textContent = 'Conversación oficial con Administrador';
    const badge = document.getElementById('soporteEstadoBadge');
    badge.textContent = '—';
    badge.className = 'badge bg-secondary rounded-pill px-3 py-1';
    document.getElementById('soporteInputTexto').disabled = true;
    document.getElementById('btnEnviarSoporteEmpresa').disabled = true;
    document.getElementById('cajaMensajesSoporteEmpresa').innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-chat-square-text fs-1 d-block mb-2 text-secondary opacity-50"></i>Selecciona un ticket del panel izquierdo para ver los mensajes.</div>';
}

async function confirmarEliminarTicketEmpresa(idConv, asunto) {
    const mensaje = '¿Estás seguro de que deseas eliminar este ticket? Esta acción eliminará también su historial de mensajes.';
    if (!confirm(mensaje)) {
        return;
    }

    try {
        const formData = new URLSearchParams();
        formData.append('accion', 'eliminarTicketSoporte');
        formData.append('idConversacion', idConv);

        const resp = await fetch('${pageContext.request.contextPath}/chat', {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: formData.toString()
        });

        if (resp.status === 401) {
            alert('Tu sesión ha expirado.');
            window.location.href = '${pageContext.request.contextPath}/login.jsp';
            return;
        }

        const data = await resp.json();
        if (data.exito) {
            if (idSoporteActivo === idConv) {
                limpiarPanelChatSoporteEmpresa();
            }
            await cargarConversacionesSoporteEmpresa();
        } else {
            alert(data.error || 'No se pudo eliminar el ticket.');
        }
    } catch (e) {
        alert('Error de conexión al eliminar el ticket.');
    }
}

function escapeHtmlJs(text) {
    if (!text) return '';
    return text.replace(/&/g, "&amp;")
               .replace(/</g, "&lt;")
               .replace(/>/g, "&gt;")
               .replace(/"/g, "&quot;")
               .replace(/'/g, "&#039;");
}

window.confirmarEliminarTicketEmpresa = confirmarEliminarTicketEmpresa;
window.limpiarPanelChatSoporteEmpresa = limpiarPanelChatSoporteEmpresa;
window.abrirChatPostulacionEmpresa = abrirChatPostulacionEmpresa;
window.enviarMensajeChatPostulacionEmpresa = enviarMensajeChatPostulacionEmpresa;
window.cargarConversacionesSoporteEmpresa = cargarConversacionesSoporteEmpresa;
window.seleccionarTicketSoporteEmpresa = seleccionarTicketSoporteEmpresa;
window.enviarMensajeSoporteEmpresa = enviarMensajeSoporteEmpresa;
window.crearTicketSoporteEmpresa = crearTicketSoporteEmpresa;
window.cambiarSeccionEmpresa = cambiarSeccionEmpresa;
window.verPostulantesDeOferta = verPostulantesDeOferta;
window.filtrarOfertasEmpresa = filtrarOfertasEmpresa;
window.filtrarPostulantesEmpresa = filtrarPostulantesEmpresa;
window.filtrarEntrevistasEmpresa = filtrarEntrevistasEmpresa;
window.abrirModalEditarOferta = abrirModalEditarOferta;
window.verDetalleOfertaEmpresa = verDetalleOfertaEmpresa;
window.verDetalleEntrevistaEmpresa = verDetalleEntrevistaEmpresa;
window.abrirEvaluacion = abrirEvaluacion;
window.abrirModalRechazo = abrirModalRechazo;
window.abrirEntrevista = abrirEntrevista;
window.editarEntrevista = editarEntrevista;
window.cambiarModalidadEntrevista = cambiarModalidadEntrevista;
</script>
<script src="${pageContext.request.contextPath}/js/bootstrap6-compat.js"></script>
    <script type="module" src="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/js/script.js"></script>
<%@include file="/includes/modal-cambio-correo.jsp"%>
<script src="${pageContext.request.contextPath}/js/csrf-protection.js"></script>
<script src="${pageContext.request.contextPath}/js/mejoras-grupos-3-4.js"></script>
<script>
const eventosCalendarioEmp = [
<% for (int idxEn = 0; idxEn < misEntrevistas.size(); idxEn++) {
    Entrevista enCal = misEntrevistas.get(idxEn);
    String fCal = enCal.getFecha() != null ? enCal.getFecha().replace("\"", "\\\"") : "";
    String hCal = enCal.getHora() != null ? enCal.getHora().replace("\"", "\\\"") : "";
    String tCal = enCal.getEstudiante() != null ? enCal.getEstudiante().replace("\\", "\\\\").replace("\"", "\\\"") : "Postulante";
    String eCal = enCal.getOferta() != null ? enCal.getOferta().replace("\\", "\\\\").replace("\"", "\\\"") : "";
    String mCal = enCal.getModalidad() != null ? enCal.getModalidad().replace("\"", "\\\"") : "";
    String lCal = enCal.getEnlaceLugar() != null ? enCal.getEnlaceLugar().replace("\\", "\\\\").replace("\"", "\\\"") : "";
    String sCal = enCal.getEstado() != null ? enCal.getEstado().replace("\"", "\\\"") : "PROGRAMADA";
    String oCal = enCal.getObservaciones() != null ? enCal.getObservaciones().replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ") : "";
%>
    <%= idxEn > 0 ? "," : "" %>{ fecha: "<%= fCal %>", hora: "<%= hCal %>", titulo: "<%= tCal %>", subtitulo: "<%= eCal %>", modalidad: "<%= mCal %>", lugar: "<%= lCal %>", estado: "<%= sCal %>", observaciones: "<%= oCal %>" }
<% } %>
];

function cambiarVistaEntrevistasEmp(modo) {
    const listaEl = document.getElementById('contenedorListaEntEmp');
    const calEl = document.getElementById('contenedorCalendarioEntEmp');
    const btnL = document.getElementById('btnVistaListaEntEmp');
    const btnC = document.getElementById('btnVistaCalEntEmp');
    const esCal = (modo === 'calendario');
    if (listaEl) listaEl.classList.toggle('d-none', esCal);
    if (calEl) calEl.classList.toggle('d-none', !esCal);
    if (btnL) { btnL.classList.toggle('btn-primary', !esCal); btnL.classList.toggle('btn-outline-primary', esCal); }
    if (btnC) { btnC.classList.toggle('btn-primary', esCal); btnC.classList.toggle('btn-outline-primary', !esCal); }
    if (esCal && window.ProPathCalendario) {
        window.ProPathCalendario.init('calendarioEntrevistasEmp', eventosCalendarioEmp, function (ev) {
            alert('Postulante: ' + ev.titulo + '\nOferta: ' + ev.subtitulo + '\nFecha: ' + ev.fecha + ' ' + ev.hora + '\nModalidad: ' + ev.modalidad + '\nLugar/Enlace: ' + ev.lugar + '\nEstado: ' + ev.estado + (ev.observaciones ? '\nObs: ' + ev.observaciones : ''));
        });
    }
}
window.cambiarVistaEntrevistasEmp = cambiarVistaEntrevistasEmp;
</script>
<script src="${pageContext.request.contextPath}/js/verificacion-correo-perfil.js"></script>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        if (window.ProPathCambioCorreo) {
            window.ProPathCambioCorreo.inicializar('${pageContext.request.contextPath}');
            window.ProPathCambioCorreo.vincularCampoCorreo({
                inputId: 'correoPerfilEmpresa',
                btnValidarId: 'btnValidarCorreoEmpresa',
                estadoId: 'estadoCorreoEmpresa',
                formId: 'formEditarPerfilEmpresa',
                btnGuardarId: 'btnGuardarPerfilEmpresa',
                contextPath: '${pageContext.request.contextPath}'
            });
        }
    });
</script>
</body>
</html>
