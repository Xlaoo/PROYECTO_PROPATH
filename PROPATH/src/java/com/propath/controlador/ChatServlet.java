package com.propath.controlador;

import com.propath.dao.ChatDAO;
import com.propath.dao.EmpresaDAO;
import com.propath.dao.EstudianteDAO;
import com.propath.dao.PostulacionDAO;
import com.propath.modelo.ConversacionSoporte;
import com.propath.modelo.Empresa;
import com.propath.modelo.Estudiante;
import com.propath.modelo.MensajeChatPostulacion;
import com.propath.modelo.MensajeSoporte;
import com.propath.modelo.Postulacion;
import com.propath.modelo.Usuario;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "ChatServlet", urlPatterns = {"/chat", "/empresa/chat", "/estudiante/chat", "/admin/chat"})
public class ChatServlet extends HttpServlet {

    private final ChatDAO chatDAO = new ChatDAO();
    private final PostulacionDAO postulacionDAO = new PostulacionDAO();
    private final EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final EmpresaDAO empresaDAO = new EmpresaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        Usuario usuario = null;
        if (session != null) {
            usuario = (Usuario) session.getAttribute("usuarioLogueado");
            if (usuario == null) {
                usuario = (Usuario) session.getAttribute("usuario");
            }
        }
        if (usuario == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"exito\":false,\"error\":\"Sesión no válida o expirada.\",\"sesionExpirada\":true}");
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null) accion = "";

        try {
            switch (accion) {
                case "mensajesPostulacion": {
                    int idPostulacion = Integer.parseInt(request.getParameter("idPostulacion"));
                    Postulacion post = postulacionDAO.obtenerPorId(idPostulacion);
                    if (post == null) {
                        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                        out.print("{\"exito\":false,\"error\":\"Postulación no encontrada.\"}");
                        return;
                    }

                    // Validar permisos: Estudiante dueño o Empresa dueña de la oferta o ADMIN
                    boolean tienePermiso = false;
                    String rol = usuario.getRol();
                    int remitenteId = usuario.getId();
                    if ("ADMIN".equals(rol)) {
                        tienePermiso = true;
                    } else if ("ESTUDIANTE".equals(rol)) {
                        Estudiante est = estudianteDAO.obtenerPorUsuarioId(usuario.getId());
                        if (est != null && est.getId() == post.getIdEstudiante()) {
                            tienePermiso = true;
                            remitenteId = est.getId();
                            // Marcar mensajes de la empresa como leídos
                            chatDAO.marcarMensajesLeidosPostulacion(idPostulacion, "EMPRESA");
                        }
                    } else if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp != null && emp.getId() == post.getIdEmpresa()) {
                            tienePermiso = true;
                            remitenteId = emp.getId();
                            // Marcar mensajes del estudiante como leídos
                            chatDAO.marcarMensajesLeidosPostulacion(idPostulacion, "ESTUDIANTE");
                        }
                    }

                    if (!tienePermiso) {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"No tienes autorización para ver este chat.\"}");
                        return;
                    }

                    List<MensajeChatPostulacion> mensajes = chatDAO.listarMensajesPostulacion(idPostulacion);
                    ChatDAO.ValidacionChatPostulacion val = chatDAO.puedeEnviarMensajeDetallado(idPostulacion, rol);

                    StringBuilder sb = new StringBuilder();
                    sb.append("{\"exito\":true,");
                    sb.append("\"idPostulacion\":").append(idPostulacion).append(",");
                    sb.append("\"estadoPostulacion\":\"").append(escaparJson(post.getEstado())).append("\",");
                    sb.append("\"puedeEnviar\":").append(val.puedeEnviar).append(",");
                    sb.append("\"motivoBloqueo\":\"").append(escaparJson(val.motivo)).append("\",");
                    sb.append("\"mensajes\":[");
                    for (int i = 0; i < mensajes.size(); i++) {
                        MensajeChatPostulacion m = mensajes.get(i);
                        if (i > 0) sb.append(",");
                        sb.append("{");
                        sb.append("\"id\":").append(m.getId()).append(",");
                        sb.append("\"remitenteTipo\":\"").append(escaparJson(m.getRemitenteTipo())).append("\",");
                        sb.append("\"remitenteId\":").append(m.getRemitenteId()).append(",");
                        sb.append("\"nombreRemitente\":\"").append(escaparJson(m.getRemitenteNombre())).append("\",");
                        sb.append("\"fotoRemitente\":\"").append(escaparJson(m.getRemitenteFoto() != null ? m.getRemitenteFoto() : "")).append("\",");
                        sb.append("\"mensaje\":\"").append(escaparJson(m.getMensaje())).append("\",");
                        sb.append("\"leido\":").append(m.isLeido()).append(",");
                        sb.append("\"fechaEnvio\":\"").append(escaparJson(m.getFechaEnvio() != null ? m.getFechaEnvio().toString() : "")).append("\"");
                        sb.append("}");
                    }
                    sb.append("]}");
                    out.print(sb.toString());
                    break;
                }

                case "listarConversacionesSoporte": {
                    String rol = usuario.getRol();
                    List<ConversacionSoporte> convs;
                    if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp == null) {
                            out.print("{\"exito\":false,\"error\":\"Empresa no encontrada.\"}");
                            return;
                        }
                        convs = chatDAO.listarConversacionesSoporteEmpresa(emp.getId());
                    } else if ("ADMIN".equals(rol)) {
                        convs = chatDAO.listarTodasConversacionesSoporteAdmin();
                    } else {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Rol no autorizado para soporte.\"}");
                        return;
                    }

                    StringBuilder sb = new StringBuilder();
                    sb.append("{\"exito\":true,\"conversaciones\":[");
                    for (int i = 0; i < convs.size(); i++) {
                        ConversacionSoporte c = convs.get(i);
                        if (i > 0) sb.append(",");
                        sb.append("{");
                        sb.append("\"id\":").append(c.getId()).append(",");
                        sb.append("\"idEmpresa\":").append(c.getIdEmpresa()).append(",");
                        sb.append("\"empresaNombre\":\"").append(escaparJson(c.getEmpresaRazonSocial() != null ? c.getEmpresaRazonSocial() : "")).append("\",");
                        sb.append("\"asunto\":\"").append(escaparJson(c.getAsunto())).append("\",");
                        sb.append("\"estado\":\"").append(escaparJson(c.getEstado())).append("\",");
                        sb.append("\"mensajesNoLeidos\":").append(c.getMensajesNoLeidos()).append(",");
                        sb.append("\"fechaCreacion\":\"").append(escaparJson(c.getFechaCreacion() != null ? c.getFechaCreacion().toString() : "")).append("\",");
                        sb.append("\"fechaActualizacion\":\"").append(escaparJson(c.getFechaActualizacion() != null ? c.getFechaActualizacion().toString() : "")).append("\"");
                        sb.append("}");
                    }
                    sb.append("]}");
                    out.print(sb.toString());
                    break;
                }

                case "mensajesSoporte": {
                    int idConv = Integer.parseInt(request.getParameter("idConversacion"));
                    ConversacionSoporte conv = chatDAO.obtenerConversacionSoporte(idConv);
                    if (conv == null) {
                        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                        out.print("{\"exito\":false,\"error\":\"Conversación no encontrada.\"}");
                        return;
                    }

                    String rol = usuario.getRol();
                    boolean autorizado = false;
                    if ("ADMIN".equals(rol)) {
                        autorizado = true;
                        chatDAO.marcarMensajesLeidosSoporte(idConv, "EMPRESA");
                    } else if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp != null && emp.getId() == conv.getIdEmpresa()) {
                            autorizado = true;
                            chatDAO.marcarMensajesLeidosSoporte(idConv, "ADMIN");
                        }
                    }

                    if (!autorizado) {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Acceso denegado a esta conversación.\"}");
                        return;
                    }

                    List<MensajeSoporte> msgs = chatDAO.listarMensajesSoporte(idConv);
                    StringBuilder sb = new StringBuilder();
                    sb.append("{\"exito\":true,");
                    sb.append("\"idConversacion\":").append(idConv).append(",");
                    sb.append("\"asunto\":\"").append(escaparJson(conv.getAsunto())).append("\",");
                    sb.append("\"estado\":\"").append(escaparJson(conv.getEstado())).append("\",");
                    sb.append("\"empresaNombre\":\"").append(escaparJson(conv.getEmpresaRazonSocial() != null ? conv.getEmpresaRazonSocial() : "")).append("\",");
                    sb.append("\"mensajes\":[");
                    for (int i = 0; i < msgs.size(); i++) {
                        MensajeSoporte m = msgs.get(i);
                        if (i > 0) sb.append(",");
                        sb.append("{");
                        sb.append("\"id\":").append(m.getId()).append(",");
                        sb.append("\"remitenteTipo\":\"").append(escaparJson(m.getRemitenteTipo())).append("\",");
                        sb.append("\"remitenteId\":").append(m.getRemitenteId()).append(",");
                        sb.append("\"nombreRemitente\":\"").append(escaparJson(m.getNombreRemitente())).append("\",");
                        sb.append("\"mensaje\":\"").append(escaparJson(m.getMensaje())).append("\",");
                        sb.append("\"leido\":").append(m.isLeido()).append(",");
                        sb.append("\"fechaEnvio\":\"").append(escaparJson(m.getFechaEnvio() != null ? m.getFechaEnvio().toString() : "")).append("\"");
                        sb.append("}");
                    }
                    sb.append("]}");
                    out.print(sb.toString());
                    break;
                }

                default:
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print("{\"exito\":false,\"error\":\"Acción inválida.\"}");
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"exito\":false,\"error\":\"Parámetros numéricos inválidos.\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"exito\":false,\"error\":\"Error interno: " + escaparJson(e.getMessage()) + "\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        Usuario usuario = null;
        if (session != null) {
            usuario = (Usuario) session.getAttribute("usuarioLogueado");
            if (usuario == null) {
                usuario = (Usuario) session.getAttribute("usuario");
            }
        }
        if (usuario == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"exito\":false,\"error\":\"Sesión no válida o expirada.\",\"sesionExpirada\":true}");
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null) accion = "";

        try {
            switch (accion) {
                case "enviarPostulacion": {
                    int idPostulacion = Integer.parseInt(request.getParameter("idPostulacion"));
                    String contenido = request.getParameter("mensaje");
                    if (contenido == null || contenido.trim().isEmpty()) {
                        out.print("{\"exito\":false,\"error\":\"El mensaje no puede estar vacío.\"}");
                        return;
                    }
                    contenido = contenido.trim();
                    if (contenido.length() > 2000) {
                        out.print("{\"exito\":false,\"error\":\"El mensaje no puede superar 2000 caracteres.\"}");
                        return;
                    }

                    Postulacion post = postulacionDAO.obtenerPorId(idPostulacion);
                    if (post == null) {
                        out.print("{\"exito\":false,\"error\":\"Postulación inexistente.\"}");
                        return;
                    }

                    String rol = usuario.getRol();
                    int remitenteId = 0;
                    if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp == null || emp.getId() != post.getIdEmpresa()) {
                            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            out.print("{\"exito\":false,\"error\":\"Solo la empresa dueña puede escribir en este chat.\"}");
                            return;
                        }
                        remitenteId = emp.getId();
                    } else if ("ESTUDIANTE".equals(rol)) {
                        Estudiante est = estudianteDAO.obtenerPorUsuarioId(usuario.getId());
                        if (est == null || est.getId() != post.getIdEstudiante()) {
                            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            out.print("{\"exito\":false,\"error\":\"Solo el estudiante postulante puede escribir en este chat.\"}");
                            return;
                        }
                        remitenteId = est.getId();
                    } else {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Rol no autorizado para enviar mensajes en postulaciones.\"}");
                        return;
                    }

                    // Validar regla de envío en servidor
                    ChatDAO.ValidacionChatPostulacion val = chatDAO.puedeEnviarMensajeDetallado(idPostulacion, rol);
                    if (!val.puedeEnviar) {
                        out.print("{\"exito\":false,\"error\":\"" + escaparJson(val.motivo) + "\"}");
                        return;
                    }

                    boolean enviado = chatDAO.enviarMensajePostulacion(idPostulacion, rol, remitenteId, contenido);
                    if (enviado) {
                        out.print("{\"exito\":true,\"mensaje\":\"Mensaje enviado con éxito.\"}");
                    } else {
                        out.print("{\"exito\":false,\"error\":\"No se pudo registrar el mensaje.\"}");
                    }
                    break;
                }

                case "crearSoporte": {
                    if (!"EMPRESA".equals(usuario.getRol())) {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Solo las empresas pueden crear tickets de soporte.\"}");
                        return;
                    }
                    Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                    if (emp == null) {
                        out.print("{\"exito\":false,\"error\":\"Empresa no encontrada.\"}");
                        return;
                    }

                    String asunto = request.getParameter("asunto");
                    String mensajeInicial = request.getParameter("mensaje");
                    if (asunto == null || asunto.trim().isEmpty() || mensajeInicial == null || mensajeInicial.trim().isEmpty()) {
                        out.print("{\"exito\":false,\"error\":\"Asunto y mensaje inicial son obligatorios.\"}");
                        return;
                    }

                    int idConv = chatDAO.crearConversacionSoporte(emp.getId(), asunto.trim(), emp.getRazonSocial(), mensajeInicial.trim());
                    if (idConv > 0) {
                        out.print("{\"exito\":true,\"idConversacion\":" + idConv + ",\"mensaje\":\"Ticket de soporte creado correctamente.\"}");
                    } else {
                        out.print("{\"exito\":false,\"error\":\"Error al crear conversación de soporte.\"}");
                    }
                    break;
                }

                case "enviarSoporte": {
                    int idConv = Integer.parseInt(request.getParameter("idConversacion"));
                    String contenido = request.getParameter("mensaje");
                    if (contenido == null || contenido.trim().isEmpty()) {
                        out.print("{\"exito\":false,\"error\":\"El mensaje no puede estar vacío.\"}");
                        return;
                    }

                    ConversacionSoporte conv = chatDAO.obtenerConversacionSoporte(idConv);
                    if (conv == null) {
                        out.print("{\"exito\":false,\"error\":\"Conversación inexistente.\"}");
                        return;
                    }

                    String rol = usuario.getRol();
                    String nombreRemitente = "";
                    int remitenteId = 0;

                    if ("ADMIN".equals(rol)) {
                        remitenteId = usuario.getId();
                        nombreRemitente = "Soporte PROPATH (" + usuario.getNombre() + ")";
                    } else if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp == null || emp.getId() != conv.getIdEmpresa()) {
                            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            out.print("{\"exito\":false,\"error\":\"No autorizado para esta conversación.\"}");
                            return;
                        }
                        remitenteId = emp.getId();
                        nombreRemitente = emp.getRazonSocial();
                    } else {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Rol no autorizado para soporte.\"}");
                        return;
                    }

                    boolean ok = chatDAO.enviarMensajeSoporte(idConv, rol, remitenteId, nombreRemitente, contenido.trim());
                    if (ok) {
                        out.print("{\"exito\":true,\"mensaje\":\"Mensaje de soporte enviado.\"}");
                    } else {
                        out.print("{\"exito\":false,\"error\":\"No se pudo registrar el mensaje de soporte.\"}");
                    }
                    break;
                }

                case "cambiarEstadoSoporte": {
                    // Permitir a ADMIN o a la EMPRESA dueña cerrar o reabrir el ticket
                    String idConvParam = request.getParameter("idConversacion");
                    String nuevoEstado = request.getParameter("estado");
                    if (idConvParam == null || nuevoEstado == null) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        out.print("{\"exito\":false,\"error\":\"Parámetros incompletos.\"}");
                        return;
                    }
                    int idConv = Integer.parseInt(idConvParam.trim());
                    ConversacionSoporte conv = chatDAO.obtenerConversacionSoporte(idConv);
                    if (conv == null) {
                        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                        out.print("{\"exito\":false,\"error\":\"Ticket no encontrado.\"}");
                        return;
                    }
                    String rol = usuario.getRol();
                    if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp == null || emp.getId() != conv.getIdEmpresa()) {
                            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            out.print("{\"exito\":false,\"error\":\"No autorizado para modificar este ticket.\"}");
                            return;
                        }
                    } else if (!"ADMIN".equals(rol)) {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Rol no autorizado para gestionar tickets.\"}");
                        return;
                    }

                    boolean ok = chatDAO.cambiarEstadoConversacionSoporte(idConv, nuevoEstado);
                    if (ok) {
                        out.print("{\"exito\":true,\"nuevoEstado\":\"" + nuevoEstado.trim().toUpperCase() + "\"}");
                    } else {
                        out.print("{\"exito\":false,\"error\":\"No se pudo actualizar el estado del ticket.\"}");
                    }
                    break;
                }

                case "eliminarTicketSoporte": {
                    // Seguridad: Solo ADMIN o la EMPRESA dueña del ticket pueden eliminarlo, y SOLO si está CERRADA
                    String idConvParam = request.getParameter("idConversacion");
                    if (idConvParam == null) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        out.print("{\"exito\":false,\"error\":\"Identificador de ticket no proporcionado.\"}");
                        return;
                    }
                    int idConv = Integer.parseInt(idConvParam.trim());
                    ConversacionSoporte conv = chatDAO.obtenerConversacionSoporte(idConv);
                    if (conv == null) {
                        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                        out.print("{\"exito\":false,\"error\":\"El ticket no existe o ya fue eliminado.\"}");
                        return;
                    }

                    // 1. Validar que el ticket esté CERRADO en la base de datos
                    if (!"CERRADA".equalsIgnoreCase(conv.getEstado())) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        out.print("{\"exito\":false,\"error\":\"No se puede eliminar un ticket abierto. Debe estar cerrado primero.\"}");
                        return;
                    }

                    // 2. Validar propiedad y permisos de rol
                    String rol = usuario.getRol();
                    if ("EMPRESA".equals(rol)) {
                        Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
                        if (emp == null || emp.getId() != conv.getIdEmpresa()) {
                            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                            out.print("{\"exito\":false,\"error\":\"No tienes autorización para eliminar tickets de otra empresa.\"}");
                            return;
                        }
                    } else if (!"ADMIN".equals(rol)) {
                        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                        out.print("{\"exito\":false,\"error\":\"Rol no autorizado para eliminar tickets.\"}");
                        return;
                    }

                    // 3. Ejecutar eliminación transaccional en DAO
                    boolean eliminado = chatDAO.eliminarConversacionSoporte(idConv);
                    if (eliminado) {
                        out.print("{\"exito\":true,\"mensaje\":\"Ticket cerrado y su historial de mensajes eliminados correctamente.\",\"idEliminado\":" + idConv + "}");
                    } else {
                        out.print("{\"exito\":false,\"error\":\"No se pudo eliminar el ticket. Verifica que su estado sea CERRADA.\"}");
                    }
                    break;
                }

                default:
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print("{\"exito\":false,\"error\":\"Acción inválida.\"}");
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"exito\":false,\"error\":\"Identificador inválido.\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"exito\":false,\"error\":\"Error interno: " + escaparJson(e.getMessage()) + "\"}");
        }
    }

    private String escaparJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
