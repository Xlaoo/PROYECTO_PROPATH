<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.propath.modelo.Usuario"%>
<%
    request.setAttribute("activePage", "soporte");
    Usuario usuarioLogueado = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuarioLogueado == null || !"ADMIN".equalsIgnoreCase(usuarioLogueado.getRol())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Soporte y Consultas a Empresas - Panel Admin | ProPath</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css?v=upn4">
</head>
<body>
<div class="admin-layout">
    <%@include file="/admin/includes/sidebar.jsp"%>

    <main class="admin-main">
        <%@include file="/admin/includes/topbar.jsp"%>

        <div class="admin-content">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
                <div>
                    <h1 class="h4 fw-bold text-dark mb-1"><i class="bi bi-headset me-2 text-primary"></i>Mesa de Soporte Corporativo</h1>
                    <p class="text-muted small mb-0">Canal oficial de atención directa a empresas registradas en PROPATH.</p>
                </div>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3 fw-semibold shadow-sm" onclick="cargarConversacionesAdmin()">
                        <i class="bi bi-arrow-clockwise me-1"></i>Actualizar bandeja
                    </button>
                </div>
            </div>

            <div class="row g-4 align-items-stretch">
                <!-- Listado de Conversaciones / Tickets (Izquierda) -->
                <div class="col-12 col-lg-5">
                    <div class="propath-card mb-0 h-100 d-flex flex-column shadow-sm border rounded-4 overflow-hidden bg-white">
                        <div class="propath-card-header bg-light border-bottom p-3 d-flex justify-content-between align-items-center">
                            <h2 class="propath-card-title h6 mb-0 text-dark fw-bold">
                                <i class="bi bi-chat-left-text-fill me-2 text-primary"></i>Tickets de Empresas
                            </h2>
                            <span class="badge bg-primary rounded-pill px-2 py-1 small" id="cantTicketsBadge">0</span>
                        </div>
                        <div class="propath-card-body p-0 flex-grow-1 overflow-auto" style="min-height: 480px; max-height: 560px;">
                            <div class="list-group list-group-flush" id="listaTicketsAdmin">
                                <div class="text-center py-5 text-muted">
                                    <div class="spinner-border spinner-border-sm text-primary mb-2" role="status"></div>
                                    <div class="small">Cargando tickets de soporte...</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Panel de Chat / Respuesta (Derecha) -->
                <div class="col-12 col-lg-7">
                    <div class="propath-card mb-0 h-100 d-flex flex-column shadow-sm border rounded-4 overflow-hidden bg-white" id="panelChatAdmin">
                        <div class="propath-card-header bg-light border-bottom p-3 d-flex justify-content-between align-items-center flex-wrap gap-2">
                            <div class="min-w-0" style="max-width: 70%;">
                                <h2 class="h6 mb-1 text-dark fw-bold text-truncate" id="chatAdminTitulo">
                                    <span>Selecciona una consulta</span>
                                </h2>
                                <div class="small text-muted text-truncate" id="chatAdminSubtitulo">Atención de soporte al cliente corporativo</div>
                            </div>
                            <div class="d-flex align-items-center gap-2">
                                <span class="badge bg-secondary rounded-pill px-3 py-1 text-uppercase" id="chatAdminEstadoBadge">—</span>
                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-2 py-1 d-none" id="btnCambiarEstadoTicket" onclick="toggleEstadoTicketAdmin()">
                                    <i class="bi bi-toggle-on me-1"></i><span id="btnCambiarEstadoTexto">Cerrar ticket</span>
                                </button>
                            </div>
                        </div>
                        <div class="propath-card-body flex-grow-1 p-3 overflow-auto" id="cajaMensajesAdmin" style="min-height: 380px; max-height: 440px; background-color: #f8fafc;">
                            <div class="text-center py-5 text-muted">
                                <i class="bi bi-chat-square-quote fs-1 d-block mb-2 text-secondary opacity-50"></i>
                                Selecciona un ticket del panel izquierdo para ver los mensajes y responder a la empresa.
                            </div>
                        </div>
                        <div class="p-3 border-top bg-white">
                            <form id="formRespuestaAdmin" onsubmit="enviarMensajeAdmin(event)">
                                <input type="hidden" id="chatAdminIdConversacion" value="">
                                <div class="input-group">
                                    <textarea class="form-control" id="chatAdminInputTexto" rows="1" maxlength="2000" placeholder="Escribe una respuesta para la empresa..." disabled required style="resize: none;"></textarea>
                                    <button class="btn btn-primary px-4 fw-semibold rounded-end" type="submit" id="btnChatAdminEnviar" disabled>
                                        <i class="bi bi-send-fill me-1"></i>Responder
                                    </button>
                                </div>
                                <div id="alertaTicketCerrado" class="form-text text-muted small mt-1 d-none">
                                    <i class="bi bi-lock-fill me-1 text-warning"></i>Este ticket se encuentra cerrado. Puedes reabrirlo con el botón superior para enviar respuestas.
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<script src="${pageContext.request.contextPath}/js/bootstrap6-compat.js"></script>
    <script type="module" src="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.1/dist/js/bootstrap.bundle.min.js"></script>
<script type="module" src="${pageContext.request.contextPath}/js/script.js"></script>
<script>
let idConvAdminActiva = null;
let estadoTicketActivo = null;
let pollAdmin = null;
let peticionEnCursoAdmin = false;

document.addEventListener('DOMContentLoaded', function () {
    cargarConversacionesAdmin();
});

async function cargarConversacionesAdmin() {
    const listEl = document.getElementById('listaTicketsAdmin');
    try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 8000);

        const resp = await fetch('${pageContext.request.contextPath}/chat?accion=listarConversacionesSoporte', {
            signal: controller.signal,
            credentials: 'same-origin',
            cache: 'no-store',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        });
        clearTimeout(timeoutId);

        if (resp.status === 401) {
            listEl.innerHTML = '<div class="text-center py-5 text-danger p-3"><i class="bi bi-shield-lock fs-2 d-block mb-2"></i>Sesión expirada.<div class="mt-2"><a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-sm btn-primary rounded-pill">Iniciar Sesión</a></div></div>';
            return;
        }

        if (!resp.ok) {
            let detalle = 'HTTP ' + resp.status;
            try {
                const errData = await resp.json();
                if (errData && errData.error) detalle += ': ' + errData.error;
            } catch (_) {}
            console.error('Error HTTP al listar tickets de soporte:', detalle);
            listEl.innerHTML = '<div class="text-center py-4 text-muted p-3"><i class="bi bi-exclamation-circle text-warning fs-2 d-block mb-2"></i>No se pudieron cargar los tickets (' + escapeHtml(detalle) + ').<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cargarConversacionesAdmin()">Reintentar</button></div></div>';
            return;
        }

        const data = await resp.json();
        if (!data.exito) {
            console.error('Respuesta no exitosa al listar tickets:', data);
            listEl.innerHTML = '<div class="text-center py-4 text-muted p-3">' + escapeHtml(data.error || 'Error al listar tickets.') + '</div>';
            return;
        }

        if (data.conversaciones.length === 0) {
            document.getElementById('cantTicketsBadge').textContent = '0';
            if (pollAdmin) {
                clearInterval(pollAdmin);
                pollAdmin = null;
            }
            limpiarPanelChatAdmin();
            listEl.innerHTML = '<div class="text-center py-5 text-muted p-3">' +
                '<i class="bi bi-inbox fs-2 d-block mb-2 text-secondary opacity-50"></i>' +
                'No hay tickets de soporte registrados por las empresas.' +
                '</div>';
            return;
        }

        document.getElementById('cantTicketsBadge').textContent = data.conversaciones.length;
        let html = '';
        data.conversaciones.forEach(c => {
            const activaClass = (idConvAdminActiva === c.id) ? 'active bg-primary-subtle text-primary border-primary' : '';
            const badgeEstado = (c.estado === 'ABIERTA') ? '<span class="badge bg-success-subtle text-success">Abierta</span>' : '<span class="badge bg-secondary-subtle text-secondary">Cerrada</span>';
            const badgeNoLeidos = (c.mensajesNoLeidos > 0) ? '<span class="badge bg-danger rounded-pill">' + c.mensajesNoLeidos + '</span>' : '';

            // Botón de eliminar papelera: EXCLUSIVAMENTE cuando el estado sea CERRADA
            let botonEliminar = '';
            if (c.estado === 'CERRADA') {
                botonEliminar = '<button type="button" class="btn btn-sm btn-outline-danger border-0 p-1 ms-1 rounded-circle" ' +
                    'title="Eliminar ticket cerrado" ' +
                    'data-id="' + c.id + '" ' +
                    'data-asunto="' + escapeHtml(c.asunto) + '" ' +
                    'onclick="confirmarEliminarTicketAdminDesdeBtn(event, this)">' +
                    '<i class="bi bi-trash3-fill"></i>' +
                    '</button>';
            }

            html += '<div class="list-group-item list-group-item-action p-3 text-start d-flex justify-content-between align-items-center ' + activaClass + '" ' +
                'style="cursor: pointer;" ' +
                'data-id="' + c.id + '" ' +
                'data-empresa="' + escapeHtml(c.empresaNombre) + '" ' +
                'data-asunto="' + escapeHtml(c.asunto) + '" ' +
                'data-estado="' + escapeHtml(c.estado) + '" ' +
                'onclick="seleccionarTicketAdminDesdeItem(this)">' +
                '<div class="flex-grow-1 overflow-hidden me-2">' +
                '<div class="d-flex justify-content-between align-items-start mb-1">' +
                '<strong class="text-dark small text-truncate" style="max-width: 65%;">' + escapeHtml(c.empresaNombre) + '</strong>' +
                '<div class="d-flex align-items-center gap-1">' + badgeNoLeidos + badgeEstado + '</div>' +
                '</div>' +
                '<div class="small text-secondary mb-1 text-truncate">' + escapeHtml(c.asunto) + '</div>' +
                '<div class="small text-muted d-flex justify-content-between" style="font-size: 0.75rem;">' +
                '<span>ID #' + c.id + '</span>' +
                '<span>' + (c.fechaActualizacion ? c.fechaActualizacion.substring(0, 10) : '') + '</span>' +
                '</div>' +
                '</div>' +
                botonEliminar +
                '</div>';
        });
        listEl.innerHTML = html;

        // Si la conversación actualmente activa ya no existe en la lista (inicial o eliminada), seleccionar la primera disponible
        const existeActiva = data.conversaciones.some(c => c.id === idConvAdminActiva);
        if (!existeActiva) {
            idConvAdminActiva = null;
            if (pollAdmin) {
                clearInterval(pollAdmin);
                pollAdmin = null;
            }
            if (data.conversaciones.length > 0) {
                const first = data.conversaciones[0];
                seleccionarTicketAdmin(first.id, first.empresaNombre, first.asunto, first.estado);
            } else {
                limpiarPanelChatAdmin();
            }
        }
    } catch (e) {
        console.error('Error al cargar tickets de soporte (ADMIN):', e);
        const msgDetalle = (e && e.name === 'AbortError')
            ? 'Tiempo de espera agotado al conectar con el servidor.'
            : (e instanceof TypeError ? 'Error de conexión con el servidor.' : ('Error inesperado: ' + (e && e.message ? e.message : 'desconocido')));
        listEl.innerHTML = '<div class="text-center py-4 text-muted p-3"><i class="bi bi-wifi-off text-warning fs-2 d-block mb-2"></i>' + escapeHtml(msgDetalle) + '<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill" onclick="cargarConversacionesAdmin()">Reintentar</button></div></div>';
    }
}

function seleccionarTicketAdminDesdeItem(el) {
    const id = parseInt(el.getAttribute('data-id'), 10);
    const empresaNombre = el.getAttribute('data-empresa') || '';
    const asunto = el.getAttribute('data-asunto') || '';
    const estado = el.getAttribute('data-estado') || '';
    seleccionarTicketAdmin(id, empresaNombre, asunto, estado);
}

function confirmarEliminarTicketAdminDesdeBtn(event, btn) {
    if (event) event.stopPropagation();
    const id = parseInt(btn.getAttribute('data-id'), 10);
    const asunto = btn.getAttribute('data-asunto') || '';
    confirmarEliminarTicketAdmin(id, asunto);
}

function seleccionarTicketAdmin(idConv, empresaNombre, asunto, estado) {
    idConvAdminActiva = idConv;
    estadoTicketActivo = estado;
    document.getElementById('chatAdminIdConversacion').value = idConv;
    document.getElementById('chatAdminTitulo').innerHTML = '<i class="bi bi-building me-2 text-primary"></i><span>' + escapeHtml(empresaNombre) + '</span>';
    document.getElementById('chatAdminSubtitulo').textContent = 'Asunto: ' + asunto + ' • ID Ticket #' + idConv;

    // Resaltar visualmente el ticket seleccionado en la lista
    document.querySelectorAll('#listaTicketsAdmin > div[data-id]').forEach(item => {
        const esEste = parseInt(item.getAttribute('data-id'), 10) === idConv;
        item.classList.toggle('active', esEste);
        item.classList.toggle('bg-primary-subtle', esEste);
        item.classList.toggle('text-primary', esEste);
        item.classList.toggle('border-primary', esEste);
    });

    actualizarBadgeYBotonesEstado(estado);

    const input = document.getElementById('chatAdminInputTexto');
    const btn = document.getElementById('btnChatAdminEnviar');
    const alertaCerrado = document.getElementById('alertaTicketCerrado');
    input.disabled = (estado !== 'ABIERTA');
    btn.disabled = (estado !== 'ABIERTA');
    if (alertaCerrado) {
        alertaCerrado.classList.toggle('d-none', estado === 'ABIERTA');
    }

    // Spinner inicial
    const cont = document.getElementById('cajaMensajesAdmin');
    cont.innerHTML = '<div class="text-center py-5 text-muted"><div class="spinner-border spinner-border-sm text-primary mb-2" role="status"></div><div>Cargando mensajes...</div></div>';

    cargarMensajesTicketAdmin(idConv, false);

    if (pollAdmin) clearInterval(pollAdmin);
    pollAdmin = setInterval(() => {
        if (idConvAdminActiva === idConv) {
            cargarMensajesTicketAdmin(idConv, true);
        }
    }, 4500);
}

function actualizarBadgeYBotonesEstado(estado) {
    estadoTicketActivo = estado;
    const badge = document.getElementById('chatAdminEstadoBadge');
    badge.textContent = estado;
    badge.className = 'badge rounded-pill px-3 py-1 ' + (estado === 'ABIERTA' ? 'bg-success' : 'bg-secondary');

    const btnToggle = document.getElementById('btnCambiarEstadoTicket');
    const btnTexto = document.getElementById('btnCambiarEstadoTexto');
    if (btnToggle && btnTexto) {
        btnToggle.classList.remove('d-none');
        if (estado === 'ABIERTA') {
            btnToggle.className = 'btn btn-sm btn-outline-danger rounded-pill px-2 py-1';
            btnTexto.textContent = 'Cerrar ticket';
        } else {
            btnToggle.className = 'btn btn-sm btn-outline-success rounded-pill px-2 py-1';
            btnTexto.textContent = 'Reabrir ticket';
        }
    }
}

function limpiarPanelChatAdmin() {
    idConvAdminActiva = null;
    estadoTicketActivo = null;
    if (pollAdmin) {
        clearInterval(pollAdmin);
        pollAdmin = null;
    }
    document.getElementById('chatAdminIdConversacion').value = '';
    document.getElementById('chatAdminTitulo').innerHTML = '<span>Selecciona una consulta</span>';
    document.getElementById('chatAdminSubtitulo').textContent = 'Atención de soporte al cliente corporativo';
    const badge = document.getElementById('chatAdminEstadoBadge');
    badge.textContent = '—';
    badge.className = 'badge bg-secondary rounded-pill px-3 py-1 text-uppercase';
    const btnToggle = document.getElementById('btnCambiarEstadoTicket');
    if (btnToggle) btnToggle.classList.add('d-none');
    document.getElementById('chatAdminInputTexto').disabled = true;
    document.getElementById('btnChatAdminEnviar').disabled = true;
    document.getElementById('alertaTicketCerrado').classList.add('d-none');
    document.getElementById('cajaMensajesAdmin').innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-chat-square-quote fs-1 d-block mb-2 text-secondary opacity-50"></i>Selecciona un ticket del panel izquierdo para ver los mensajes y responder a la empresa.</div>';
}

async function confirmarEliminarTicketAdmin(idConv, asunto) {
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
            if (idConvAdminActiva === idConv) {
                limpiarPanelChatAdmin();
            }
            await cargarConversacionesAdmin();
        } else {
            alert(data.error || 'No se pudo eliminar el ticket.');
        }
    } catch (e) {
        console.error('Error al eliminar ticket de soporte:', e);
        alert('Error al eliminar el ticket: ' + (e && e.message ? e.message : 'error de conexión.'));
    }
}

async function toggleEstadoTicketAdmin() {
    if (!idConvAdminActiva || !estadoTicketActivo) return;
    const nuevoEstado = (estadoTicketActivo === 'ABIERTA') ? 'CERRADA' : 'ABIERTA';
    const confirmMsg = (nuevoEstado === 'CERRADA') 
        ? '¿Deseas cerrar este ticket de soporte?' 
        : '¿Deseas reabrir este ticket para continuar la atención?';
    if (!confirm(confirmMsg)) return;

    try {
        const formData = new URLSearchParams();
        formData.append('accion', 'cambiarEstadoSoporte');
        formData.append('idConversacion', idConvAdminActiva);
        formData.append('estado', nuevoEstado);

        const resp = await fetch('${pageContext.request.contextPath}/chat', {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: formData.toString()
        });

        const data = await resp.json();
        if (data.exito) {
            actualizarBadgeYBotonesEstado(nuevoEstado);
            const input = document.getElementById('chatAdminInputTexto');
            const btn = document.getElementById('btnChatAdminEnviar');
            const alertaCerrado = document.getElementById('alertaTicketCerrado');
            input.disabled = (nuevoEstado !== 'ABIERTA');
            btn.disabled = (nuevoEstado !== 'ABIERTA');
            if (alertaCerrado) {
                alertaCerrado.classList.toggle('d-none', nuevoEstado === 'ABIERTA');
            }
            cargarConversacionesAdmin();
        } else {
            alert(data.error || 'No se pudo actualizar el estado del ticket.');
        }
    } catch (e) {
        alert('Error de conexión al cambiar el estado del ticket.');
    }
}

async function cargarMensajesTicketAdmin(idConv, esPoll = false) {
    if (peticionEnCursoAdmin && esPoll) return;
    peticionEnCursoAdmin = true;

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
            if (pollAdmin) clearInterval(pollAdmin);
            const cont = document.getElementById('cajaMensajesAdmin');
            cont.innerHTML = '<div class="text-center py-5 text-danger"><i class="bi bi-shield-lock fs-1 d-block mb-2"></i>Sesión expirada.<div class="mt-2"><a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-sm btn-primary rounded-pill">Iniciar Sesión</a></div></div>';
            return;
        }

        if (!resp.ok) {
            if (!esPoll) {
                const cont = document.getElementById('cajaMensajesAdmin');
                cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-exclamation-circle text-warning fs-1 d-block mb-2"></i>No fue posible cargar los mensajes.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="cargarMensajesTicketAdmin(' + idConv + ', false)">Reintentar</button></div></div>';
            }
            return;
        }

        const data = await resp.json();
        if (!data.exito) {
            if (!esPoll) {
                const cont = document.getElementById('cajaMensajesAdmin');
                cont.innerHTML = '<div class="text-center py-5 text-muted">' + escapeHtml(data.error || 'Error al obtener mensajes.') + '</div>';
            }
            return;
        }

        const cont = document.getElementById('cajaMensajesAdmin');
        if (data.mensajes.length === 0) {
            cont.innerHTML = '<div class="text-center py-5 text-muted">Aún no hay mensajes registrados.</div>';
            return;
        }

        let html = '<div class="d-flex flex-column gap-3">';
        data.mensajes.forEach(m => {
            const esAdmin = (m.remitenteTipo === 'ADMIN');
            const alignClass = esAdmin ? 'align-self-end text-end' : 'align-self-start text-start';
            const bgClass = esAdmin ? 'bg-primary text-white' : 'bg-white text-dark border shadow-sm';
            const hora = m.fechaEnvio ? m.fechaEnvio.substring(11, 16) : '';
            const fecha = m.fechaEnvio ? m.fechaEnvio.substring(0, 10) : '';

            html += '<div class="' + alignClass + '" style="max-width: 82%;">' +
                '<div class="small fw-semibold mb-1 text-secondary">' + (esAdmin ? 'Tú (Administrador)' : escapeHtml(m.nombreRemitente)) + '</div>' +
                '<div class="p-3 rounded-4 ' + bgClass + ' text-start" style="white-space: pre-wrap; word-break: break-word;">' +
                escapeHtml(m.mensaje) +
                '</div>' +
                '<div class="text-muted" style="font-size: 0.72rem; margin-top: 2px;">' +
                fecha + ' ' + hora + (esAdmin ? (m.leido ? ' &bull; Leído por Empresa' : ' &bull; Enviado') : '') +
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
            const cont = document.getElementById('cajaMensajesAdmin');
            cont.innerHTML = '<div class="text-center py-5 text-muted"><i class="bi bi-wifi-off text-warning fs-1 d-block mb-2"></i>Tiempo de espera agotado al conectar con el servidor.<div class="mt-2"><button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="cargarMensajesTicketAdmin(' + idConv + ', false)">Reintentar</button></div></div>';
        }
    } finally {
        peticionEnCursoAdmin = false;
    }
}

async function enviarMensajeAdmin(e) {
    e.preventDefault();
    if (!idConvAdminActiva) return;
    const input = document.getElementById('chatAdminInputTexto');
    const msg = input.value.trim();
    if (!msg) return;

    const btn = document.getElementById('btnChatAdminEnviar');
    btn.disabled = true;
    input.disabled = true;

    try {
        const formData = new URLSearchParams();
        formData.append('accion', 'enviarSoporte');
        formData.append('idConversacion', idConvAdminActiva);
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
            await cargarMensajesTicketAdmin(idConvAdminActiva, false);
            cargarConversacionesAdmin();
        } else {
            alert(data.error || 'No se pudo enviar la respuesta.');
            await cargarMensajesTicketAdmin(idConvAdminActiva, false);
        }
    } catch (err) {
        alert('Error de conexión al enviar la respuesta.');
    } finally {
        btn.disabled = false;
        input.disabled = false;
        input.focus();
    }
}

function escapeHtml(text) {
    if (!text) return '';
    return text.replace(/&/g, "&amp;")
               .replace(/</g, "&lt;")
               .replace(/>/g, "&gt;")
               .replace(/"/g, "&quot;")
               .replace(/'/g, "&#039;");
}
</script>
</body>
</html>
