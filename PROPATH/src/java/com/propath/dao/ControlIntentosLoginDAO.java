package com.propath.dao;

import com.propath.conexion.ConexionBD;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * DAO para la persistencia de intentos fallidos de inicio de sesión y bloqueo
 * temporal contra ataques de fuerza bruta en la tabla control_intentos_login.
 */
public class ControlIntentosLoginDAO {

    public static final int MAX_INTENTOS_FALLIDOS = 5;
    public static final int MINUTOS_BLOQUEO = 2;

    public long obtenerSegundosBloqueoPorIp(String ipOrigen) {
        if (ipOrigen == null || ipOrigen.trim().isEmpty()) {
            return 0L;
        }
        return obtenerSegundosBloqueoRestantes("ip:" + ipOrigen.trim());
    }

    public int registrarIntentoFallidoIp(String ipOrigen) {
        if (ipOrigen == null || ipOrigen.trim().isEmpty()) {
            return 0;
        }
        return registrarIntentoFallido("ip:" + ipOrigen.trim(), ipOrigen.trim());
    }

    public void limpiarIntentosIp(String ipOrigen) {
        if (ipOrigen == null || ipOrigen.trim().isEmpty()) {
            return;
        }
        limpiarIntentos("ip:" + ipOrigen.trim());
    }

    /**
     * Retorna los segundos restantes de bloqueo para un identificador (correo),
     * o 0 si no está bloqueado. Si el bloqueo ya expiró, reinicia el contador.
     */
    public long obtenerSegundosBloqueoRestantes(String identificador) {
        if (identificador == null || identificador.trim().isEmpty()) {
            return 0L;
        }
        String idNorm = identificador.trim().toLowerCase();
        String sql = "SELECT intentos_fallidos, TIMESTAMPDIFF(SECOND, NOW(), fecha_bloqueo) AS seg_restantes, fecha_bloqueo "
                   + "FROM control_intentos_login WHERE identificador = ? LIMIT 1";

        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, idNorm);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    if (rs.getTimestamp("fecha_bloqueo") != null) {
                        long seg = rs.getLong("seg_restantes");
                        if (seg > 0) {
                            return seg;
                        }
                        // El bloqueo ya expiró: limpiar automáticamente
                        limpiarIntentos(idNorm);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0L;
    }

    /**
     * Registra un intento fallido para el identificador e IP dados.
     * Al alcanzar MAX_INTENTOS_FALLIDOS aplica un bloqueo temporal de MINUTOS_BLOQUEO minutos.
     *
     * @return Número acumulado de intentos fallidos tras este registro.
     */
    public int registrarIntentoFallido(String identificador, String ipOrigen) {
        if (identificador == null || identificador.trim().isEmpty()) {
            return 0;
        }
        String idNorm = identificador.trim().toLowerCase();
        String ipSegura = (ipOrigen != null && !ipOrigen.trim().isEmpty()) ? ipOrigen.trim() : "127.0.0.1";
        if (ipSegura.length() > 45) {
            ipSegura = ipSegura.substring(0, 45);
        }

        String sqlUpsert = "INSERT INTO control_intentos_login (identificador, ip_origen, intentos_fallidos, fecha_bloqueo) "
                         + "VALUES (?, ?, 1, NULL) "
                         + "ON DUPLICATE KEY UPDATE "
                         + "ip_origen = VALUES(ip_origen), "
                         + "intentos_fallidos = IF(fecha_bloqueo IS NOT NULL AND fecha_bloqueo <= NOW(), 1, intentos_fallidos + 1), "
                         + "fecha_bloqueo = IF(intentos_fallidos >= ?, DATE_ADD(NOW(), INTERVAL ? MINUTE), NULL)";

        String sqlSelect = "SELECT intentos_fallidos FROM control_intentos_login WHERE identificador = ? LIMIT 1";

        try (Connection conn = ConexionBD.getConexion()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlUpsert)) {
                ps.setString(1, idNorm);
                ps.setString(2, ipSegura);
                ps.setInt(3, MAX_INTENTOS_FALLIDOS);
                ps.setInt(4, MINUTOS_BLOQUEO);
                ps.executeUpdate();
            }
            try (PreparedStatement psSel = conn.prepareStatement(sqlSelect)) {
                psSel.setString(1, idNorm);
                try (ResultSet rs = psSel.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt("intentos_fallidos");
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 1;
    }

    /**
     * Limpia el historial de intentos fallidos tras un inicio de sesión exitoso
     * o cuando el bloqueo temporal expira.
     */
    public void limpiarIntentos(String identificador) {
        if (identificador == null || identificador.trim().isEmpty()) {
            return;
        }
        String sql = "DELETE FROM control_intentos_login WHERE identificador = ?";
        try (Connection conn = ConexionBD.getConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, identificador.trim().toLowerCase());
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
