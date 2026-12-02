<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.propath.conexion.SeguridadUtil"%>
<%@page import="com.propath.dao.HistorialActividadDAO"%>
<%@page import="com.propath.modelo.ActividadHistorial"%>
<%@page import="com.propath.modelo.Usuario"%>
<%@page import="java.util.List"%>
<%
    Usuario usuarioLogueado = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuarioLogueado == null || !"ADMIN".equalsIgnoreCase(usuarioLogueado.getRol())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "historial");

    String filtroRol = (String) request.getAttribute("filtroRol");
    String filtroModulo = (String) request.getAttribute("filtroModulo");
    String busqueda = (String) request.getAttribute("busqueda");
    if (filtroRol == null) filtroRol = request.getParameter("rol");
    if (filtroModulo == null) filtroModulo = request.getParameter("modulo");
    if (busqueda == null) busqueda = request.getParameter("busqueda");
    if (filtroRol == null || filtroRol.trim().isEmpty()) filtroRol = "TODOS";
    if (filtroModulo == null || filtroModulo.trim().isEmpty()) filtroModulo = "TODOS";
    if (busqueda == null) busqueda = "";

    @SuppressWarnings("unchecked")
    List<ActividadHistorial> actividades = (List<ActividadHistorial>) request.getAttribute("actividades");
    if (actividades == null) {
        HistorialActividadDAO histDAO = new HistorialActividadDAO();
        actividades = histDAO.listarGlobal(filtroRol, filtroModulo, busqueda, 150);
    }
%>
<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Historial de Actividad | ProPath Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css?v=upn5">
</head>
<body>
<div class="admin-layout">
    <jsp:include page="/admin/includes/sidebar.jsp" />

    <main class="admin-main">
        <jsp:include page="/admin/includes/topbar.jsp" />

        <div class="admin-content">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                <div>
                    <h1 class="h3 fw-bold text-dark mb-1">
                        <i class="bi bi-clock-history text-primary me-2"></i>Historial de Actividad de la Plataforma
                    </h1>
                    <p class="text-muted small mb-0">Bitácora de auditoría con las acciones realizadas por administradores, empresas y estudiantes.</p>
                </div>
                <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded-pill px-3 py-2 fw-semibold">
                    <%= actividades.size() %> evento(s) mostrados
                </span>
            </div>

            <!-- Filtros -->
            <div class="propath-card mb-4">
                <div class="propath-card-body py-3">
                    <form method="GET" action="${pageContext.request.contextPath}/admin/historial" class="row g-2 align-items-center">
                        <div class="col-12 col-md-4">
                            <input type="text" name="busqueda" class="form-control" placeholder="Buscar por acción, detalle o correo..."
                                   value="<%= SeguridadUtil.escaparHtml(busqueda) %>">
                        </div>
                        <div class="col-6 col-md-3">
                            <select name="rol" class="form-select">
                                <option value="TODOS" <%= "TODOS".equalsIgnoreCase(filtroRol) ? "selected" : "" %>>Todos los roles</option>
                                <option value="ADMIN" <%= "ADMIN".equalsIgnoreCase(filtroRol) ? "selected" : "" %>>Administrador</option>
                                <option value="EMPRESA" <%= "EMPRESA".equalsIgnoreCase(filtroRol) ? "selected" : "" %>>Empresa</option>
                                <option value="ESTUDIANTE" <%= "ESTUDIANTE".equalsIgnoreCase(filtroRol) ? "selected" : "" %>>Estudiante</option>
                            </select>
                        </div>
                        <div class="col-6 col-md-3">
                            <select name="modulo" class="form-select">
                                <option value="TODOS" <%= "TODOS".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Todos los módulos</option>
                                <option value="AUTENTICACION" <%= "AUTENTICACION".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Autenticación</option>
                                <option value="OFERTAS" <%= "OFERTAS".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Ofertas</option>
                                <option value="POSTULACIONES" <%= "POSTULACIONES".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Postulaciones</option>
                                <option value="ENTREVISTAS" <%= "ENTREVISTAS".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Entrevistas</option>
                                <option value="FAVORITOS" <%= "FAVORITOS".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Favoritos</option>
                                <option value="REPORTES" <%= "REPORTES".equalsIgnoreCase(filtroModulo) ? "selected" : "" %>>Reportes</option>
                            </select>
                        </div>
                        <div class="col-12 col-md-2 d-grid">
                            <button type="submit" class="btn btn-primary rounded-pill">
                                <i class="bi bi-funnel me-1"></i>Filtrar
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Tabla de Bitácora -->
            <div class="propath-card">
                <div class="propath-card-body p-0">
                    <% if (actividades.isEmpty()) { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-journal-text fs-1 d-block mb-2 opacity-50"></i>
                        No se encontraron registros de actividad con los criterios indicados.
                    </div>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="ps-3" style="width: 165px;">Fecha / Hora</th>
                                    <th style="width: 115px;">Rol</th>
                                    <th style="width: 210px;">Usuario</th>
                                    <th style="width: 140px;">Módulo</th>
                                    <th style="width: 170px;">Acción</th>
                                    <th>Descripción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (ActividadHistorial act : actividades) {
                                    String rolCls = "bg-secondary-subtle text-secondary";
                                    if ("ADMIN".equalsIgnoreCase(act.getRol())) rolCls = "bg-danger-subtle text-danger";
                                    else if ("EMPRESA".equalsIgnoreCase(act.getRol())) rolCls = "bg-info-subtle text-info-emphasis";
                                    else if ("ESTUDIANTE".equalsIgnoreCase(act.getRol())) rolCls = "bg-primary-subtle text-primary";
                                %>
                                <tr>
                                    <td class="ps-3 small text-muted">
                                        <%= SeguridadUtil.escaparHtml(act.getFechaRegistro() != null && act.getFechaRegistro().length() >= 19 ? act.getFechaRegistro().substring(0, 19) : act.getFechaRegistro()) %>
                                    </td>
                                    <td><span class="badge <%= rolCls %> rounded-pill"><%= SeguridadUtil.escaparHtml(act.getRol()) %></span></td>
                                    <td>
                                        <div class="small fw-semibold text-dark"><%= SeguridadUtil.escaparHtml(act.getNombreUsuario()) %></div>
                                        <% if (act.getCorreoUsuario() != null) { %>
                                        <div class="text-muted" style="font-size:0.75rem;"><%= SeguridadUtil.escaparHtml(act.getCorreoUsuario()) %></div>
                                        <% } %>
                                    </td>
                                    <td><span class="badge bg-light text-dark border"><%= SeguridadUtil.escaparHtml(act.getModulo()) %></span></td>
                                    <td class="small fw-semibold text-primary"><%= SeguridadUtil.escaparHtml(act.getAccion()) %></td>
                                    <td class="small text-dark"><%= SeguridadUtil.escaparHtml(act.getDescripcion()) %></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </main>
</div>

<script src="${pageContext.request.contextPath}/js/bootstrap6-compat.js"></script>
    <script type="module" src="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
