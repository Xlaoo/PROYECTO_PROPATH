package com.propath.dao;

import com.propath.conexion.ConexionBD;
import com.propath.modelo.OfertaPractica;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * DAO para la gestión de ofertas favoritas guardadas por estudiantes (Mejora 7).
 */
public class OfertaFavoritaDAO {

    public boolean esFavorita(int idEstudiante, int idOferta) {
        if (idEstudiante <= 0 || idOferta <= 0) return false;
        String sql = "SELECT 1 FROM ofertas_favoritas WHERE id_estudiante = ? AND id_oferta = ? LIMIT 1";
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

    /**
     * Alterna el estado de favorito de una oferta para un estudiante.
     *
     * @return true si quedó marcada como favorita, false si fue eliminada de favoritos.
     */
    public boolean toggleFavorito(int idEstudiante, int idOferta) {
        if (idEstudiante <= 0 || idOferta <= 0) return false;
        if (esFavorita(idEstudiante, idOferta)) {
            String sqlDel = "DELETE FROM ofertas_favoritas WHERE id_estudiante = ? AND id_oferta = ?";
            try (Connection conn = ConexionBD.getConexion();
                 PreparedStatement ps = conn.prepareStatement(sqlDel)) {
                ps.setInt(1, idEstudiante);
                ps.setInt(2, idOferta);
                ps.executeUpdate();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            return false;
        } else {
            String sqlIns = "INSERT IGNORE INTO ofertas_favoritas (id_estudiante, id_oferta) VALUES (?, ?)";
            try (Connection conn = ConexionBD.getConexion();
                 PreparedStatement ps = conn.prepareStatement(sqlIns)) {
                ps.setInt(1, idEstudiante);
                ps.setInt(2, idOferta);
                ps.executeUpdate();
                return true;
            } catch (SQLException e) {
                e.printStackTrace();
                return false;
            }
        }
    }

    public Set<Integer> obtenerIdsFavoritas(int idEstudiante) {
        Set<Integer> ids = new HashSet<>();
        if (idEstudiante <= 0) return ids;
        String sql = "SELECT id_oferta FROM ofertas_favoritas WHERE id_estudiante = ?";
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

    public List<OfertaPractica> listarOfertasFavoritas(int idEstudiante) {
        List<OfertaPractica> lista = new ArrayList<>();
        if (idEstudiante <= 0) return lista;
        String sql = "SELECT o.id_oferta, o.id_empresa, o.titulo, o.descripcion, o.requisitos, o.carrera, "
                   + "o.modalidad, o.vacantes, o.fecha_publicacion, o.fecha_limite, o.estado, o.ubicacion, o.remuneracion, "
                   + "e.razon_social AS empresa "
                   + "FROM ofertas_favoritas f "
                   + "INNER JOIN ofertas_practicas o ON f.id_oferta = o.id_oferta "
                   + "INNER JOIN empresas e ON o.id_empresa = e.id_empresa "
                   + "WHERE f.id_estudiante = ? "
                   + "ORDER BY f.fecha_guardado DESC";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idEstudiante);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OfertaPractica o = new OfertaPractica();
                    o.setId(rs.getInt("id_oferta"));
                    o.setIdEmpresa(rs.getInt("id_empresa"));
                    o.setTitulo(rs.getString("titulo"));
                    o.setDescripcion(rs.getString("descripcion"));
                    o.setRequisitos(rs.getString("requisitos"));
                    o.setCarrera(rs.getString("carrera"));
                    o.setModalidad(rs.getString("modalidad"));
                    o.setVacantes(rs.getInt("vacantes"));
                    o.setEstado(rs.getString("estado"));
                    o.setUbicacion(rs.getString("ubicacion"));
                    o.setRemuneracion(rs.getString("remuneracion"));
                    o.setEmpresa(rs.getString("empresa"));
                    if (rs.getDate("fecha_limite") != null) {
                        o.setFechaLimite(rs.getDate("fecha_limite").toString());
                    }
                    if (rs.getTimestamp("fecha_publicacion") != null) {
                        o.setFechaPublicacion(rs.getTimestamp("fecha_publicacion").toString());
                    }
                    lista.add(o);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int contarFavoritas(int idEstudiante) {
        if (idEstudiante <= 0) return 0;
        String sql = "SELECT COUNT(*) FROM ofertas_favoritas WHERE id_estudiante = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idEstudiante);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
}
