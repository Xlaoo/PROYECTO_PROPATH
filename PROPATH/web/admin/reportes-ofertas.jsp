<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.propath.conexion.SeguridadUtil"%>
<%@page import="com.propath.dao.ReporteOfertaDAO"%>
<%@page import="com.propath.modelo.ReporteOferta"%>
<%@page import="com.propath.modelo.Usuario"%>
<%@page import="java.util.List"%>
<%
    Usuario usuarioLogueado = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuarioLogueado == null || !"ADMIN".equalsIgnoreCase(usuarioLogueado.getRol())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "reportes-ofertas");

    String filtroEstado = (String) request.getAttribute("filtroEstado");
    if (filtroEstado == null) {
        filtroEstado = request.getParameter("estado");
    }
    if (filtroEstado == null || filtroEstado.trim().isEmpty()) {
        filtroEstado = "TODOS";
    }
    @SuppressWarnings("unchecked")
    List<ReporteOferta> reportes = (List<ReporteOferta>) request.getAttribute("reportes");
    Integer pendientesObj = (Integer) request.getAttribute("pendientes");
    if (reportes == null || pendientesObj == null) {
        ReporteOfertaDAO reporteDAO = new ReporteOfertaDAO();
        if (reportes == null) reportes = reporteDAO.listarTodos(filtroEstado);
        if (pendientesObj == null) pendientesObj = reporteDAO.contarPendientes();
    }
    int pendientes = pendientesObj;
%>
<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reportes de Ofertas Sospechosas | ProPath Admin</title>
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
                        <i class="bi bi-shield-exclamation text-warning me-2"></i>Reportes de Ofertas Sospechosas
                    </h1>
                    <p class="text-muted small mb-0">Revisa las denuncias enviadas por estudiantes y toma acciones inmediatas sobre ofertas fraudulentas o inapropiadas.</p>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle rounded-pill px-3 py-2 fw-semibold">
                        <i class="bi bi-flag-fill me-1"></i><%= pendientes %> Pendiente(s)
                    </span>
                </div>
            </div>

            <!-- Filtro de Estado -->
            <div class="propath-card mb-4">
                <div class="propath-card-body py-3">
                    <form method="GET" action="${pageContext.request.contextPath}/admin/reportes-ofertas" class="row g-2 align-items-center">
                        <div class="col-12 col-md-4">
                            <select name="estado" class="form-select" onchange="this.form.submit()">
                                <option value="TODOS" <%= "TODOS".equalsIgnoreCase(filtroEstado) ? "selected" : "" %>>Todos los estados</option>
                                <option value="PENDIENTE" <%= "PENDIENTE".equalsIgnoreCase(filtroEstado) ? "selected" : "" %>>Pendientes</option>
                                <option value="REVISADO" <%= "REVISADO".equalsIgnoreCase(filtroEstado) ? "selected" : "" %>>Revisados</option>
                                <option value="OFERTA_CERRADA" <%= "OFERTA_CERRADA".equalsIgnoreCase(filtroEstado) ? "selected" : "" %>>Oferta Cerrada</option>
                                <option value="DESCARTADO" <%= "DESCARTADO".equalsIgnoreCase(filtroEstado) ? "selected" : "" %>>Descartados</option>
                            </select>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Tabla de Reportes -->
            <div class="propath-card">
                <div class="propath-card-header d-flex justify-content-between align-items-center">
                    <h2 class="propath-card-title h5 mb-0">Listado de Denuncias (<%= reportes.size() %>)</h2>
                </div>
                <div class="propath-card-body p-0">
                    <% if (reportes.isEmpty()) { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-shield-check fs-1 d-block mb-2 text-success opacity-75"></i>
                        No hay reportes de ofertas con el filtro seleccionado.
                    </div>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="ps-3">ID</th>
                                    <th>Oferta / Empresa</th>
                                    <th>Estudiante Reportante</th>
                                    <th>Motivo y Detalle</th>
                                    <th>Estado</th>
                                    <th class="text-end pe-3">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (ReporteOferta r : reportes) {
                                    String badgeCls = "bg-warning-subtle text-warning-emphasis";
                                    if ("OFERTA_CERRADA".equalsIgnoreCase(r.getEstado())) badgeCls = "bg-danger-subtle text-danger";
                                    else if ("REVISADO".equalsIgnoreCase(r.getEstado())) badgeCls = "bg-success-subtle text-success";
                                    else if ("DESCARTADO".equalsIgnoreCase(r.getEstado())) badgeCls = "bg-secondary-subtle text-secondary";
                                %>
                                <tr>
                                    <td class="ps-3 fw-semibold text-muted">#<%= r.getId() %></td>
                                    <td>
                                        <div class="fw-bold text-dark"><%= SeguridadUtil.escaparHtml(r.getTituloOferta()) %></div>
                                        <div class="small text-muted">
                                            <%= SeguridadUtil.escaparHtml(r.getEmpresaOferta()) %> &bull;
                                            <span class="badge bg-light text-dark border"><%= SeguridadUtil.escaparHtml(r.getEstadoOferta()) %></span>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="small fw-semibold text-dark"><%= SeguridadUtil.escaparHtml(r.getNombreEstudiante()) %></div>
                                        <div class="small text-muted"><%= SeguridadUtil.escaparHtml(r.getCorreoEstudiante()) %></div>
                                        <div class="text-muted" style="font-size:0.74rem;"><%= SeguridadUtil.escaparHtml(r.getFechaReporte() != null && r.getFechaReporte().length() >= 16 ? r.getFechaReporte().substring(0, 16) : r.getFechaReporte()) %></div>
                                    </td>
                                    <td style="max-width: 300px;">
                                        <span class="badge bg-warning-subtle text-dark border mb-1"><%= SeguridadUtil.escaparHtml(r.getMotivo()) %></span>
                                        <div class="small text-secondary text-break"><%= SeguridadUtil.escaparHtml(r.getDescripcion()) %></div>
                                        <% if (r.getRespuestaAdmin() != null && !r.getRespuestaAdmin().trim().isEmpty()) { %>
                                        <div class="small text-primary mt-1"><strong>Resolución:</strong> <%= SeguridadUtil.escaparHtml(r.getRespuestaAdmin()) %></div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span class="badge <%= badgeCls %> rounded-pill px-3 py-1"><%= SeguridadUtil.escaparHtml(r.getEstado()) %></span>
                                    </td>
                                    <td class="text-end pe-3">
                                        <div class="d-inline-flex flex-wrap justify-content-end gap-1">
                                            <button type="button" class="btn btn-sm btn-danger rounded-pill px-2 py-1"
                                                    onclick="resolverReporte(<%= r.getId() %>, 'OFERTA_CERRADA')" title="Cerrar oferta y marcar resuelto">
                                                <i class="bi bi-x-octagon me-1"></i>Cerrar oferta
                                            </button>
                                            <button type="button" class="btn btn-sm btn-outline-success rounded-pill px-2 py-1"
                                                    onclick="resolverReporte(<%= r.getId() %>, 'REVISADO')" title="Marcar como revisado">
                                                <i class="bi bi-check2-circle"></i>
                                            </button>
                                            <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-2 py-1"
                                                    onclick="resolverReporte(<%= r.getId() %>, 'DESCARTADO')" title="Descartar reporte">
                                                <i class="bi bi-slash-circle"></i>
                                            </button>
                                        </div>
                                    </td>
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
<script>
async function resolverReporte(idReporte, nuevoEstado) {
    const accionTxt = nuevoEstado === 'OFERTA_CERRADA'
        ? 'CERRAR esta oferta y marcar el reporte como atendido'
        : 'marcar este reporte como ' + nuevoEstado;
    const respuesta = prompt('Ingresa una nota de resolución para ' + accionTxt + ':', nuevoEstado === 'OFERTA_CERRADA' ? 'Oferta cerrada por incumplimiento de políticas.' : 'Revisado por administración.');
    if (respuesta === null) return;

    const params = new URLSearchParams();
    params.append('accion', 'resolverReporteOferta');
    params.append('id', idReporte);
    params.append('estado', nuevoEstado);
    params.append('respuesta', respuesta);

    try {
        const res = await fetch('${pageContext.request.contextPath}/admin/accion', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-Requested-With': 'XMLHttpRequest' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.exito) {
            window.location.reload();
        } else {
            alert(data.mensaje || 'No se pudo actualizar el reporte.');
        }
    } catch (e) {
        alert('Error de conexión: ' + e.message);
    }
}
</script>
</body>
</html>
