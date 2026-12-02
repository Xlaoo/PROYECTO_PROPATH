package com.propath.dao;

import com.propath.conexion.ConexionBD;
import com.propath.modelo.ConversacionSoporte;
import com.propath.modelo.MensajeChatPostulacion;
import com.propath.modelo.MensajeSoporte;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class ChatDAO {

    // =========================================================================
    // CHAT SELECCIÓN: EMPRESA <-> ESTUDIANTE (Por Postulación)
    // =========================================================================

    public List<MensajeChatPostulacion> listarMensajesPostulacion(int idPostulacion) {
        List<MensajeChatPostulacion> lista = new ArrayList<>();
        String sql = "SELECT m.id_mensaje, m.id_postulacion, m.remitente_tipo, m.remitente_id, "
                   + "m.mensaje, m.leido, m.fecha_envio, "
                   + "CASE WHEN m.remitente_tipo = 'EMPRESA' THEN emp.razon_social "
                   + "     ELSE CONCAT(est.nombres, ' ', est.apellidos) END AS remitente_nombre, "
                   + "est.foto_perfil AS estudiante_foto "
                   + "FROM chat_postulacion_mensajes m "
                   + "INNER JOIN postulaciones p ON m.id_postulacion = p.id_postulacion "
                   + "INNER JOIN ofertas_practicas o ON p.id_oferta = o.id_oferta "
                   + "INNER JOIN empresas emp ON o.id_empresa = emp.id_empresa "
                   + "INNER JOIN estudiantes est ON p.id_estudiante = est.id_estudiante "
                   + "WHERE m.id_postulacion = ? "
                   + "ORDER BY m.fecha_envio ASC, m.id_mensaje ASC";

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPostulacion);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    MensajeChatPostulacion msg = new MensajeChatPostulacion();
                    msg.setId(rs.getInt("id_mensaje"));
                    msg.setIdPostulacion(rs.getInt("id_postulacion"));
                    msg.setRemitenteTipo(rs.getString("remitente_tipo"));
                    msg.setRemitenteId(rs.getInt("remitente_id"));
                    msg.setRemitenteNombre(rs.getString("remitente_nombre"));
                    msg.setRemitenteFoto(rs.getString("estudiante_foto"));
                    msg.setMensaje(rs.getString("mensaje"));
                    msg.setLeido(rs.getBoolean("leido"));
                    msg.setFechaEnvio(rs.getString("fecha_envio"));
                    lista.add(msg);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public static class ValidacionChatPostulacion {
        public final boolean puedeEnviar;
        public final String motivo;

        public ValidacionChatPostulacion(boolean puedeEnviar, String motivo) {
            this.puedeEnviar = puedeEnviar;
            this.motivo = motivo;
        }
    }

    public ValidacionChatPostulacion puedeEnviarMensajeDetallado(int idPostulacion, String remitenteTipo) {
        String sql = "SELECT p.estado, p.primer_mensaje_enviado FROM postulaciones p WHERE p.id_postulacion = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPostulacion);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String estado = rs.getString("estado");
                    boolean primerMsgEnviado = rs.getBoolean("primer_mensaje_enviado");

                    // 1. Si está NO_SELECCIONADO o RETIRADO -> Bloqueado para ambos
                    if ("NO_SELECCIONADO".equalsIgnoreCase(estado) || "RETIRADO".equalsIgnoreCase(estado)) {
                        return new ValidacionChatPostulacion(false, "El proceso de postulación ha finalizado (" + estado + "). No se permiten nuevos mensajes.");
                    }

                    // 2. Si está POSTULADO (pendiente inicial)
                    if ("POSTULADO".equalsIgnoreCase(estado)) {
                        if ("EMPRESA".equalsIgnoreCase(remitenteTipo)) {
                            if (primerMsgEnviado) {
                                return new ValidacionChatPostulacion(false, "Ya enviaste el primer mensaje al estudiante mientras la postulación está en POSTULADO. Debes esperar su respuesta o cambiar el estado a EN REVISIÓN para enviar más mensajes.");
                            } else {
                                return new ValidacionChatPostulacion(true, "");
                            }
                        } else {
                            if (!primerMsgEnviado) {
                                return new ValidacionChatPostulacion(false, "La postulación está pendiente de revisión inicial. Podrás escribir una vez que la empresa te envíe el primer mensaje o pase a revisión.");
                            } else {
                                return new ValidacionChatPostulacion(true, "");
                            }
                        }
                    }

                    // 3. Si está EN_REVISION o SELECCIONADO -> Comunicación normal abierta
                    return new ValidacionChatPostulacion(true, "");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return new ValidacionChatPostulacion(false, "Postulación no encontrada.");
    }

    public boolean puedeEnviarMensaje(int idPostulacion, String remitenteTipo) {
        return puedeEnviarMensajeDetallado(idPostulacion, remitenteTipo).puedeEnviar;
    }

    public boolean enviarMensajePostulacion(int idPostulacion, String remitenteTipo, int remitenteId, String texto) {
        if (idPostulacion <= 0 || texto == null || texto.trim().isEmpty()) {
            return false;
        }

        if (!puedeEnviarMensaje(idPostulacion, remitenteTipo)) {
            return false;
        }

        String sqlMsg = "INSERT INTO chat_postulacion_mensajes (id_postulacion, remitente_tipo, remitente_id, mensaje, leido) "
                      + "VALUES (?, ?, ?, ?, FALSE)";

        try (Connection conn = ConexionBD.getConexion()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sqlMsg, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, idPostulacion);
                    ps.setString(2, remitenteTipo.toUpperCase());
                    ps.setInt(3, remitenteId);
                    ps.setString(4, texto.trim());
                    ps.executeUpdate();
                }

                // Si fue la empresa, marcar primer_mensaje_enviado = true
                if ("EMPRESA".equalsIgnoreCase(remitenteTipo)) {
                    try (PreparedStatement psUp = conn.prepareStatement(
                            "UPDATE postulaciones SET primer_mensaje_enviado = TRUE WHERE id_postulacion = ?")) {
                        psUp.setInt(1, idPostulacion);
                        psUp.executeUpdate();
                    }
                }

                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public void marcarMensajesLeidosPostulacion(int idPostulacion, String destinatarioTipo) {
        // Marca como leídos los mensajes que NO fueron enviados por destinatarioTipo
        String sql = "UPDATE chat_postulacion_mensajes SET leido = TRUE "
                   + "WHERE id_postulacion = ? AND remitente_tipo <> ? AND leido = FALSE";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPostulacion);
            ps.setString(2, destinatarioTipo.toUpperCase());
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public int contarNoLeidosPostulacion(int idPostulacion, String destinatarioTipo) {
        String sql = "SELECT COUNT(*) FROM chat_postulacion_mensajes "
                   + "WHERE id_postulacion = ? AND remitente_tipo <> ? AND leido = FALSE";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPostulacion);
            ps.setString(2, destinatarioTipo.toUpperCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // =========================================================================
    // CHAT SOPORTE: EMPRESA <-> ADMIN
    // =========================================================================

    public List<ConversacionSoporte> listarConversacionesSoporteEmpresa(int idEmpresa) {
        List<ConversacionSoporte> lista = new ArrayList<>();
        String sql = "SELECT c.id_conversacion, c.id_empresa, c.asunto, c.estado, c.fecha_creacion, c.fecha_actualizacion, "
                   + "emp.razon_social AS empresa_nombre, "
                   + "(SELECT m.mensaje FROM chat_soporte_mensajes m WHERE m.id_conversacion = c.id_conversacion ORDER BY m.id_mensaje DESC LIMIT 1) AS ultimo_mensaje, "
                   + "(SELECT COUNT(*) FROM chat_soporte_mensajes m WHERE m.id_conversacion = c.id_conversacion AND m.remitente_tipo = 'ADMIN' AND m.leido = FALSE) AS no_leidos "
                   + "FROM chat_soporte_conversaciones c "
                   + "INNER JOIN empresas emp ON c.id_empresa = emp.id_empresa "
                   + "WHERE c.id_empresa = ? "
                   + "ORDER BY c.fecha_actualizacion DESC";

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idEmpresa);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearConversacionSoporte(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<ConversacionSoporte> listarTodasConversacionesSoporteAdmin() {
        List<ConversacionSoporte> lista = new ArrayList<>();
        String sql = "SELECT c.id_conversacion, c.id_empresa, c.asunto, c.estado, c.fecha_creacion, c.fecha_actualizacion, "
                   + "emp.razon_social AS empresa_nombre, "
                   + "(SELECT m.mensaje FROM chat_soporte_mensajes m WHERE m.id_conversacion = c.id_conversacion ORDER BY m.id_mensaje DESC LIMIT 1) AS ultimo_mensaje, "
                   + "(SELECT COUNT(*) FROM chat_soporte_mensajes m WHERE m.id_conversacion = c.id_conversacion AND m.remitente_tipo = 'EMPRESA' AND m.leido = FALSE) AS no_leidos "
                   + "FROM chat_soporte_conversaciones c "
                   + "INNER JOIN empresas emp ON c.id_empresa = emp.id_empresa "
                   + "ORDER BY c.fecha_actualizacion DESC";

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(mapearConversacionSoporte(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public ConversacionSoporte obtenerConversacionSoporte(int idConversacion) {
        String sql = "SELECT c.id_conversacion, c.id_empresa, c.asunto, c.estado, c.fecha_creacion, c.fecha_actualizacion, "
                   + "emp.razon_social AS empresa_nombre, '' AS ultimo_mensaje, 0 AS no_leidos "
                   + "FROM chat_soporte_conversaciones c "
                   + "INNER JOIN empresas emp ON c.id_empresa = emp.id_empresa "
                   + "WHERE c.id_conversacion = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idConversacion);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapearConversacionSoporte(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public int crearConversacionSoporte(int idEmpresa, String asunto, String primerMensaje, String nombreRemitente) {
        if (idEmpresa <= 0 || asunto == null || asunto.trim().isEmpty() || primerMensaje == null || primerMensaje.trim().isEmpty()) {
            return -1;
        }

        String sqlConv = "INSERT INTO chat_soporte_conversaciones (id_empresa, asunto, estado) VALUES (?, ?, 'ABIERTA')";
        String sqlMsg = "INSERT INTO chat_soporte_mensajes (id_conversacion, remitente_tipo, remitente_id, nombre_remitente, mensaje, leido) "
                      + "VALUES (?, 'EMPRESA', ?, ?, ?, FALSE)";

        try (Connection conn = ConexionBD.getConexion()) {
            conn.setAutoCommit(false);
            try {
                int idGenConv = -1;
                try (PreparedStatement psConv = conn.prepareStatement(sqlConv, Statement.RETURN_GENERATED_KEYS)) {
                    psConv.setInt(1, idEmpresa);
                    psConv.setString(2, asunto.trim());
                    psConv.executeUpdate();
                    try (ResultSet rsG = psConv.getGeneratedKeys()) {
                        if (rsG.next()) idGenConv = rsG.getInt(1);
                    }
                }

                if (idGenConv > 0) {
                    try (PreparedStatement psMsg = conn.prepareStatement(sqlMsg)) {
                        psMsg.setInt(1, idGenConv);
                        psMsg.setInt(2, idEmpresa);
                        psMsg.setString(3, nombreRemitente != null ? nombreRemitente.trim() : "Empresa");
                        psMsg.setString(4, primerMensaje.trim());
                        psMsg.executeUpdate();
                    }
                }

                conn.commit();
                return idGenConv;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        }
    }

    public List<MensajeSoporte> listarMensajesSoporte(int idConversacion) {
        List<MensajeSoporte> lista = new ArrayList<>();
        String sql = "SELECT id_mensaje, id_conversacion, remitente_tipo, remitente_id, nombre_remitente, "
                   + "mensaje, leido, fecha_envio "
                   + "FROM chat_soporte_mensajes "
                   + "WHERE id_conversacion = ? "
                   + "ORDER BY fecha_envio ASC, id_mensaje ASC";

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idConversacion);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    MensajeSoporte m = new MensajeSoporte();
                    m.setId(rs.getInt("id_mensaje"));
                    m.setIdConversacion(rs.getInt("id_conversacion"));
                    m.setRemitenteTipo(rs.getString("remitente_tipo"));
                    m.setRemitenteId(rs.getInt("remitente_id"));
                    m.setNombreRemitente(rs.getString("nombre_remitente"));
                    m.setMensaje(rs.getString("mensaje"));
                    m.setLeido(rs.getBoolean("leido"));
                    m.setFechaEnvio(rs.getString("fecha_envio"));
                    lista.add(m);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean enviarMensajeSoporte(int idConversacion, String remitenteTipo, int remitenteId, String nombreRemitente, String texto) {
        if (idConversacion <= 0 || texto == null || texto.trim().isEmpty()) {
            return false;
        }

        ConversacionSoporte conv = obtenerConversacionSoporte(idConversacion);
        if (conv == null || !"ABIERTA".equalsIgnoreCase(conv.getEstado())) {
            return false;
        }

        String sqlMsg = "INSERT INTO chat_soporte_mensajes (id_conversacion, remitente_tipo, remitente_id, nombre_remitente, mensaje, leido) "
                      + "VALUES (?, ?, ?, ?, ?, FALSE)";
        String sqlTouch = "UPDATE chat_soporte_conversaciones SET fecha_actualizacion = CURRENT_TIMESTAMP WHERE id_conversacion = ?";

        try (Connection conn = ConexionBD.getConexion()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sqlMsg)) {
                    ps.setInt(1, idConversacion);
                    ps.setString(2, remitenteTipo.toUpperCase());
                    ps.setInt(3, remitenteId);
                    ps.setString(4, nombreRemitente != null ? nombreRemitente.trim() : remitenteTipo);
                    ps.setString(5, texto.trim());
                    ps.executeUpdate();
                }

                try (PreparedStatement psTouch = conn.prepareStatement(sqlTouch)) {
                    psTouch.setInt(1, idConversacion);
                    psTouch.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public void marcarMensajesLeidosSoporte(int idConversacion, String destinatarioTipo) {
        String sql = "UPDATE chat_soporte_mensajes SET leido = TRUE "
                   + "WHERE id_conversacion = ? AND remitente_tipo <> ? AND leido = FALSE";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idConversacion);
            ps.setString(2, destinatarioTipo.toUpperCase());
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public boolean cambiarEstadoConversacionSoporte(int idConversacion, String nuevoEstado) {
        if (idConversacion <= 0 || nuevoEstado == null) return false;
        String estadoNorm = nuevoEstado.trim().toUpperCase();
        if (!"ABIERTA".equals(estadoNorm) && !"CERRADA".equals(estadoNorm)) return false;
        String sql = "UPDATE chat_soporte_conversaciones SET estado = ?, fecha_actualizacion = CURRENT_TIMESTAMP WHERE id_conversacion = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, estadoNorm);
            ps.setInt(2, idConversacion);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean eliminarConversacionSoporte(int idConversacion) {
        if (idConversacion <= 0) return false;

        String sqlDeleteMensajes = "DELETE FROM chat_soporte_mensajes WHERE id_conversacion = ?";
        String sqlDeleteConversacion = "DELETE FROM chat_soporte_conversaciones WHERE id_conversacion = ? AND estado = 'CERRADA'";

        try (Connection conn = ConexionBD.getConexion()) {
            conn.setAutoCommit(false);
            try {
                // 1. Eliminar mensajes pertenecientes exclusivamente a este ticket
                try (PreparedStatement psMsgs = conn.prepareStatement(sqlDeleteMensajes)) {
                    psMsgs.setInt(1, idConversacion);
                    psMsgs.executeUpdate();
                }

                // 2. Eliminar la conversación solo si su estado es CERRADA
                int filasAfectadas = 0;
                try (PreparedStatement psConv = conn.prepareStatement(sqlDeleteConversacion)) {
                    psConv.setInt(1, idConversacion);
                    filasAfectadas = psConv.executeUpdate();
                }

                if (filasAfectadas > 0) {
                    conn.commit();
                    return true;
                } else {
                    conn.rollback();
                    return false;
                }
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private ConversacionSoporte mapearConversacionSoporte(ResultSet rs) throws SQLException {
        ConversacionSoporte c = new ConversacionSoporte();
        c.setId(rs.getInt("id_conversacion"));
        c.setIdEmpresa(rs.getInt("id_empresa"));
        c.setAsunto(rs.getString("asunto"));
        c.setEstado(rs.getString("estado"));
        c.setFechaCreacion(rs.getString("fecha_creacion"));
        c.setFechaActualizacion(rs.getString("fecha_actualizacion"));
        c.setEmpresaRazonSocial(rs.getString("empresa_nombre"));
        c.setUltimoMensaje(rs.getString("ultimo_mensaje"));
        c.setMensajesNoLeidos(rs.getInt("no_leidos"));
        return c;
    }
}
