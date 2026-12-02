package com.propath.controlador;

import com.propath.dao.EstudianteDAO;
import com.propath.dao.HistorialActividadDAO;
import com.propath.dao.OfertaFavoritaDAO;
import com.propath.dao.OfertaPracticaDAO;
import com.propath.dao.ReporteOfertaDAO;
import com.propath.modelo.Estudiante;
import com.propath.modelo.OfertaPractica;
import com.propath.modelo.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * Controlador AJAX para las mejoras del portal Estudiante:
 * - Mejora 7: Ofertas favoritas (toggleFavorito)
 * - Mejora 10: Reportar ofertas sospechosas (reportarOferta)
 */
@WebServlet(name = "MejorasEstudianteServlet", urlPatterns = { "/estudiante/mejoras" })
public class MejorasEstudianteServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final transient OfertaPracticaDAO ofertaDAO = new OfertaPracticaDAO();
    private final transient OfertaFavoritaDAO favoritaDAO = new OfertaFavoritaDAO();
    private final transient ReporteOfertaDAO reporteDAO = new ReporteOfertaDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        Usuario usuario = (session != null && session.getAttribute("usuarioLogueado") instanceof Usuario)
                ? (Usuario) session.getAttribute("usuarioLogueado")
                : null;

        if (usuario == null || !"ESTUDIANTE".equalsIgnoreCase(usuario.getRol())) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"exito\":false,\"mensaje\":\"Acceso reservado para estudiantes autenticados.\"}");
            return;
        }

        Estudiante est = estudianteDAO.obtenerPorUsuarioId(usuario.getId());
        if (est == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"exito\":false,\"mensaje\":\"Perfil de estudiante no encontrado.\"}");
            return;
        }

        String accion = request.getParameter("accion");
        int idOferta = 0;
        try {
            idOferta = Integer.parseInt(request.getParameter("idOferta"));
        } catch (Exception ignored) {
        }

        if (idOferta <= 0) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"exito\":false,\"mensaje\":\"Identificador de oferta inválido.\"}");
            return;
        }

        OfertaPractica oferta = ofertaDAO.obtenerPorId(idOferta);
        if (oferta == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            out.print("{\"exito\":false,\"mensaje\":\"La oferta seleccionada no existe.\"}");
            return;
        }

        String ip = request.getRemoteAddr();

        if ("toggleFavorito".equalsIgnoreCase(accion)) {
            boolean esFavorita = favoritaDAO.toggleFavorito(est.getId(), idOferta);
            int totalFavoritas = favoritaDAO.contarFavoritas(est.getId());
            HistorialActividadDAO.registrar(
                    usuario.getId(),
                    "ESTUDIANTE",
                    "FAVORITOS",
                    esFavorita ? "GUARDAR_FAVORITO" : "QUITAR_FAVORITO",
                    (esFavorita ? "Guardó en favoritas" : "Quitó de favoritas") + " la oferta #" + idOferta + ": " + oferta.getTitulo(),
                    ip);
            out.print("{\"exito\":true,\"esFavorita\":" + esFavorita + ",\"totalFavoritas\":" + totalFavoritas
                    + ",\"mensaje\":\"" + (esFavorita ? "Oferta guardada en tus favoritas." : "Oferta quitada de tus favoritas.") + "\"}");
            return;
        }

        if ("reportarOferta".equalsIgnoreCase(accion)) {
            String motivo = request.getParameter("motivo");
            String descripcion = request.getParameter("descripcion");
            if (motivo == null || motivo.trim().isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"exito\":false,\"mensaje\":\"Debes seleccionar un motivo para el reporte.\"}");
                return;
            }
            if (descripcion == null || descripcion.trim().length() < 10) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"exito\":false,\"mensaje\":\"Describe brevemente el problema (mínimo 10 caracteres).\"}");
                return;
            }

            int res = reporteDAO.crearReporte(idOferta, est.getId(), motivo.trim(), descripcion.trim());
            if (res == -2) {
                out.print("{\"exito\":false,\"yaReporto\":true,\"mensaje\":\"Ya enviaste un reporte previamente para esta oferta.\"}");
            } else if (res > 0) {
                HistorialActividadDAO.registrar(
                        usuario.getId(),
                        "ESTUDIANTE",
                        "REPORTES",
                        "REPORTAR_OFERTA",
                        "Reportó la oferta #" + idOferta + " (" + oferta.getTitulo() + ") por motivo: " + motivo.trim(),
                        ip);
                out.print("{\"exito\":true,\"idReporte\":" + res
                        + ",\"mensaje\":\"Reporte enviado correctamente. El equipo de administración revisará la oferta.\"}");
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.print("{\"exito\":false,\"mensaje\":\"No se pudo registrar el reporte. Intenta nuevamente.\"}");
            }
            return;
        }

        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        out.print("{\"exito\":false,\"mensaje\":\"Acción no reconocida.\"}");
    }
}
