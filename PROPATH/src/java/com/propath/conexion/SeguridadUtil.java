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
}
