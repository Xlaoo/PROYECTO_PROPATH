<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.propath.conexion.SeguridadUtil"%>
<%@page import="com.propath.dao.HistorialActividadDAO"%>
<%@page import="com.propath.modelo.ActividadHistorial"%>
<%@page import="com.propath.modelo.Usuario"%>
<%@page import="java.util.List"%>
<%
    Usuario uHist = (Usuario) session.getAttribute("usuarioLogueado");
    List<ActividadHistorial> listaHistLocal = (uHist != null)
            ? new HistorialActividadDAO().listarPorUsuario(uHist.getId(), 40)
            : new java.util.ArrayList<>();
%>
<section id="sec-actividad" class="dashboard-section <%= "actividad".equalsIgnoreCase(request.getParameter("tab")) ? "active" : "" %>">
    <div class="propath-card mb-4">
        <div class="propath-card-header d-flex justify-content-between align-items-center flex-wrap gap-2">
            <div>
                <h2 class="propath-card-title h5 mb-0">
                    <i class="bi bi-clock-history me-2 text-primary"></i>Mi Historial de Actividad
                </h2>
                <p class="text-muted small mb-0">Registro cronológico de tus acciones recientes en ProPath.</p>
            </div>
            <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded-pill px-3 py-2">
                <%= listaHistLocal.size() %> eventos recientes
            </span>
        </div>
        <div class="propath-card-body p-0">
            <% if (listaHistLocal.isEmpty()) { %>
            <div class="text-center py-5 text-muted">
                <i class="bi bi-journal-text fs-1 d-block mb-2 opacity-50"></i>
                Aún no se registran actividades recientes en tu cuenta.
            </div>
            <% } else { %>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th class="ps-3" style="width: 170px;">Fecha y Hora</th>
                            <th style="width: 150px;">Módulo</th>
                            <th style="width: 190px;">Acción</th>
                            <th>Detalle</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (ActividadHistorial act : listaHistLocal) { %>
                        <tr>
                            <td class="ps-3 small text-muted">
                                <%= SeguridadUtil.escaparHtml(act.getFechaRegistro() != null && act.getFechaRegistro().length() >= 19 ? act.getFechaRegistro().substring(0, 19) : act.getFechaRegistro()) %>
                            </td>
                            <td>
                                <span class="badge bg-light text-dark border"><%= SeguridadUtil.escaparHtml(act.getModulo()) %></span>
                            </td>
                            <td class="small fw-semibold text-primary">
                                <%= SeguridadUtil.escaparHtml(act.getAccion()) %>
                            </td>
                            <td class="small text-dark">
                                <%= SeguridadUtil.escaparHtml(act.getDescripcion()) %>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
            <% } %>
        </div>
    </div>
</section>
