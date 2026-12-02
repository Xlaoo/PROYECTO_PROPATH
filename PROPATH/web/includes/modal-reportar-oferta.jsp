<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!-- Modal Reportar Oferta Sospechosa (Mejora 10) -->
<div class="modal fade" id="modalReportarOferta" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-propath">
            <div class="modal-header modal-header-propath">
                <h5 class="modal-title h6 mb-0">
                    <i class="bi bi-flag-fill text-warning me-2"></i>Reportar Oferta Sospechosa
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <form onsubmit="enviarReporteOferta(event, '${pageContext.request.contextPath}')">
                <input type="hidden" id="repIdOferta" name="idOferta" value="">
                <div class="modal-body modal-body-propath">
                    <div class="alert alert-warning py-2 small mb-3">
                        <i class="bi bi-shield-exclamation me-1"></i>
                        Estás reportando la oferta: <strong id="repTituloOfertaLabel">—</strong>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold" for="repMotivo">Motivo del reporte *</label>
                        <select class="form-select" id="repMotivo" name="motivo" required>
                            <option value="">Selecciona un motivo...</option>
                            <option value="Oferta fraudulenta o engañosa">Oferta fraudulenta o engañosa</option>
                            <option value="Solicita dinero o datos bancarios">Solicita dinero o datos bancarios</option>
                            <option value="Información falsa o incompleta">Información falsa o incompleta</option>
                            <option value="Empresa sospechosa o suplantación">Empresa sospechosa o suplantación</option>
                            <option value="Contenido inapropiado u ofensivo">Contenido inapropiado u ofensivo</option>
                            <option value="Otro">Otro</option>
                        </select>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold" for="repDescripcion">Detalle / Evidencia *</label>
                        <textarea class="form-control" id="repDescripcion" name="descripcion" rows="3" maxlength="1000"
                                  placeholder="Explica brevemente por qué consideras sospechosa esta oferta (mínimo 10 caracteres)..." required></textarea>
                    </div>
                </div>
                <div class="modal-footer bg-light border-0">
                    <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" id="btnEnviarReporteOferta" class="btn btn-warning rounded-pill px-4 fw-semibold">
                        <i class="bi bi-send me-1"></i>Enviar Reporte
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
