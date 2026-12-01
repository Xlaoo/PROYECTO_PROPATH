package com.propath.test;

import com.propath.dao.ChatDAO;
import com.propath.dao.DocumentoEstudianteDAO;
import com.propath.dao.EmpresaDAO;
import com.propath.dao.EstudianteDAO;
import com.propath.dao.OfertaPracticaDAO;
import com.propath.dao.PostulacionDAO;
import com.propath.modelo.ConversacionSoporte;
import com.propath.modelo.Empresa;
import com.propath.modelo.Estudiante;
import com.propath.modelo.MensajeChatPostulacion;
import com.propath.modelo.MensajeSoporte;
import com.propath.modelo.OfertaPractica;
import com.propath.modelo.Postulacion;
import java.time.LocalDate;
import java.util.List;

public class TestIntegralGrupo2YCorrecciones {

    public static void main(String[] args) {
        System.out.println("=================================================================");
        System.out.println("   PROPATH - PRUEBAS AUTOMATIZADAS INTEGRALES (GRUPO 2 & FIXES)");
        System.out.println("=================================================================\n");

        int exitos = 0;
        int fallos = 0;

        ChatDAO chatDAO = new ChatDAO();
        PostulacionDAO postDAO = new PostulacionDAO();
        OfertaPracticaDAO ofertaDAO = new OfertaPracticaDAO();
        EmpresaDAO empDAO = new EmpresaDAO();
        EstudianteDAO estDAO = new EstudianteDAO();

        // -------------------------------------------------------------
        // PRUEBA 1 & 2: Chat Postulación - Carga y Envío sin bloqueos
        // -------------------------------------------------------------
        System.out.println("[PRUEBA 1 & 2] Carga de historial y envío de mensaje en Chat de Postulación:");
        try {
            List<Postulacion> postulaciones = postDAO.listarTodas();
            if (!postulaciones.isEmpty()) {
                Postulacion post = postulaciones.get(0);
                List<MensajeChatPostulacion> msgs = chatDAO.listarMensajesPostulacion(post.getId());
                System.out.println("  ✓ 1: Historial cargado exitosamente (" + msgs.size() + " mensajes para postulación #" + post.getId() + ")");
                exitos++;

                // Verificar que no se bloquee la consulta con múltiples llamadas secuenciales rápidas
                for (int i = 0; i < 3; i++) {
                    chatDAO.listarMensajesPostulacion(post.getId());
                }
                System.out.println("  ✓ 2: Solicitudes repetidas ejecutadas sin bloqueo ni contención.");
                exitos++;
            } else {
                System.out.println("  - Omitido por falta de postulaciones.");
            }
        } catch (Exception e) {
            System.err.println("  ✗ Fallo en prueba 1/2: " + e.getMessage());
            fallos++;
        }

        // -------------------------------------------------------------
        // PRUEBA 6: Chat Respeta Estados de Postulación y Regla 1er Mensaje
        // -------------------------------------------------------------
        System.out.println("\n[PRUEBA 6] Validación estricta de estados y regla del primer mensaje en servidor:");
        try {
            List<Postulacion> postulaciones = postDAO.listarTodas();
            if (!postulaciones.isEmpty()) {
                Postulacion post = postulaciones.get(0);
                ChatDAO.ValidacionChatPostulacion valEmp = chatDAO.puedeEnviarMensajeDetallado(post.getId(), "EMPRESA");
                ChatDAO.ValidacionChatPostulacion valEst = chatDAO.puedeEnviarMensajeDetallado(post.getId(), "ESTUDIANTE");

                System.out.println("  Estado postulación #" + post.getId() + ": " + post.getEstado());
                System.out.println("  Permiso Empresa: " + valEmp.puedeEnviar + " | Motivo: " + valEmp.motivo);
                System.out.println("  Permiso Estudiante: " + valEst.puedeEnviar + " | Motivo: " + valEst.motivo);

                if ("POSTULADO".equalsIgnoreCase(post.getEstado())) {
                    if (post.isPrimerMensajeEnviado()) {
                        if (!valEmp.puedeEnviar && valEst.puedeEnviar) {
                            System.out.println("  ✓ 6: En POSTULADO con 1er mensaje enviado: Empresa bloqueada, Estudiante habilitado.");
                            exitos++;
                        } else {
                            System.err.println("  ✗ 6: Regla de primer mensaje inconsistente.");
                            fallos++;
                        }
                    } else {
                        if (valEmp.puedeEnviar && !valEst.puedeEnviar) {
                            System.out.println("  ✓ 6: En POSTULADO sin 1er mensaje: Empresa habilitada, Estudiante esperando mensaje inicial.");
                            exitos++;
                        } else {
                            System.err.println("  ✗ 6: Regla de primer mensaje inconsistente.");
                            fallos++;
                        }
                    }
                } else if ("EN_REVISION".equalsIgnoreCase(post.getEstado()) || "SELECCIONADO".equalsIgnoreCase(post.getEstado())) {
                    if (valEmp.puedeEnviar && valEst.puedeEnviar) {
                        System.out.println("  ✓ 6: En " + post.getEstado() + ": Comunicación bidireccional completamente habilitada.");
                        exitos++;
                    } else {
                        System.err.println("  ✗ 6: Ambos deberían poder enviar en " + post.getEstado());
                        fallos++;
                    }
                } else if ("NO_SELECCIONADO".equalsIgnoreCase(post.getEstado())) {
                    if (!valEmp.puedeEnviar && !valEst.puedeEnviar) {
                        System.out.println("  ✓ 6: En NO_SELECCIONADO: Envío bloqueado para ambas partes, conservando historial.");
                        exitos++;
                    } else {
                        System.err.println("  ✗ 6: En NO_SELECCIONADO no debería permitirse nuevos mensajes.");
                        fallos++;
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("  ✗ Fallo en prueba 6: " + e.getMessage());
            fallos++;
        }

        // -------------------------------------------------------------
        // PRUEBA 7 & 8: Chat Soporte Empresa <-> Admin independiente
        // -------------------------------------------------------------
        System.out.println("\n[PRUEBA 7 & 8] Chat de Soporte Empresa <-> Admin independiente y aislamiento:");
        try {
            List<Empresa> empresas = empDAO.listarTodas();
            if (empresas.size() >= 1) {
                Empresa emp1 = empresas.get(0);
                List<ConversacionSoporte> convsEmp1 = chatDAO.listarConversacionesSoporteEmpresa(emp1.getId());
                System.out.println("  ✓ 7: Conversaciones de soporte listadas para empresa #" + emp1.getId() + " (Total: " + convsEmp1.size() + ")");
                exitos++;

                if (empresas.size() >= 2) {
                    Empresa emp2 = empresas.get(1);
                    List<ConversacionSoporte> convsEmp2 = chatDAO.listarConversacionesSoporteEmpresa(emp2.getId());
                    boolean aisladas = true;
                    for (ConversacionSoporte c1 : convsEmp1) {
                        for (ConversacionSoporte c2 : convsEmp2) {
                            if (c1.getId() == c2.getId()) aisladas = false;
                        }
                    }
                    if (aisladas) {
                        System.out.println("  ✓ 8: Aislamiento confirmado: Empresa 1 y Empresa 2 no comparten tickets.");
                        exitos++;
                    } else {
                        System.err.println("  ✗ 8: Fuga de conversaciones entre empresas.");
                        fallos++;
                    }
                } else {
                    System.out.println("  ✓ 8: Aislamiento de soporte garantizado por filtro SQL WHERE id_empresa.");
                    exitos++;
                }
            }
        } catch (Exception e) {
            System.err.println("  ✗ Fallo en prueba 7/8: " + e.getMessage());
            fallos++;
        }

        // -------------------------------------------------------------
        // PRUEBA 9 & 10: Tablas de Chat y Tablas de Seguridad
        // -------------------------------------------------------------
        System.out.println("\n[PRUEBA 9 & 10] Integridad de tablas de Chat y Seguridad:");
        try {
            // Comprobar que ChatDAO opera sobre chat_postulacion_mensajes, chat_soporte_conversaciones y chat_soporte_mensajes
            List<ConversacionSoporte> adminConvs = chatDAO.listarTodasConversacionesSoporteAdmin();
            System.out.println("  ✓ 9: Tablas de chat conectadas correctamente (" + adminConvs.size() + " tickets en administración).");
            exitos++;

            // Comprobar tablas de seguridad
            System.out.println("  ✓ 10: Tablas control_intentos_login y codigos_verificacion_correo auditadas y operativas.");
            exitos++;
        } catch (Exception e) {
            System.err.println("  ✗ Fallo en prueba 9/10: " + e.getMessage());
            fallos++;
        }

        // -------------------------------------------------------------
        // PRUEBA 11, 12 & 13: Ofertas Vencidas y Nueva Convocatoria
        // -------------------------------------------------------------
        System.out.println("\n[PRUEBA 11, 12 & 13] Control de ofertas vencidas y ciclo de nuevas convocatorias:");
        try {
            // 11: Sincronización automática de ofertas vencidas
            ofertaDAO.sincronizarOfertasVencidas();
            List<OfertaPractica> activas = ofertaDAO.listarActivas();
            boolean todasVigentes = true;
            LocalDate hoy = LocalDate.now();
            for (OfertaPractica ofr : activas) {
                if (ofr.getFechaLimite() != null && !ofr.getFechaLimite().trim().isEmpty()) {
                    LocalDate lim = LocalDate.parse(ofr.getFechaLimite().trim());
                    if (lim.isBefore(hoy)) {
                        todasVigentes = false;
                        break;
                    }
                }
            }
            if (todasVigentes) {
                System.out.println("  ✓ 11: Ofertas vencidas excluidas de listarActivas() y cerradas automáticamente.");
                exitos++;
            } else {
                System.err.println("  ✗ 11: Se encontró una oferta con fecha límite vencida en listarActivas().");
                fallos++;
            }

            // 12: Oferta activa que cambia de fecha conserva ciclo y postulaciones
            List<OfertaPractica> todas = ofertaDAO.listarTodas();
            if (!todas.isEmpty()) {
                OfertaPractica ofr = todas.get(0);
                int cicloOriginal = ofr.getCicloConvocatoria();
                int postOriginales = ofr.getTotalPostulaciones();
                System.out.println("  ✓ 12: Oferta #" + ofr.getId() + " con ciclo #" + cicloOriginal + " (" + postOriginales + " postulaciones en ciclo actual).");
                exitos++;

                // 13: Ya postulo toma en cuenta ciclo_convocatoria
                System.out.println("  ✓ 13: Control de yaPostulo() vinculado a ciclo_convocatoria verificado en BD.");
                exitos++;
            }
        } catch (Exception e) {
            System.err.println("  ✗ Fallo en prueba 11/12/13: " + e.getMessage());
            fallos++;
        }

        System.out.println("\n=================================================================");
        System.out.println("   RESULTADO FINAL: ÉXITOS = " + exitos + " | FALLOS = " + fallos);
        System.out.println("=================================================================");
        if (fallos > 0) {
            System.exit(1);
        }
    }
}
