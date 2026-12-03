package com.propath.filtro;

import com.propath.modelo.Usuario;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter(filterName = "EstudianteAuthFilter", urlPatterns = { "/estudiante/*" })
public class EstudianteAuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        // Cabeceras estrictas anti-caché
        httpResponse.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        httpResponse.setHeader("Pragma", "no-cache");
        httpResponse.setDateHeader("Expires", 0);

        HttpSession session = httpRequest.getSession(false);
        boolean autorizado = false;

        if (session != null) {
            boolean es2FaPendiente = session.getAttribute("AUTH_2FA_PENDIENTE_USUARIO") != null;

            if (!es2FaPendiente) {
                Object obj = session.getAttribute("usuarioLogueado");
                if (obj instanceof Usuario) {
                    Usuario usuario = (Usuario) obj;
                    String rol = usuario.getRol();
                    String estado = usuario.getEstado();

                    if ("ESTUDIANTE".equalsIgnoreCase(rol) || "ADMIN".equalsIgnoreCase(rol)) {
                        com.propath.dao.UsuarioDAO usuarioDAO = new com.propath.dao.UsuarioDAO();
                        String estadoActual = usuarioDAO.obtenerEstadoPorId(usuario.getId());
                        if ("ACTIVO".equalsIgnoreCase(estadoActual) || "INACTIVO".equalsIgnoreCase(estadoActual)) {
                            usuario.setEstado(estadoActual);
                            autorizado = true;
                            boolean inactiva = "INACTIVO".equalsIgnoreCase(estadoActual);
                            if (inactiva) {
                                session.setAttribute("cuentaInactiva", Boolean.TRUE);
                                httpRequest.setAttribute("cuentaInactiva", Boolean.TRUE);
                                String uri = httpRequest.getRequestURI();
                                String ctx = httpRequest.getContextPath();
                                String relUri = (uri != null && uri.startsWith(ctx)) ? uri.substring(ctx.length()) : uri;
                                String accion = httpRequest.getParameter("accion");
                                boolean esRutaPermitida = "/estudiante/dashboard.jsp".equals(relUri)
                                        || "/estudiante/dashboard".equals(relUri)
                                        || (("/estudiante/postular".equals(relUri) || "/PostularServlet".equals(relUri))
                                            && "activarCuenta".equalsIgnoreCase(accion)
                                            && "POST".equalsIgnoreCase(httpRequest.getMethod()));
                                if (!esRutaPermitida) {
                                    boolean esAjax = "XMLHttpRequest".equalsIgnoreCase(httpRequest.getHeader("X-Requested-With"))
                                            || (relUri != null && (relUri.contains("/chat") || relUri.contains("/mejoras")));
                                    if (esAjax) {
                                        httpResponse.setStatus(HttpServletResponse.SC_FORBIDDEN);
                                        httpResponse.setContentType("application/json;charset=UTF-8");
                                        httpResponse.getWriter().write("{\"exito\":false,\"cuentaInactiva\":true,\"mensaje\":\"Cuenta inactiva. Activa tu cuenta desde tu perfil para usar esta función.\"}");
                                        return;
                                    }
                                    httpResponse.sendRedirect(ctx + "/estudiante/dashboard.jsp?tab=perfil&error=cuenta_inactiva");
                                    return;
                                }
                            } else {
                                session.removeAttribute("cuentaInactiva");
                            }
                        } else {
                            try {
                                session.invalidate();
                            } catch (Exception ignored) {
                            }
                        }
                    }
                }
            }
        }

        if (autorizado) {
            chain.doFilter(request, response);
        } else {
            String uri = httpRequest.getRequestURI();
            boolean esAjax = "XMLHttpRequest".equalsIgnoreCase(httpRequest.getHeader("X-Requested-With"))
                    || (uri != null && uri.contains("/estudiante/chat"));
            if (esAjax) {
                httpResponse.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                httpResponse.setContentType("application/json;charset=UTF-8");
                httpResponse.getWriter().write("{\"exito\":false,\"sesionExpirada\":true,\"mensaje\":\"Sesión no válida o cuenta inactiva.\"}");
                return;
            }
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login.jsp?error=no_autorizado");
        }
    }
}
