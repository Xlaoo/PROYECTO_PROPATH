package com.propath.dao;

import com.propath.conexion.ConexionBD;
import com.propath.modelo.Carrera;
import com.propath.modelo.Universidad;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class CatalogoDAO {

    // =========================================================================
    // UNIVERSIDADES
    // =========================================================================

    public List<Universidad> listarUniversidadesActivas() {
        List<Universidad> lista = new ArrayList<>();
        String sql = "SELECT id_universidad, nombre, siglas, tipo, estado FROM catalogo_universidades WHERE estado = 'ACTIVO' ORDER BY nombre ASC";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Universidad(
                    rs.getInt("id_universidad"),
                    rs.getString("nombre"),
                    rs.getString("siglas"),
                    rs.getString("tipo"),
                    rs.getString("estado")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Universidad> listarTodasUniversidades() {
        List<Universidad> lista = new ArrayList<>();
        String sql = "SELECT id_universidad, nombre, siglas, tipo, estado FROM catalogo_universidades ORDER BY nombre ASC";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Universidad(
                    rs.getInt("id_universidad"),
                    rs.getString("nombre"),
                    rs.getString("siglas"),
                    rs.getString("tipo"),
                    rs.getString("estado")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean existeUniversidadPorNombre(String nombre, int excluirId) {
        if (nombre == null || nombre.trim().isEmpty()) return false;
        String sql = "SELECT 1 FROM catalogo_universidades WHERE LOWER(TRIM(nombre)) = LOWER(TRIM(?)) AND id_universidad <> ? LIMIT 1";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre.trim());
            ps.setInt(2, excluirId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean guardarUniversidad(String nombre, String siglas, String tipo) {
        if (nombre == null || nombre.trim().isEmpty()) return false;
        if (existeUniversidadPorNombre(nombre, 0)) return false;
        String sql = "INSERT INTO catalogo_universidades (nombre, siglas, tipo, estado) VALUES (?, ?, ?, 'ACTIVO')";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre.trim());
            ps.setString(2, (siglas != null && !siglas.trim().isEmpty()) ? siglas.trim().toUpperCase() : null);
            ps.setString(3, ("PUBLICA".equalsIgnoreCase(tipo) ? "PUBLICA" : "PRIVADA"));
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizarUniversidad(int id, String nombre, String siglas, String tipo) {
        if (id <= 0 || nombre == null || nombre.trim().isEmpty()) return false;
        if (existeUniversidadPorNombre(nombre, id)) return false;
        String sql = "UPDATE catalogo_universidades SET nombre = ?, siglas = ?, tipo = ? WHERE id_universidad = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre.trim());
            ps.setString(2, (siglas != null && !siglas.trim().isEmpty()) ? siglas.trim().toUpperCase() : null);
            ps.setString(3, ("PUBLICA".equalsIgnoreCase(tipo) ? "PUBLICA" : "PRIVADA"));
            ps.setInt(4, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean cambiarEstadoUniversidad(int id, String nuevoEstado) {
        if (id <= 0 || nuevoEstado == null) return false;
        String sql = "UPDATE catalogo_universidades SET estado = ? WHERE id_universidad = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "INACTIVO".equalsIgnoreCase(nuevoEstado) ? "INACTIVO" : "ACTIVO");
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // =========================================================================
    // CARRERAS
    // =========================================================================

    public List<Carrera> listarCarrerasActivas() {
        List<Carrera> lista = new ArrayList<>();
        String sql = "SELECT id_carrera, nombre, area, estado FROM catalogo_carreras WHERE estado = 'ACTIVO' ORDER BY nombre ASC";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Carrera(
                    rs.getInt("id_carrera"),
                    rs.getString("nombre"),
                    rs.getString("area"),
                    rs.getString("estado")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<Carrera> listarTodasCarreras() {
        List<Carrera> lista = new ArrayList<>();
        String sql = "SELECT id_carrera, nombre, area, estado FROM catalogo_carreras ORDER BY nombre ASC";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Carrera(
                    rs.getInt("id_carrera"),
                    rs.getString("nombre"),
                    rs.getString("area"),
                    rs.getString("estado")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public boolean existeCarreraPorNombre(String nombre, int excluirId) {
        if (nombre == null || nombre.trim().isEmpty()) return false;
        String sql = "SELECT 1 FROM catalogo_carreras WHERE LOWER(TRIM(nombre)) = LOWER(TRIM(?)) AND id_carrera <> ? LIMIT 1";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre.trim());
            ps.setInt(2, excluirId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean guardarCarrera(String nombre, String area) {
        if (nombre == null || nombre.trim().isEmpty()) return false;
        if (existeCarreraPorNombre(nombre, 0)) return false;
        String sql = "INSERT INTO catalogo_carreras (nombre, area, estado) VALUES (?, ?, 'ACTIVO')";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre.trim());
            ps.setString(2, (area != null && !area.trim().isEmpty()) ? area.trim() : "General");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean actualizarCarrera(int id, String nombre, String area) {
        if (id <= 0 || nombre == null || nombre.trim().isEmpty()) return false;
        if (existeCarreraPorNombre(nombre, id)) return false;
        String sql = "UPDATE catalogo_carreras SET nombre = ?, area = ? WHERE id_carrera = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre.trim());
            ps.setString(2, (area != null && !area.trim().isEmpty()) ? area.trim() : "General");
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean cambiarEstadoCarrera(int id, String nuevoEstado) {
        if (id <= 0 || nuevoEstado == null) return false;
        String sql = "UPDATE catalogo_carreras SET estado = ? WHERE id_carrera = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "INACTIVO".equalsIgnoreCase(nuevoEstado) ? "INACTIVO" : "ACTIVO");
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // =========================================================================
    // RELACION NORMALIZADA OFERTA - CARRERAS
    // =========================================================================

    public List<Integer> obtenerCarrerasIdsPorOferta(int idOferta) {
        List<Integer> ids = new ArrayList<>();
        String sql = "SELECT id_carrera FROM oferta_carreras WHERE id_oferta = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idOferta);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("id_carrera"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }

    public void sincronizarCarrerasOferta(int idOferta, List<Integer> idCarreras, String textoCarreras) {
        if (idOferta <= 0) return;
        try (Connection conn = ConexionBD.getConexion()) {
            conn.setAutoCommit(false);
            try {
                // 1. Limpiar carreras previas de la tabla normalizada
                try (PreparedStatement psDel = conn.prepareStatement("DELETE FROM oferta_carreras WHERE id_oferta = ?")) {
                    psDel.setInt(1, idOferta);
                    psDel.executeUpdate();
                }

                // 2. Insertar cada carrera seleccionada
                if (idCarreras != null && !idCarreras.isEmpty()) {
                    try (PreparedStatement psIns = conn.prepareStatement("INSERT IGNORE INTO oferta_carreras (id_oferta, id_carrera) VALUES (?, ?)")) {
                        for (Integer idCar : idCarreras) {
                            if (idCar != null && idCar > 0) {
                                psIns.setInt(1, idOferta);
                                psIns.setInt(2, idCar);
                                psIns.addBatch();
                            }
                        }
                        psIns.executeBatch();
                    }
                }

                // 3. Mantener actualizado el campo de texto histórico ofertas_practicas.carrera
                if (textoCarreras != null && !textoCarreras.trim().isEmpty()) {
                    try (PreparedStatement psUp = conn.prepareStatement("UPDATE ofertas_practicas SET carrera = ? WHERE id_oferta = ?")) {
                        psUp.setString(1, textoCarreras.trim());
                        psUp.setInt(2, idOferta);
                        psUp.executeUpdate();
                    }
                }

                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
