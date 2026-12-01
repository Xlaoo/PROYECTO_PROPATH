<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.propath.modelo.Usuario"%>
<%@page import="com.propath.modelo.Universidad"%>
<%@page import="com.propath.modelo.Carrera"%>
<%@page import="com.propath.dao.CatalogoDAO"%>
<%@page import="java.util.List"%>
<%
    Usuario usuarioLogueado = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuarioLogueado == null || !"ADMIN".equalsIgnoreCase(usuarioLogueado.getRol())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "catalogos");

    CatalogoDAO catalogoDAO = new CatalogoDAO();
    List<Universidad> universidades = catalogoDAO.listarTodasUniversidades();
    List<Carrera> carreras = catalogoDAO.listarTodasCarreras();
%>
<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión de Catálogos Académicos | ProPath Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
<div class="admin-layout">
    <jsp:include page="/admin/includes/sidebar.jsp" />

    <main class="admin-main">
        <jsp:include page="/admin/includes/topbar.jsp" />

        <div class="admin-content">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                <div>
                    <h1 class="h3 fw-bold text-dark mb-1">Catálogos de Universidades y Carreras</h1>
                    <p class="text-muted small mb-0">Administra las instituciones y carreras profesionales homologadas de la plataforma (SUNEDU / MINEDU).</p>
                </div>
            </div>

            <!-- Nav Tabs -->
            <ul class="nav nav-pills mb-4 gap-2" id="catalogosTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active rounded-pill fw-semibold" id="universidades-tab" data-bs-toggle="tab" data-bs-target="#tab-universidades" type="button" role="tab">
                        <i class="bi bi-bank me-2"></i>Universidades (<%= universidades.size() %>)
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link rounded-pill fw-semibold" id="carreras-tab" data-bs-toggle="tab" data-bs-target="#tab-carreras" type="button" role="tab">
                        <i class="bi bi-mortarboard me-2"></i>Carreras Profesionales (<%= carreras.size() %>)
                    </button>
                </li>
            </ul>

            <div class="tab-content" id="catalogosTabsContent">
                <!-- ================= TAB UNIVERSIDADES ================= -->
                <div class="tab-pane fade show active" id="tab-universidades" role="tabpanel">
                    <div class="propath-card mb-4">
                        <div class="propath-card-header d-flex justify-content-between align-items-center">
                            <h2 class="propath-card-title h5 mb-0"><i class="bi bi-bank-fill me-2"></i>Listado de Universidades</h2>
                            <button type="button" class="btn btn-sm btn-primary rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#modalNuevaUniversidad">
                                <i class="bi bi-plus-circle me-1"></i>Nueva Universidad
                            </button>
                        </div>
                        <div class="propath-card-body p-0">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th class="ps-3" style="width: 70px;">ID</th>
                                            <th>Nombre de la Universidad / Institución</th>
                                            <th style="width: 120px;">Siglas</th>
                                            <th style="width: 140px;">Tipo</th>
                                            <th style="width: 130px;">Estado</th>
                                            <th class="text-end pe-3" style="width: 140px;">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Universidad u : universidades) { %>
                                        <tr>
                                            <td class="ps-3 fw-semibold text-muted">#<%= u.getId() %></td>
                                            <td class="fw-bold text-dark"><%= u.getNombre() %></td>
                                            <td><span class="badge bg-light text-dark border"><%= u.getSiglas() != null ? u.getSiglas() : "—" %></span></td>
                                            <td>
                                                <span class="badge <%= "PUBLICA".equalsIgnoreCase(u.getTipo()) ? "bg-info-subtle text-info border border-info-subtle" : "bg-primary-subtle text-primary border border-primary-subtle" %> rounded-pill">
                                                    <%= u.getTipo() %>
                                                </span>
                                            </td>
                                            <td>
                                                <span class="badge-status <%= "ACTIVO".equalsIgnoreCase(u.getEstado()) ? "badge-activo" : "badge-inactivo" %>">
                                                    <%= u.getEstado() %>
                                                </span>
                                            </td>
                                            <td class="text-end pe-3">
                                                <% if ("ACTIVO".equalsIgnoreCase(u.getEstado())) { %>
                                                <button type="button" class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1"
                                                        onclick="cambiarEstadoUniversidad(<%= u.getId() %>, 'INACTIVO')">
                                                    <i class="bi bi-slash-circle me-1"></i>Desactivar
                                                </button>
                                                <% } else { %>
                                                <button type="button" class="btn btn-sm btn-outline-success rounded-pill px-2 py-1"
                                                        onclick="cambiarEstadoUniversidad(<%= u.getId() %>, 'ACTIVO')">
                                                    <i class="bi bi-check-circle me-1"></i>Activar
                                                </button>
                                                <% } %>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- ================= TAB CARRERAS ================= -->
                <div class="tab-pane fade" id="tab-carreras" role="tabpanel">
                    <div class="propath-card mb-4">
                        <div class="propath-card-header d-flex justify-content-between align-items-center">
                            <h2 class="propath-card-title h5 mb-0"><i class="bi bi-mortarboard-fill me-2"></i>Listado de Carreras Profesionales</h2>
                            <button type="button" class="btn btn-sm btn-primary rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#modalNuevaCarrera">
                                <i class="bi bi-plus-circle me-1"></i>Nueva Carrera
                            </button>
                        </div>
                        <div class="propath-card-body p-0">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th class="ps-3" style="width: 70px;">ID</th>
                                            <th>Nombre de la Carrera Profesional</th>
                                            <th style="width: 180px;">Área Académica</th>
                                            <th style="width: 130px;">Estado</th>
                                            <th class="text-end pe-3" style="width: 140px;">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Carrera c : carreras) { %>
                                        <tr>
                                            <td class="ps-3 fw-semibold text-muted">#<%= c.getId() %></td>
                                            <td class="fw-bold text-dark"><%= c.getNombre() %></td>
                                            <td><span class="badge bg-light text-secondary border"><%= c.getArea() != null ? c.getArea() : "General" %></span></td>
                                            <td>
                                                <span class="badge-status <%= "ACTIVO".equalsIgnoreCase(c.getEstado()) ? "badge-activo" : "badge-inactivo" %>">
                                                    <%= c.getEstado() %>
                                                </span>
                                            </td>
                                            <td class="text-end pe-3">
                                                <% if ("ACTIVO".equalsIgnoreCase(c.getEstado())) { %>
                                                <button type="button" class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1"
                                                        onclick="cambiarEstadoCarrera(<%= c.getId() %>, 'INACTIVO')">
                                                    <i class="bi bi-slash-circle me-1"></i>Desactivar
                                                </button>
                                                <% } else { %>
                                                <button type="button" class="btn btn-sm btn-outline-success rounded-pill px-2 py-1"
                                                        onclick="cambiarEstadoCarrera(<%= c.getId() %>, 'ACTIVO')">
                                                    <i class="bi bi-check-circle me-1"></i>Activar
                                                </button>
                                                <% } %>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- Modal Nueva Universidad -->
<div class="modal fade" id="modalNuevaUniversidad" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title"><i class="bi bi-bank me-2"></i>Registrar Universidad</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="formNuevaUni" onsubmit="guardarUniversidad(event)">
                <div class="modal-body modal-body-propath">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Nombre Oficial *</label>
                        <input type="text" class="form-control" name="nombre" placeholder="Ej. Universidad Nacional Mayor de San Marcos" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Siglas / Acrónimo</label>
                        <input type="text" class="form-control" name="siglas" placeholder="Ej. UNMSM" maxlength="20">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Tipo de Gestión *</label>
                        <select class="form-select" name="tipo" required>
                            <option value="PUBLICA">Pública</option>
                            <option value="PRIVADA" selected>Privada</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary rounded-pill px-4">Guardar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Nueva Carrera -->
<div class="modal fade" id="modalNuevaCarrera" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title"><i class="bi bi-mortarboard me-2"></i>Registrar Carrera Profesional</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="formNuevaCar" onsubmit="guardarCarrera(event)">
                <div class="modal-body modal-body-propath">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Nombre de la Carrera *</label>
                        <input type="text" class="form-control" name="nombre" placeholder="Ej. Ingeniería de Software" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Área Académica</label>
                        <input type="text" class="form-control" name="area" placeholder="Ej. Ingeniería y Tecnología">
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary rounded-pill px-4">Guardar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
async function guardarUniversidad(event) {
    event.preventDefault();
    const form = event.target;
    const formData = new FormData(form);
    const params = new URLSearchParams();
    params.append('accion', 'guardarUniversidad');
    params.append('nombre', formData.get('nombre'));
    params.append('siglas', formData.get('siglas') || '');
    params.append('tipo', formData.get('tipo'));

    try {
        const res = await fetch('${pageContext.request.contextPath}/admin/accion', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.exito) {
            window.location.reload();
        } else {
            alert(data.mensaje || 'Error al registrar.');
        }
    } catch (e) {
        alert('Error en la comunicación: ' + e.message);
    }
}

async function cambiarEstadoUniversidad(id, estado) {
    if (!confirm('¿Deseas cambiar el estado de esta universidad a ' + estado + '?')) return;
    const params = new URLSearchParams();
    params.append('accion', 'cambiarEstadoUniversidad');
    params.append('id', id);
    params.append('estado', estado);

    try {
        const res = await fetch('${pageContext.request.contextPath}/admin/accion', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.exito) {
            window.location.reload();
        } else {
            alert(data.mensaje || 'Error al actualizar.');
        }
    } catch (e) {
        alert('Error: ' + e.message);
    }
}

async function guardarCarrera(event) {
    event.preventDefault();
    const form = event.target;
    const formData = new FormData(form);
    const params = new URLSearchParams();
    params.append('accion', 'guardarCarrera');
    params.append('nombre', formData.get('nombre'));
    params.append('area', formData.get('area') || '');

    try {
        const res = await fetch('${pageContext.request.contextPath}/admin/accion', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.exito) {
            window.location.reload();
        } else {
            alert(data.mensaje || 'Error al registrar.');
        }
    } catch (e) {
        alert('Error en la comunicación: ' + e.message);
    }
}

async function cambiarEstadoCarrera(id, estado) {
    if (!confirm('¿Deseas cambiar el estado de esta carrera a ' + estado + '?')) return;
    const params = new URLSearchParams();
    params.append('accion', 'cambiarEstadoCarrera');
    params.append('id', id);
    params.append('estado', estado);

    try {
        const res = await fetch('${pageContext.request.contextPath}/admin/accion', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.exito) {
            window.location.reload();
        } else {
            alert(data.mensaje || 'Error al actualizar.');
        }
    } catch (e) {
        alert('Error: ' + e.message);
    }
}
</script>
</body>
</html>
