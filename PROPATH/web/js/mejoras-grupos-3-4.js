/**
 * PROPATH - Mejoras Grupos 3 y 4
 * - Mejora 7: Ofertas favoritas
 * - Mejora 10: Reportar ofertas sospechosas
 * - Mejora 11: Calendario visual interactivo de entrevistas (Estudiante y Empresa)
 * - Mejora 12: Filtro avanzado por carrera profesional (catálogo multi-carrera + "Solo mi carrera")
 */
(function (window) {
    'use strict';

    // =========================================================================
    // MEJORA 7: OFERTAS FAVORITAS
    // =========================================================================
    window.soloFavoritasActivo = false;
    window.soloMiCarreraActivo = false;

    window.toggleFavoritoOferta = async function (btn, contextPath) {
        if (!btn) return;
        const idOferta = btn.getAttribute('data-id-oferta');
        if (!idOferta) return;

        btn.disabled = true;
        try {
            const params = new URLSearchParams();
            params.append('accion', 'toggleFavorito');
            params.append('idOferta', idOferta);

            const res = await fetch(contextPath + '/estudiante/mejoras', {
                method: 'POST',
                credentials: 'same-origin',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                body: params.toString()
            });
            const data = await res.json();
            if (data.exito) {
                const esFav = !!data.esFavorita;
                const card = btn.closest('.oferta-est-card');
                if (card) {
                    card.setAttribute('data-favorita', esFav ? 'true' : 'false');
                }
                btn.classList.toggle('btn-danger', esFav);
                btn.classList.toggle('btn-outline-danger', !esFav);
                btn.innerHTML = esFav
                    ? '<i class="bi bi-heart-fill"></i>'
                    : '<i class="bi bi-heart"></i>';
                btn.title = esFav ? 'Quitar de favoritas' : 'Guardar en favoritas';

                const badgeFav = document.getElementById('badgeTotalFavoritasEst');
                if (badgeFav && typeof data.totalFavoritas === 'number') {
                    badgeFav.textContent = data.totalFavoritas;
                }
                if (typeof window.filtrarOfertasEstudiante === 'function') {
                    window.filtrarOfertasEstudiante();
                }
            } else {
                alert(data.mensaje || 'No se pudo actualizar favoritos.');
            }
        } catch (err) {
            alert('Error de conexión al guardar favorito.');
        } finally {
            btn.disabled = false;
        }
    };

    window.toggleFiltroSoloFavoritas = function () {
        window.soloFavoritasActivo = !window.soloFavoritasActivo;
        const btn = document.getElementById('btnSoloFavoritasEst');
        if (btn) {
            btn.classList.toggle('btn-danger', window.soloFavoritasActivo);
            btn.classList.toggle('btn-outline-danger', !window.soloFavoritasActivo);
        }
        if (typeof window.filtrarOfertasEstudiante === 'function') {
            window.filtrarOfertasEstudiante();
        }
    };

    // =========================================================================
    // MEJORA 12: FILTRO RÁPIDO "SOLO MI CARRERA"
    // =========================================================================
    window.toggleFiltroSoloMiCarrera = function () {
        window.soloMiCarreraActivo = !window.soloMiCarreraActivo;
        const btn = document.getElementById('btnSoloMiCarreraEst');
        if (btn) {
            btn.classList.toggle('btn-success', window.soloMiCarreraActivo);
            btn.classList.toggle('btn-outline-success', !window.soloMiCarreraActivo);
        }
        if (typeof window.filtrarOfertasEstudiante === 'function') {
            window.filtrarOfertasEstudiante();
        }
    };

    // =========================================================================
    // MEJORA 10: REPORTAR OFERTAS SOSPECHOSAS
    // =========================================================================
    window.abrirModalReportarOferta = function (btn) {
        if (!btn) return;
        const idOferta = btn.getAttribute('data-id-oferta') || '';
        const titulo = btn.getAttribute('data-titulo') || '';
        const inputId = document.getElementById('repIdOferta');
        const labelTit = document.getElementById('repTituloOfertaLabel');
        const selMotivo = document.getElementById('repMotivo');
        const txtDesc = document.getElementById('repDescripcion');
        if (inputId) inputId.value = idOferta;
        if (labelTit) labelTit.textContent = titulo;
        if (selMotivo) selMotivo.value = '';
        if (txtDesc) txtDesc.value = '';
        const modalEl = document.getElementById('modalReportarOferta');
        if (modalEl && window.bootstrap) {
            window.bootstrap.Modal.getOrCreateInstance(modalEl).show();
        }
    };

    window.enviarReporteOferta = async function (event, contextPath) {
        event.preventDefault();
        const idOferta = document.getElementById('repIdOferta').value;
        const motivo = document.getElementById('repMotivo').value;
        const descripcion = document.getElementById('repDescripcion').value.trim();
        const btnSubmit = document.getElementById('btnEnviarReporteOferta');

        if (!motivo || descripcion.length < 10) {
            alert('Selecciona un motivo y describe el problema (mínimo 10 caracteres).');
            return;
        }
        if (btnSubmit) btnSubmit.disabled = true;

        try {
            const params = new URLSearchParams();
            params.append('accion', 'reportarOferta');
            params.append('idOferta', idOferta);
            params.append('motivo', motivo);
            params.append('descripcion', descripcion);

            const res = await fetch(contextPath + '/estudiante/mejoras', {
                method: 'POST',
                credentials: 'same-origin',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                body: params.toString()
            });
            const data = await res.json();
            if (data.exito) {
                const modalEl = document.getElementById('modalReportarOferta');
                if (modalEl && window.bootstrap) {
                    window.bootstrap.Modal.getOrCreateInstance(modalEl).hide();
                }
                const btnCard = document.querySelector('.btn-reportar-oferta[data-id-oferta="' + idOferta + '"]');
                if (btnCard) {
                    btnCard.disabled = true;
                    btnCard.classList.remove('btn-outline-warning');
                    btnCard.classList.add('btn-secondary');
                    btnCard.innerHTML = '<i class="bi bi-flag-fill me-1"></i>Reportada';
                }
                alert(data.mensaje || 'Reporte enviado correctamente.');
            } else {
                alert(data.mensaje || 'No se pudo enviar el reporte.');
            }
        } catch (err) {
            alert('Error de conexión al enviar el reporte.');
        } finally {
            if (btnSubmit) btnSubmit.disabled = false;
        }
    };

    // =========================================================================
    // MEJORA 11: CALENDARIO INTERACTIVO DE ENTREVISTAS (ESTUDIANTE Y EMPRESA)
    // =========================================================================
    const MESES_ES = [
        'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
        'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    const DIAS_ES = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

    function escapeHtmlCal(str) {
        if (!str) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function estadoClaseCal(estado) {
        const e = (estado || '').toUpperCase();
        if (e === 'REALIZADA') return 'bg-success text-white';
        if (e === 'CANCELADA') return 'bg-danger text-white';
        return 'bg-primary text-white';
    }

    window.ProPathCalendario = {
        instances: {},

        init: function (containerId, eventos, onEventClick) {
            const now = new Date();
            // Si hay entrevistas programadas futuras, abrir en el mes de la próxima cita
            let initYear = now.getFullYear();
            let initMonth = now.getMonth();
            if (Array.isArray(eventos) && eventos.length > 0) {
                const sorted = eventos.slice().filter(e => e.fecha && e.fecha.length >= 10)
                    .sort((a, b) => a.fecha.localeCompare(b.fecha));
                const todayStr = now.toISOString().substring(0, 10);
                const nextEv = sorted.find(e => e.fecha >= todayStr) || sorted[sorted.length - 1];
                if (nextEv) {
                    const parts = nextEv.fecha.split('-');
                    initYear = parseInt(parts[0], 10) || initYear;
                    initMonth = (parseInt(parts[1], 10) - 1);
                    if (isNaN(initMonth) || initMonth < 0 || initMonth > 11) initMonth = now.getMonth();
                }
            }

            this.instances[containerId] = {
                year: initYear,
                month: initMonth,
                eventos: Array.isArray(eventos) ? eventos : [],
                onEventClick: onEventClick
            };
            this.render(containerId);
        },

        cambiarMes: function (containerId, delta) {
            const inst = this.instances[containerId];
            if (!inst) return;
            inst.month += delta;
            if (inst.month < 0) {
                inst.month = 11;
                inst.year -= 1;
            } else if (inst.month > 11) {
                inst.month = 0;
                inst.year += 1;
            }
            this.render(containerId);
        },

        irHoy: function (containerId) {
            const inst = this.instances[containerId];
            if (!inst) return;
            const now = new Date();
            inst.year = now.getFullYear();
            inst.month = now.getMonth();
            this.render(containerId);
        },

        render: function (containerId) {
            const inst = this.instances[containerId];
            const el = document.getElementById(containerId);
            if (!inst || !el) return;

            const year = inst.year;
            const month = inst.month;
            const firstDay = new Date(year, month, 1);
            const lastDay = new Date(year, month + 1, 0);
            const totalDays = lastDay.getDate();
            // Lunes = 0 ... Domingo = 6
            let startOffset = firstDay.getDay() - 1;
            if (startOffset < 0) startOffset = 6;

            const todayStr = new Date().toISOString().substring(0, 10);
            const mapPorFecha = {};
            inst.eventos.forEach((ev, idx) => {
                if (!ev.fecha) return;
                const key = ev.fecha.substring(0, 10);
                if (!mapPorFecha[key]) mapPorFecha[key] = [];
                mapPorFecha[key].push({ ev: ev, idx: idx });
            });

            let html = ''
                + '<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">'
                + '  <div class="d-flex align-items-center gap-2">'
                + '    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3" onclick="ProPathCalendario.cambiarMes(\'' + containerId + '\', -1)"><i class="bi bi-chevron-left"></i></button>'
                + '    <h3 class="h6 fw-bold mb-0 text-dark" style="min-width:155px;text-align:center;">' + MESES_ES[month] + ' ' + year + '</h3>'
                + '    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3" onclick="ProPathCalendario.cambiarMes(\'' + containerId + '\', 1)"><i class="bi bi-chevron-right"></i></button>'
                + '    <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="ProPathCalendario.irHoy(\'' + containerId + '\')">Hoy</button>'
                + '  </div>'
                + '  <div class="d-flex align-items-center gap-2 small">'
                + '    <span class="badge bg-primary rounded-pill">Programada</span>'
                + '    <span class="badge bg-success rounded-pill">Realizada</span>'
                + '    <span class="badge bg-danger rounded-pill">Cancelada</span>'
                + '  </div>'
                + '</div>';

            html += '<div class="table-responsive"><table class="table table-bordered mb-0" style="table-layout:fixed;min-width:620px;">'
                + '<thead class="table-light"><tr>';
            DIAS_ES.forEach(d => {
                html += '<th class="text-center small fw-semibold text-secondary py-2">' + d + '</th>';
            });
            html += '</tr></thead><tbody>';

            let dayCounter = 1;
            const totalCells = Math.ceil((startOffset + totalDays) / 7) * 7;
            for (let cell = 0; cell < totalCells; cell++) {
                if (cell % 7 === 0) html += '<tr>';
                if (cell < startOffset || dayCounter > totalDays) {
                    html += '<td class="bg-light bg-opacity-50" style="height:105px;"></td>';
                } else {
                    const mm = String(month + 1).padStart(2, '0');
                    const dd = String(dayCounter).padStart(2, '0');
                    const dateKey = year + '-' + mm + '-' + dd;
                    const esHoy = (dateKey === todayStr);
                    const evsDia = mapPorFecha[dateKey] || [];

                    html += '<td class="align-top p-1 ' + (esHoy ? 'bg-primary-subtle bg-opacity-25' : 'bg-white') + '" style="height:105px;">';
                    html += '<div class="d-flex justify-content-between align-items-center mb-1">'
                        + '<span class="small fw-bold ' + (esHoy ? 'badge bg-primary rounded-circle' : 'text-secondary ps-1') + '">' + dayCounter + '</span>'
                        + (evsDia.length > 0 ? '<span class="badge bg-light text-dark border" style="font-size:0.65rem;">' + evsDia.length + '</span>' : '')
                        + '</div>';

                    evsDia.forEach(item => {
                        const ev = item.ev;
                        const cls = estadoClaseCal(ev.estado);
                        const horaCorta = ev.hora ? ev.hora.substring(0, 5) : '';
                        html += '<button type="button" class="btn btn-sm w-100 text-start text-truncate px-2 py-1 mb-1 border-0 rounded-2 ' + cls + '" '
                            + 'style="font-size:0.72rem;" '
                            + 'title="' + escapeHtmlCal(horaCorta + ' - ' + ev.titulo + ' (' + ev.subtitulo + ')') + '" '
                            + 'onclick="ProPathCalendario.clickEvento(\'' + containerId + '\', ' + item.idx + ')">'
                            + '<i class="bi bi-clock me-1"></i>' + escapeHtmlCal(horaCorta) + ' ' + escapeHtmlCal(ev.titulo)
                            + '</button>';
                    });
                    html += '</td>';
                    dayCounter++;
                }
                if (cell % 7 === 6) html += '</tr>';
            }
            html += '</tbody></table></div>';
            el.innerHTML = html;
        },

        clickEvento: function (containerId, idx) {
            const inst = this.instances[containerId];
            if (!inst || !inst.eventos[idx]) return;
            const ev = inst.eventos[idx];
            if (typeof inst.onEventClick === 'function') {
                inst.onEventClick(ev);
            } else {
                alert(ev.titulo + '\n' + ev.subtitulo + '\nFecha: ' + ev.fecha + ' ' + ev.hora + '\nModalidad: ' + ev.modalidad + '\nLugar/Enlace: ' + ev.lugar);
            }
        }
    };
})(window);
