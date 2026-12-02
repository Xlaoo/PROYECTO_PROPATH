package com.propath.filtro;

import com.propath.modelo.Usuario;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;
import java.util.HashSet;
import java.util.Set;

/**
 * Filtro global de protección contra Cross-Site Request Forgery (CSRF).
 * - Sincroniza un token criptográfico único por sesión autenticada en la cookie PROPATH_CSRF.
 * - Valida que las peticiones POST a endpoints autenticados incluyan el token en el header
 *   X-CSRF-Token o en el parámetro csrfToken.
 */
@WebFilter(filterName = "CsrfFilter", urlPatterns = { "/*" })
public class CsrfFilter implements Filter {

    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Set<String> RUTAS_PROTEGIDAS_POST = new HashSet<>(Arrays.asList(
            "/admin/accion",
            "/AdminAccionServlet",
            "/chat",
            "/empresa/chat",
            "/estudiante/chat",
            "/admin/chat",
            "/estudiante/mejoras",
            "/empresa/entrevista",
            "/EntrevistaServlet",
            "/empresa/oferta",
            "/OfertaEmpresaServlet",
            "/estudiante/postular",
            "/PostularServlet",
            "/estudiante/documentos",
            "/EstudianteDocumentoServlet",
            "/estudiante/foto",
            "/foto-perfil"
    ));

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        if (!(request instanceof HttpServletRequest) || !(response instanceof HttpServletResponse)) {
            chain.doFilter(request, response);
            return;
        }

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        boolean autenticado = session != null && session.getAttribute("usuarioLogueado") instanceof Usuario;

        String tokenSesion = null;
        if (autenticado) {
            tokenSesion = (String) session.getAttribute("csrfToken");
            if (tokenSesion == null || tokenSesion.isBlank()) {
                byte[] bytes = new byte[24];
                RANDOM.nextBytes(bytes);
                tokenSesion = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
                session.setAttribute("csrfToken", tokenSesion);
            }
            asegurarCookieCsrf(req, res, tokenSesion);
        }

        if (autenticado && "POST".equalsIgnoreCase(req.getMethod())) {
            String servletPath = req.getServletPath();
            if (servletPath != null && RUTAS_PROTEGIDAS_POST.contains(servletPath)) {
                String tokenRecibido = extraerTokenRecibido(req);
                if (!coincidenTokens(tokenSesion, tokenRecibido)) {
                    boolean esAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"))
                            || servletPath.contains("/accion")
                            || servletPath.contains("/chat")
                            || servletPath.contains("/mejoras");
                    res.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    if (esAjax) {
                        res.setContentType("application/json;charset=UTF-8");
                        res.getWriter().write("{\"exito\":false,\"csrfInvalido\":true,\"mensaje\":\"Token de seguridad CSRF inválido o ausente. Recarga la página e intenta nuevamente.\"}");
                    } else {
                        res.setContentType("text/plain;charset=UTF-8");
                        res.getWriter().write("Solicitud rechazada por seguridad (token CSRF inválido). Recarga la página e intenta nuevamente.");
                    }
                    return;
                }
            }
        }

        chain.doFilter(request, response);
    }

    private String extraerTokenRecibido(HttpServletRequest req) {
        String header = req.getHeader("X-CSRF-Token");
        if (header != null && !header.isBlank()) {
            return header.trim();
        }
        String ct = req.getContentType();
        boolean esMultipart = ct != null && ct.toLowerCase().startsWith("multipart/");
        if (esMultipart) {
            // En multipart leer de queryString para no consumir el body antes del servlet
            String qs = req.getQueryString();
            if (qs != null) {
                for (String pair : qs.split("&")) {
                    int eq = pair.indexOf('=');
                    if (eq > 0 && "csrfToken".equals(pair.substring(0, eq))) {
                        return java.net.URLDecoder.decode(pair.substring(eq + 1), StandardCharsets.UTF_8).trim();
                    }
                }
            }
            return null;
        }
        String param = req.getParameter("csrfToken");
        return param != null ? param.trim() : null;
    }

    private boolean coincidenTokens(String esperado, String recibido) {
        if (esperado == null || recibido == null || esperado.isEmpty() || recibido.isEmpty()) {
            return false;
        }
        return MessageDigest.isEqual(
                esperado.getBytes(StandardCharsets.UTF_8),
                recibido.getBytes(StandardCharsets.UTF_8));
    }

    private void asegurarCookieCsrf(HttpServletRequest req, HttpServletResponse res, String token) {
        Cookie[] cookies = req.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if ("PROPATH_CSRF".equals(c.getName()) && token.equals(c.getValue())) {
                    return;
                }
            }
        }
        String ctx = req.getContextPath();
        String path = (ctx != null && !ctx.isEmpty()) ? ctx : "/";
        Cookie cookie = new Cookie("PROPATH_CSRF", token);
        cookie.setPath(path);
        cookie.setHttpOnly(false); // Accesible para csrf-protection.js en el mismo origen
        cookie.setAttribute("SameSite", "Lax");
        res.addCookie(cookie);
    }
}
