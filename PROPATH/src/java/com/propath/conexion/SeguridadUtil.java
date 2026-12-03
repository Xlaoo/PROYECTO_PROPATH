package com.propath.conexion;

import org.mindrot.jbcrypt.BCrypt;

public final class SeguridadUtil {

    private SeguridadUtil() {
    }

    public static String encriptarPassword(String passwordPlana) {
        if (passwordPlana == null || passwordPlana.isEmpty()) {
            return null;
        }
        return BCrypt.hashpw(passwordPlana, BCrypt.gensalt(10));
    }

    public static String encriptar(String passwordPlana) {
        return encriptarPassword(passwordPlana);
    }

    public static boolean verificarPassword(String passwordPlana, String passwordHasheada) {
        if (passwordPlana == null || passwordHasheada == null || passwordHasheada.isEmpty()) {
            return false;
        }
        try {
            return BCrypt.checkpw(passwordPlana, passwordHasheada);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    /**
     * Escapa caracteres especiales de HTML de forma segura contra inyecciones XSS.
     * Maneja valores nulos retornando cadena vacía y reemplaza los caracteres peligrosos.
     *
     * @param texto Cadena de entrada a sanitizar.
     * @return Cadena segura para su inserción en atributos o contenido HTML.
     */
    public static String escaparHtml(String texto) {
        if (texto == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(texto.length() + 16);
        for (int i = 0; i < texto.length(); i++) {
            char c = texto.charAt(i);
            switch (c) {
                case '&':
                    sb.append("&amp;");
                    break;
                case '<':
                    sb.append("&lt;");
                    break;
                case '>':
                    sb.append("&gt;");
                    break;
                case '"':
                    sb.append("&quot;");
                    break;
                case '\'':
                    sb.append("&#39;");
                    break;
                default:
                    sb.append(c);
                    break;
            }
        }
        return sb.toString();
    }

    /**
     * Valida celular peruano: exactamente 9 dígitos numéricos comenzando en 9.
     */
    public static boolean esCelularValido(String celular) {
        return celular != null && celular.trim().matches("^9[0-9]{8}$");
    }

    /**
     * Valida RUC peruano: exactamente 11 dígitos numéricos.
     */
    public static boolean esRucValido(String ruc) {
        return ruc != null && ruc.trim().matches("^[0-9]{11}$");
    }

    /**
     * Valida contraseña nueva: mínimo 8 caracteres, al menos 1 letra, 1 número y 1 carácter especial.
     */
    public static boolean esContrasenaSegura(String password) {
        if (password == null || password.length() < 8) {
            return false;
        }
        boolean tieneLetra = false;
        boolean tieneNumero = false;
        boolean tieneEspecial = false;
        for (int i = 0; i < password.length(); i++) {
            char c = password.charAt(i);
            if (Character.isWhitespace(c)) {
                return false;
            }
            if (Character.isLetter(c)) {
                tieneLetra = true;
            } else if (Character.isDigit(c)) {
                tieneNumero = true;
            } else {
                tieneEspecial = true;
            }
        }
        return tieneLetra && tieneNumero && tieneEspecial;
    }

    /**
     * Obtiene la IP real de origen desde la conexión TCP (no confía en headers manipulables por el cliente).
     */
    public static String obtenerIpCliente(jakarta.servlet.http.HttpServletRequest request) {
        if (request == null || request.getRemoteAddr() == null || request.getRemoteAddr().trim().isEmpty()) {
            return "127.0.0.1";
        }
        String ip = request.getRemoteAddr().trim();
        return ip.length() > 45 ? ip.substring(0, 45) : ip;
    }

    /**
     * Valida DNI peruano: exactamente 8 dígitos numéricos (RNF-11).
     */
    public static boolean esDniValido(String dni) {
        return dni != null && dni.trim().matches("^[0-9]{8}$");
    }

    /**
     * Valida formato estándar de correo electrónico (RNF-11).
     */
    public static boolean esCorreoValido(String correo) {
        return correo != null && correo.trim().matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    }

    /**
     * Valida que las vacantes sean estrictamente mayores a cero (RN-08 / RNF-11).
     */
    public static boolean esVacantesValido(int vacantes) {
        return vacantes > 0 && vacantes <= 500;
    }

    /**
     * Valida la matriz de transiciones permitidas para estados de postulación (RN-17).
     * Estados terminales: NO_SELECCIONADO y RETIRADO no pueden volver a etapas activas.
     */
    public static boolean esTransicionPostulacionValida(String estadoActual, String nuevoEstado) {
        if (nuevoEstado == null || nuevoEstado.trim().isEmpty()) {
            return false;
        }
        String next = nuevoEstado.trim().toUpperCase();
        if (estadoActual == null || estadoActual.trim().isEmpty()) {
            return "POSTULADO".equals(next) || "EN_REVISION".equals(next)
                    || "SELECCIONADO".equals(next) || "NO_SELECCIONADO".equals(next)
                    || "RETIRADO".equals(next);
        }
        String curr = estadoActual.trim().toUpperCase();
        if (curr.equals(next)) {
            return true;
        }
        switch (curr) {
            case "POSTULADO":
                return "EN_REVISION".equals(next) || "SELECCIONADO".equals(next)
                        || "NO_SELECCIONADO".equals(next) || "RETIRADO".equals(next);
            case "EN_REVISION":
                return "SELECCIONADO".equals(next) || "NO_SELECCIONADO".equals(next)
                        || "RETIRADO".equals(next);
            case "SELECCIONADO":
                return "NO_SELECCIONADO".equals(next) || "RETIRADO".equals(next);
            case "NO_SELECCIONADO":
            case "RETIRADO":
                return false;
            default:
                return false;
        }
    }

    /**
     * Valida las transiciones permitidas para estados de ofertas de prácticas (RN-17).
     */
    public static boolean esTransicionOfertaValida(String estadoActual, String nuevoEstado) {
        if (nuevoEstado == null || nuevoEstado.trim().isEmpty()) {
            return false;
        }
        String next = nuevoEstado.trim().toUpperCase();
        if (!("PENDIENTE".equals(next) || "ACTIVA".equals(next) || "RECHAZADA".equals(next)
                || "CERRADA".equals(next) || "INACTIVA".equals(next))) {
            return false;
        }
        if (estadoActual == null || estadoActual.trim().isEmpty()) {
            return true;
        }
        String curr = estadoActual.trim().toUpperCase();
        if (curr.equals(next)) {
            return true;
        }
        switch (curr) {
            case "PENDIENTE":
                return "ACTIVA".equals(next) || "RECHAZADA".equals(next) || "INACTIVA".equals(next);
            case "ACTIVA":
                return "CERRADA".equals(next) || "INACTIVA".equals(next);
            case "CERRADA":
                return "ACTIVA".equals(next) || "INACTIVA".equals(next);
            case "INACTIVA":
                return "ACTIVA".equals(next);
            case "RECHAZADA":
                return "PENDIENTE".equals(next) || "ACTIVA".equals(next) || "INACTIVA".equals(next);
            default:
                return false;
        }
    }

    /**
     * Valida las transiciones permitidas para estados de empresa (RN-17).
     */
    public static boolean esTransicionEmpresaValida(String estadoActual, String nuevoEstado) {
        if (nuevoEstado == null || nuevoEstado.trim().isEmpty()) {
            return false;
        }
        String next = nuevoEstado.trim().toUpperCase();
        return "PENDIENTE".equals(next) || "APROBADA".equals(next)
                || "RECHAZADA".equals(next) || "SUSPENDIDA".equals(next);
    }
}
