package com.propath.dao;

import com.propath.conexion.ConexionBD;
import com.propath.modelo.ReporteOferta;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * DAO para la gestión de denuncias de ofertas sospechosas (Mejora 10).
 */
public class ReporteOfertaDAO {

    public boolean yaReporto(int idEstudiante, int idOferta) {
        if (idEstudiante <= 0 || idOferta <= 0) return false;
        String sql = "SELECT 1 FROM reportes_ofertas WHERE id_estudiante = ? AND id_oferta = ? LIMIT 1";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idEstudiante);
            ps.setInt(2, idOferta);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Set<Integer> obtenerIdsReportadasPorEstudiante(int idEstudiante) {
        Set<Integer> ids = new HashSet<>();
        if (idEstudiante <= 0) return ids;
        String sql = "SELECT id_oferta FROM reportes_ofertas WHERE id_estudiante = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idEstudiante);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("id_oferta"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }

    /**
     * Registra un reporte de oferta sospechosa.
     *
     * @return id generado (>0), -2 si ya reportó previamente, o -1 si ocurrió un error.
     */
    public int crearReporte(int idOferta, int idEstudiante, String motivo, String descripcion) {
        if (idOferta <= 0 || idEstudiante <= 0 || motivo == null || motivo.trim().isEmpty()) {
            return -1;
        }
        if (yaReporto(idEstudiante, idOferta)) {
            return -2;
        }
        String desc = (descripcion != null) ? descripcion.trim() : "";
        if (desc.length() > 1000) desc = desc.substring(0, 1000);
        String mot = motivo.trim();
        if (mot.length() > 120) mot = mot.substring(0, 120);

        String sql = "INSERT INTO reportes_ofertas (id_oferta, id_estudiante, motivo, descripcion, estado) "
                   + "VALUES (?, ?, ?, ?, 'PENDIENTE')";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, idOferta);
            ps.setInt(2, idEstudiante);
            ps.setString(3, mot);
            ps.setString(4, desc);
            if (ps.executeUpdate() > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public List<ReporteOferta> listarTodos(String filtroEstado) {
        List<ReporteOferta> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT r.id_reporte, r.id_oferta, r.id_estudiante, r.motivo, r.descripcion, r.estado, ")
           .append("r.respuesta_admin, r.fecha_reporte, r.fecha_revision, ")
           .append("o.titulo AS titulo_oferta, o.estado AS estado_oferta, emp.razon_social AS empresa_oferta, ")
           .append("CONCAT(COALESCE(est.nombres,''), ' ', COALESCE(est.apellidos,'')) AS nombre_estudiante, u.correo AS correo_estudiante ")
           .append("FROM reportes_ofertas r ")
           .append("INNER JOIN ofertas_practicas o ON r.id_oferta = o.id_oferta ")
           .append("INNER JOIN empresas emp ON o.id_empresa = emp.id_empresa ")
           .append("INNER JOIN estudiantes est ON r.id_estudiante = est.id_estudiante ")
           .append("INNER JOIN usuarios u ON est.id_usuario = u.id_usuario ");

        boolean filtrar = filtroEstado != null && !filtroEstado.trim().isEmpty() && !"TODOS".equalsIgnoreCase(filtroEstado.trim());
        if (filtrar) {
            sql.append("WHERE r.estado = ? ");
        }
        sql.append("ORDER BY FIELD(r.estado, 'PENDIENTE', 'REVISADO', 'OFERTA_CERRADA', 'DESCARTADO'), r.id_reporte DESC");

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (filtrar) {
                ps.setString(1, filtroEstado.trim().toUpperCase());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ReporteOferta r = new ReporteOferta();
                    r.setId(rs.getInt("id_reporte"));
                    r.setIdOferta(rs.getInt("id_oferta"));
                    r.setIdEstudiante(rs.getInt("id_estudiante"));
                    r.setMotivo(rs.getString("motivo"));
                    r.setDescripcion(rs.getString("descripcion"));
                    r.setEstado(rs.getString("estado"));
                    r.setRespuestaAdmin(rs.getString("respuesta_admin"));
                    r.setTituloOferta(rs.getString("titulo_oferta"));
                    r.setEstadoOferta(rs.getString("estado_oferta"));
                    r.setEmpresaOferta(rs.getString("empresa_oferta"));
                    r.setNombreEstudiante(rs.getString("nombre_estudiante"));
                    r.setCorreoEstudiante(rs.getString("correo_estudiante"));
                    if (rs.getTimestamp("fecha_reporte") != null) {
                        r.setFechaReporte(rs.getTimestamp("fecha_reporte").toString());
                    }
                    if (rs.getTimestamp("fecha_revision") != null) {
                        r.setFechaRevision(rs.getTimestamp("fecha_revision").toString());
                    }
                    lista.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int contarPendientes() {
        String sql = "SELECT COUNT(*) FROM reportes_ofertas WHERE estado = 'PENDIENTE'";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Resuelve un reporte. Si el nuevo estado es OFERTA_CERRADA, cierra la oferta en la misma transacción.
     */
    public boolean resolverReporte(int idReporte, String nuevoEstado, String respuestaAdmin) {
        if (idReporte <= 0 || nuevoEstado == null) return false;
        String estNorm = nuevoEstado.trim().toUpperCase();
        if (!"REVISADO".equals(estNorm) && !"OFERTA_CERRADA".equals(estNorm) && !"DESCARTADO".equals(estNorm)) {
            return false;
        }
        String resp = respuestaAdmin != null ? respuestaAdmin.trim() : "";
        if (resp.length() > 500) resp = resp.substring(0, 500);

        try (Connection conn = ConexionBD.getConexion()) {
            conn.setAutoCommit(false);
            try {
                int idOferta = 0;
                try (PreparedStatement psGet = conn.prepareStatement("SELECT id_oferta FROM reportes_ofertas WHERE id_reporte = ?")) {
                    psGet.setInt(1, idReporte);
                    try (ResultSet rs = psGet.executeQuery()) {
                        if (rs.next()) idOferta = rs.getInt("id_oferta");
                    }
                }
                if (idOferta <= 0) {
                    conn.rollback();
                    return false;
                }

                try (PreparedStatement psUp = conn.prepareStatement(
                        "UPDATE reportes_ofertas SET estado = ?, respuesta_admin = ?, fecha_revision = CURRENT_TIMESTAMP WHERE id_reporte = ?")) {
                    psUp.setString(1, estNorm);
                    psUp.setString(2, resp);
                    psUp.setInt(3, idReporte);
                    if (psUp.executeUpdate() <= 0) {
                        conn.rollback();
                        return false;
                    }
                }

                if ("OFERTA_CERRADA".equals(estNorm)) {
                    try (PreparedStatement psClose = conn.prepareStatement(
                            "UPDATE ofertas_practicas SET estado = 'CERRADA' WHERE id_oferta = ?")) {
                        psClose.setInt(1, idOferta);
                        psClose.executeUpdate();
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
}
