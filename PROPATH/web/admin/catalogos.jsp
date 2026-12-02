<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.propath.conexion.SeguridadUtil"%>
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

    @SuppressWarnings("unchecked")
    List<Universidad> universidades = (List<Universidad>) request.getAttribute("universidades");
    @SuppressWarnings("unchecked")
    List<Carrera> carreras = (List<Carrera>) request.getAttribute("carreras");
    if (universidades == null || carreras == null) {
        CatalogoDAO catalogoDAO = new CatalogoDAO();
        if (universidades == null) universidades = catalogoDAO.listarTodasUniversidades();
        if (carreras == null) carreras = catalogoDAO.listarTodasCarreras();
    }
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
                                            <th class="text-end pe-3" style="width: 210px;">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Universidad u : universidades) {
                                            String uniNomEsc = SeguridadUtil.escaparHtml(u.getNombre());
                                            String uniSigEsc = SeguridadUtil.escaparHtml(u.getSiglas());
                                            String uniTipoEsc = SeguridadUtil.escaparHtml(u.getTipo());
                                            String uniEstEsc = SeguridadUtil.escaparHtml(u.getEstado());
                                        %>
                                        <tr>
                                            <td class="ps-3 fw-semibold text-muted">#<%= u.getId() %></td>
                                            <td class="fw-bold text-dark"><%= uniNomEsc %></td>
                                            <td><span class="badge bg-light text-dark border"><%= !uniSigEsc.isEmpty() ? uniSigEsc : "—" %></span></td>
                                            <td>
                                                <span class="badge <%= "PUBLICA".equalsIgnoreCase(u.getTipo()) ? "bg-info-subtle text-info border border-info-subtle" : "bg-primary-subtle text-primary border border-primary-subtle" %> rounded-pill">
                                                    <%= uniTipoEsc %>
                                                </span>
                                            </td>
                                            <td>
                                                <span class="badge-status <%= "ACTIVO".equalsIgnoreCase(u.getEstado()) ? "badge-activo" : "badge-inactivo" %>">
                                                    <%= uniEstEsc %>
                                                </span>
                                            </td>
                                            <td class="text-end pe-3">
                                                <div class="d-inline-flex gap-1">
                                                    <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-1"
                                                            data-id="<%= u.getId() %>"
                                                            data-nombre="<%= uniNomEsc %>"
                                                            data-siglas="<%= uniSigEsc %>"
                                                            data-tipo="<%= uniTipoEsc %>"
                                                            onclick="abrirEditarUniversidad(this)" title="Editar universidad">
                                                        <i class="bi bi-pencil-fill"></i>
                                                    </button>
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
                                                </div>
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
                                            <th class="text-end pe-3" style="width: 210px;">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Carrera c : carreras) {
                                            String carNomEsc = SeguridadUtil.escaparHtml(c.getNombre());
                                            String carAreaEsc = SeguridadUtil.escaparHtml(c.getArea() != null ? c.getArea() : "General");
                                            String carEstEsc = SeguridadUtil.escaparHtml(c.getEstado());
                                        %>
                                        <tr>
                                            <td class="ps-3 fw-semibold text-muted">#<%= c.getId() %></td>
                                            <td class="fw-bold text-dark"><%= carNomEsc %></td>
                                            <td><span class="badge bg-light text-secondary border"><%= carAreaEsc %></span></td>
                                            <td>
                                                <span class="badge-status <%= "ACTIVO".equalsIgnoreCase(c.getEstado()) ? "badge-activo" : "badge-inactivo" %>">
                                                    <%= carEstEsc %>
                                                </span>
                                            </td>
                                            <td class="text-end pe-3">
                                                <div class="d-inline-flex gap-1">
                                                    <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-1"
                                                            data-id="<%= c.getId() %>"
                                                            data-nombre="<%= carNomEsc %>"
                                                            data-area="<%= carAreaEsc %>"
                                                            onclick="abrirEditarCarrera(this)" title="Editar carrera">
                                                        <i class="bi bi-pencil-fill"></i>
                                                    </button>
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
                                                </div>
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

<!-- Modal Editar Universidad -->
<div class="modal fade" id="modalEditarUniversidad" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title"><i class="bi bi-pencil-square me-2"></i>Editar Universidad</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="formEditarUni" onsubmit="actualizarUniversidad(event)">
                <input type="hidden" name="id" id="editUniId">
                <div class="modal-body modal-body-propath">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Nombre Oficial *</label>
                        <input type="text" class="form-control" name="nombre" id="editUniNombre" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Siglas / Acrónimo</label>
                        <input type="text" class="form-control" name="siglas" id="editUniSiglas" maxlength="20">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Tipo de Gestión *</label>
                        <select class="form-select" name="tipo" id="editUniTipo" required>
                            <option value="PUBLICA">Pública</option>
                            <option value="PRIVADA">Privada</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary rounded-pill px-4">Actualizar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Editar Carrera -->
<div class="modal fade" id="modalEditarCarrera" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title"><i class="bi bi-pencil-square me-2"></i>Editar Carrera Profesional</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="formEditarCar" onsubmit="actualizarCarrera(event)">
                <input type="hidden" name="id" id="editCarId">
                <div class="modal-body modal-body-propath">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Nombre de la Carrera *</label>
                        <input type="text" class="form-control" name="nombre" id="editCarNombre" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Área Académica</label>
                        <input type="text" class="form-control" name="area" id="editCarArea">
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary rounded-pill px-4">Actualizar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/bootstrap6-compat.js"></script>
    <script type="module" src="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/js/bootstrap.bundle.min.js"></script>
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
function abrirEditarUniversidad(btn) {
    document.getElementById('editUniId').value = btn.getAttribute('data-id') || '';
    document.getElementById('editUniNombre').value = btn.getAttribute('data-nombre') || '';
    document.getElementById('editUniSiglas').value = btn.getAttribute('data-siglas') || '';
    document.getElementById('editUniTipo').value = (btn.getAttribute('data-tipo') || 'PRIVADA').toUpperCase();
    bootstrap.Modal.getOrCreateInstance(document.getElementById('modalEditarUniversidad')).show();
}

async function actualizarUniversidad(event) {
    event.preventDefault();
    const formData = new FormData(event.target);
    const params = new URLSearchParams();
    params.append('accion', 'actualizarUniversidad');
    params.append('id', formData.get('id'));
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
            alert(data.mensaje || 'Error al actualizar.');
        }
    } catch (e) {
        alert('Error en la comunicación: ' + e.message);
    }
}

function abrirEditarCarrera(btn) {
    document.getElementById('editCarId').value = btn.getAttribute('data-id') || '';
    document.getElementById('editCarNombre').value = btn.getAttribute('data-nombre') || '';
    document.getElementById('editCarArea').value = btn.getAttribute('data-area') || '';
    bootstrap.Modal.getOrCreateInstance(document.getElementById('modalEditarCarrera')).show();
}

async function actualizarCarrera(event) {
    event.preventDefault();
    const formData = new FormData(event.target);
    const params = new URLSearchParams();
    params.append('accion', 'actualizarCarrera');
    params.append('id', formData.get('id'));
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
            alert(data.mensaje || 'Error al actualizar.');
        }
    } catch (e) {
        alert('Error en la comunicación: ' + e.message);
    }
}
</script>
</body>
</html>
