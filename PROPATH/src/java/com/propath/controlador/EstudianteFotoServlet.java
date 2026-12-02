package com.propath.controlador;

import com.propath.dao.DocumentoEstudianteDAO;
import com.propath.dao.EmpresaDAO;
import com.propath.dao.EstudianteDAO;
import com.propath.dao.PostulacionDAO;
import com.propath.modelo.Empresa;
import com.propath.modelo.Estudiante;
import com.propath.modelo.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet(name = "EstudianteFotoServlet", urlPatterns = { "/estudiante/foto", "/foto-perfil" })
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,       // 1 MB
    maxFileSize = 5 * 1024 * 1024,          // 5 MB
    maxRequestSize = 6 * 1024 * 1024        // 6 MB
)
public class EstudianteFotoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final transient DocumentoEstudianteDAO docDAO = new DocumentoEstudianteDAO();
    private final transient EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final transient PostulacionDAO postulacionDAO = new PostulacionDAO();
    private final transient EmpresaDAO empresaDAO = new EmpresaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Control de acceso: requiere sesión válida en el sistema (Estudiante, Empresa o Admin)
        HttpSession session = request.getSession(false);
        Usuario usuario = null;
        if (session != null) {
            usuario = (Usuario) session.getAttribute("usuarioLogueado");
            if (usuario == null) {
                usuario = (Usuario) session.getAttribute("usuario");
            }
        }
        if (usuario == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String idEstParam = request.getParameter("id");
        int idEstudiante = 0;
        try {
            if (idEstParam != null) {
                idEstudiante = Integer.parseInt(idEstParam.trim());
            }
        } catch (NumberFormatException ignored) {}

        if (idEstudiante <= 0) {
            // Si no se pasó id, ver si es el propio estudiante logueado
            if (usuario.getIdEstudiante() != null && usuario.getIdEstudiante() > 0) {
                idEstudiante = usuario.getIdEstudiante();
            } else {
                Estudiante eLog = estudianteDAO.obtenerPorCorreo(usuario.getCorreo());
                if (eLog != null) {
                    idEstudiante = eLog.getId();
                }
            }
        }

        if (idEstudiante <= 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID de estudiante no especificado.");
            return;
        }

        // SEGURIDAD POR ROLES PARA VISUALIZACIÓN DE FOTOGRAFÍA:
        // 1. ADMIN: Puede ver cualquier fotografía del sistema.
        // 2. ESTUDIANTE: Puede ver su propia fotografía.
        // 3. EMPRESA: Solo puede ver la fotografía de estudiantes que tienen postulaciones a sus ofertas
        //    (sin importar si está POSTULADO, EN_REVISION o SELECCIONADO).
        String rol = usuario.getRol();
        boolean autorizado = false;

        if ("ADMIN".equalsIgnoreCase(rol)) {
            autorizado = true;
        } else if ("ESTUDIANTE".equalsIgnoreCase(rol)) {
            Integer estSesionId = usuario.getIdEstudiante();
            if (estSesionId == null || estSesionId <= 0) {
                Estudiante eSesion = estudianteDAO.obtenerPorCorreo(usuario.getCorreo());
                if (eSesion != null) {
                    estSesionId = eSesion.getId();
                    usuario.setIdEstudiante(estSesionId);
                }
            }
            if (estSesionId != null && estSesionId == idEstudiante) {
                autorizado = true;
            }
        } else if ("EMPRESA".equalsIgnoreCase(rol)) {
            Empresa emp = empresaDAO.obtenerPorUsuarioId(usuario.getId());
            if (emp != null) {
                // Verificar si el estudiante está postulado a alguna oferta de esta empresa
                autorizado = postulacionDAO.empresaTienePostulante(emp.getId(), idEstudiante);
            }
        }

        if (!autorizado) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "No tienes autorización para ver la fotografía de este estudiante.");
            return;
        }

        Estudiante est = estudianteDAO.obtenerPorId(idEstudiante);
        if (est == null || est.getFotoPerfil() == null || est.getFotoPerfil().trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "El estudiante no tiene foto de perfil.");
            return;
        }

        byte[] bytes = docDAO.obtenerBytesFotoPerfil(est.getFotoPerfil().trim());
        if (bytes == null || bytes.length == 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Archivo de foto no encontrado en almacenamiento.");
            return;
        }

        String fotoNombre = est.getFotoPerfil().trim().toLowerCase();
        boolean esJpg = fotoNombre.endsWith(".jpg") || fotoNombre.endsWith(".jpeg")
                || (bytes.length >= 3 && (bytes[0] & 0xFF) == 0xFF && (bytes[1] & 0xFF) == 0xD8 && (bytes[2] & 0xFF) == 0xFF);
        response.setContentType(esJpg ? "image/jpeg" : "image/png");
        response.setContentLength(bytes.length);
        // Deshabilitar caché para que las actualizaciones se reflejen inmediatamente en todos los paneles
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
        response.getOutputStream().write(bytes);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("usuarioLogueado") instanceof Usuario)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");

        // REGLA ESTRICTA DE PERMISOS:
        // Solamente el rol ESTUDIANTE puede subir, cambiar o eliminar su fotografía de perfil.
        // Ni la EMPRESA ni el ADMIN pueden modificar la foto del estudiante.
        if (!"ESTUDIANTE".equalsIgnoreCase(usuario.getRol())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "No tienes permisos para modificar fotografías de estudiantes.");
            return;
        }

        Integer idEstudiante = usuario.getIdEstudiante();
        if (idEstudiante == null || idEstudiante <= 0) {
            Estudiante estLog = estudianteDAO.obtenerPorCorreo(usuario.getCorreo());
            if (estLog != null) {
                idEstudiante = estLog.getId();
                usuario.setIdEstudiante(idEstudiante);
            }
        }

        if (idEstudiante == null || idEstudiante <= 0) {
            response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?error=" +
                    URLEncoder.encode("Perfil de estudiante no identificado.", StandardCharsets.UTF_8));
            return;
        }

        String accion = request.getParameter("accion");

        if ("subirFoto".equalsIgnoreCase(accion)) {
            Part filePart = null;
            try {
                filePart = request.getPart("archivoFotoPng");
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?error=" +
                        URLEncoder.encode("Error al procesar la imagen: " + e.getMessage(), StandardCharsets.UTF_8));
                return;
            }

            if (filePart == null || filePart.getSize() == 0) {
                response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?error=" +
                        URLEncoder.encode("Debes seleccionar una fotografía en formato PNG o JPG.", StandardCharsets.UTF_8));
                return;
            }

            byte[] bytes;
            try (InputStream is = filePart.getInputStream()) {
                bytes = is.readAllBytes();
            }

            String error = docDAO.guardarFotoPerfil(idEstudiante, bytes);
            if (error == null) {
                response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?exito=foto_guardada");
            } else {
                response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?error=" +
                        URLEncoder.encode(error, StandardCharsets.UTF_8));
            }
            return;

        } else if ("eliminarFoto".equalsIgnoreCase(accion)) {
            boolean ok = docDAO.eliminarFotoPerfil(idEstudiante);
            if (ok) {
                response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?exito=foto_eliminada");
            } else {
                response.sendRedirect(request.getContextPath() + "/estudiante/dashboard.jsp?error=" +
                        URLEncoder.encode("No se pudo eliminar la fotografía de perfil.", StandardCharsets.UTF_8));
            }
            return;
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Acción no reconocida.");
        }
    }
}
