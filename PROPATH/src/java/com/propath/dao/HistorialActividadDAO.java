package com.propath.dao;

import com.propath.conexion.ConexionBD;
import com.propath.modelo.ActividadHistorial;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO para registrar y consultar el historial de actividad de usuarios en la plataforma (Mejora 8).
 */
public class HistorialActividadDAO {

    /**
     * Registra una acción en la bitácora sin propagar excepciones que interrumpan el flujo principal.
     */
    public static void registrar(Integer idUsuario, String rol, String modulo, String accion, String descripcion, String ipOrigen) {
        String sql = "INSERT INTO historial_actividad (id_usuario, rol, modulo, accion, descripcion, ip_origen) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (idUsuario != null && idUsuario > 0) {
                ps.setInt(1, idUsuario);
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            String rolSeg = (rol != null && !rol.trim().isEmpty()) ? rol.trim().toUpperCase() : "SISTEMA";
            String modSeg = (modulo != null && !modulo.trim().isEmpty()) ? modulo.trim().toUpperCase() : "GENERAL";
            String accSeg = (accion != null && !accion.trim().isEmpty()) ? accion.trim().toUpperCase() : "ACCION";
            String descSeg = (descripcion != null) ? descripcion.trim() : "";
            if (descSeg.length() > 500) descSeg = descSeg.substring(0, 500);
            String ipSeg = (ipOrigen != null && !ipOrigen.trim().isEmpty()) ? ipOrigen.trim() : null;
            if (ipSeg != null && ipSeg.length() > 45) ipSeg = ipSeg.substring(0, 45);

            ps.setString(2, rolSeg);
            ps.setString(3, modSeg);
            ps.setString(4, accSeg);
            ps.setString(5, descSeg);
            if (ipSeg != null) {
                ps.setString(6, ipSeg);
            } else {
                ps.setNull(6, Types.VARCHAR);
            }
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[HistorialActividadDAO] Error registrando actividad: " + e.getMessage());
        }
    }

    public List<ActividadHistorial> listarPorUsuario(int idUsuario, int limite) {
        List<ActividadHistorial> lista = new ArrayList<>();
        if (idUsuario <= 0) return lista;
        int lim = Math.max(1, Math.min(200, limite));
        String sql = "SELECT h.id_actividad, h.id_usuario, h.rol, h.modulo, h.accion, h.descripcion, h.ip_origen, h.fecha_registro, "
                   + "CONCAT(COALESCE(u.nombre,''), ' ', COALESCE(u.apellidos,'')) AS nombre_usuario, u.correo "
                   + "FROM historial_actividad h "
                   + "LEFT JOIN usuarios u ON h.id_usuario = u.id_usuario "
                   + "WHERE h.id_usuario = ? "
                   + "ORDER BY h.id_actividad DESC LIMIT ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, lim);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<ActividadHistorial> listarGlobal(String rol, String modulo, String busqueda, int limite) {
        List<ActividadHistorial> lista = new ArrayList<>();
        int lim = Math.max(1, Math.min(500, limite));
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT h.id_actividad, h.id_usuario, h.rol, h.modulo, h.accion, h.descripcion, h.ip_origen, h.fecha_registro, ")
           .append("CONCAT(COALESCE(u.nombre,''), ' ', COALESCE(u.apellidos,'')) AS nombre_usuario, u.correo ")
           .append("FROM historial_actividad h ")
           .append("LEFT JOIN usuarios u ON h.id_usuario = u.id_usuario WHERE 1=1 ");

        List<Object> params = new ArrayList<>();
        if (rol != null && !rol.trim().isEmpty() && !"TODOS".equalsIgnoreCase(rol.trim())) {
            sql.append("AND UPPER(h.rol) = ? ");
            params.add(rol.trim().toUpperCase());
        }
        if (modulo != null && !modulo.trim().isEmpty() && !"TODOS".equalsIgnoreCase(modulo.trim())) {
            sql.append("AND UPPER(h.modulo) = ? ");
            params.add(modulo.trim().toUpperCase());
        }
        if (busqueda != null && !busqueda.trim().isEmpty()) {
            sql.append("AND (LOWER(h.descripcion) LIKE ? OR LOWER(h.accion) LIKE ? OR LOWER(COALESCE(u.correo,'')) LIKE ? OR LOWER(COALESCE(u.nombre,'')) LIKE ?) ");
            String term = "%" + busqueda.trim().toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
            params.add(term);
        }
        sql.append("ORDER BY h.id_actividad DESC LIMIT ?");
        params.add(lim);

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    private ActividadHistorial mapear(ResultSet rs) throws SQLException {
        ActividadHistorial a = new ActividadHistorial();
        a.setId(rs.getInt("id_actividad"));
        int uid = rs.getInt("id_usuario");
        a.setIdUsuario(rs.wasNull() ? null : uid);
        a.setRol(rs.getString("rol"));
        a.setModulo(rs.getString("modulo"));
        a.setAccion(rs.getString("accion"));
        a.setDescripcion(rs.getString("descripcion"));
        a.setIpOrigen(rs.getString("ip_origen"));
        String nom = rs.getString("nombre_usuario");
        a.setNombreUsuario(nom != null && !nom.trim().isEmpty() ? nom.trim() : "Sistema");
        a.setCorreoUsuario(rs.getString("correo"));
        if (rs.getTimestamp("fecha_registro") != null) {
            a.setFechaRegistro(rs.getTimestamp("fecha_registro").toString());
        }
        return a;
    }
}
