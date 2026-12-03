package com.propath.controlador;

import com.propath.dao.AdminDAO;
import com.propath.dao.EmpresaDAO;
import com.propath.dao.EntrevistaDAO;
import com.propath.dao.EstudianteDAO;
import com.propath.dao.OfertaPracticaDAO;
import com.propath.dao.PostulacionDAO;
import com.propath.dao.UsuarioDAO;
import com.propath.dao.CatalogoDAO;
import com.propath.modelo.Administrador;
import com.propath.modelo.Empresa;
import com.propath.modelo.Estudiante;
import com.propath.modelo.OfertaPractica;
import com.propath.modelo.Postulacion;
import com.propath.modelo.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "AdminAccionServlet", urlPatterns = { "/admin/accion", "/AdminAccionServlet" })
public class AdminAccionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuarioLogueado") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"exito\":false,\"mensaje\":\"No autorizado.\"}");
            return;
        }

        Usuario usuarioLogueado = (Usuario) session.getAttribute("usuarioLogueado");
        if (!"ADMIN".equalsIgnoreCase(usuarioLogueado.getRol())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"exito\":false,\"mensaje\":\"Permisos insuficientes.\"}");
            return;
        }

        String accion = request.getParameter("accion");
        if ("obtenerAdministrador".equalsIgnoreCase(accion)) {
            if (!usuarioLogueado.esAdminPrincipal()) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write(
                        "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"Acceso restringido al Administrador Principal.\"}");
                return;
            }
            int idAdmin = 0;
            try {
                idAdmin = Integer.parseInt(request.getParameter("id"));
            } catch (Exception ignored) {
            }

            AdminDAO adminDAO = new AdminDAO();
            Administrador a = adminDAO.obtenerAdministradorPorId(idAdmin);
            if (a == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Administrador no encontrado.\"}");
                return;
            }

            String nom = a.getNombre() != null ? a.getNombre().replace("\"", "\\\"") : "";
            String ape = a.getApellidos() != null ? a.getApellidos().replace("\"", "\\\"") : "";
            String nomComp = a.getNombreCompleto() != null ? a.getNombreCompleto().replace("\"", "\\\"") : "";
            String cor = a.getCorreo() != null ? a.getCorreo().replace("\"", "\\\"") : "";
            String crg = a.getCargo() != null ? a.getCargo().replace("\"", "\\\"") : "";
            String est = a.getEstado() != null ? a.getEstado().replace("\"", "\\\"") : "";
            String fec = a.getFechaRegistro() != null ? a.getFechaRegistro().replace("\"", "\\\"") : "";

            StringBuilder sb = new StringBuilder("{");
            sb.append("\"exito\":true,");
            sb.append("\"id\":").append(a.getId()).append(",");
            sb.append("\"idUsuario\":").append(a.getIdUsuario()).append(",");
            sb.append("\"nombre\":\"").append(nom).append("\",");
            sb.append("\"apellidos\":\"").append(ape).append("\",");
            sb.append("\"nombreCompleto\":\"").append(nomComp).append("\",");
            sb.append("\"correo\":\"").append(cor).append("\",");
            sb.append("\"cargo\":\"").append(crg).append("\",");
            sb.append("\"estado\":\"").append(est).append("\",");
            sb.append("\"fechaRegistro\":\"").append(fec).append("\"");
            sb.append("}");
            response.getWriter().write(sb.toString());
            return;
        }

        if ("obtenerPostulacion".equalsIgnoreCase(accion)) {
            int idPostulacion = 0;
            try {
                idPostulacion = Integer.parseInt(request.getParameter("id"));
            } catch (Exception ignored) {
            }

            PostulacionDAO postulacionDAO = new PostulacionDAO();
            com.propath.modelo.Postulacion p = postulacionDAO.obtenerPorId(idPostulacion);
            if (p == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Postulación no encontrada.\"}");
                return;
            }

            java.util.List<com.propath.modelo.RespuestaPostulacion> respuestas = postulacionDAO
                    .obtenerRespuestas(idPostulacion);
            StringBuilder sb = new StringBuilder("{");
            sb.append("\"exito\":true,");
            sb.append("\"id\":").append(p.getId()).append(",");
            sb.append("\"estudiante\":\"")
                    .append(p.getEstudiante() != null ? p.getEstudiante().replace("\"", "\\\"") : "").append("\",");
            sb.append("\"oferta\":\"").append(p.getOferta() != null ? p.getOferta().replace("\"", "\\\"") : "")
                    .append("\",");
            sb.append("\"empresa\":\"").append(p.getEmpresa() != null ? p.getEmpresa().replace("\"", "\\\"") : "")
                    .append("\",");
            sb.append("\"fecha\":\"").append(p.getFechaPostulacion() != null ? p.getFechaPostulacion() : "")
                    .append("\",");
            sb.append("\"estado\":\"").append(p.getEstado() != null ? p.getEstado() : "").append("\",");
            sb.append("\"respuestas\":[");
            for (int i = 0; i < respuestas.size(); i++) {
                if (i > 0)
                    sb.append(",");
                com.propath.modelo.RespuestaPostulacion r = respuestas.get(i);
                String preg = r.getPregunta() != null ? r.getPregunta().replace("\"", "\\\"") : "";
                String resp = r.getRespuesta() != null ? r.getRespuesta().replace("\"", "\\\"") : "";
                sb.append("{\"numeroPregunta\":").append(r.getNumeroPregunta())
                        .append(",\"pregunta\":\"").append(preg).append("\"")
                        .append(",\"respuesta\":\"").append(resp).append("\"}");
            }
            sb.append("]}");
            response.getWriter().write(sb.toString());
            return;
        }

        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        response.getWriter().write("{\"exito\":false,\"mensaje\":\"Acción no reconocida.\"}");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuarioLogueado") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"exito\":false,\"mensaje\":\"Sesión no válida o expirada.\"}");
            return;
        }

        Usuario usuarioLogueado = (Usuario) session.getAttribute("usuarioLogueado");
        if (!"ADMIN".equalsIgnoreCase(usuarioLogueado.getRol())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"exito\":false,\"mensaje\":\"Permisos insuficientes.\"}");
            return;
        }

        String accion = request.getParameter("accion");
        String idStr = request.getParameter("id");
        String estado = request.getParameter("estado");
        String recurso = request.getParameter("recurso");

        int id = 0;
        try {
            if (idStr != null)
                id = Integer.parseInt(idStr);
        } catch (NumberFormatException ignored) {
        }

        UsuarioDAO usuarioDAO = new UsuarioDAO();
        AdminDAO adminDAO = new AdminDAO();
        EmpresaDAO empresaDAO = new EmpresaDAO();
        EstudianteDAO estudianteDAO = new EstudianteDAO();
        OfertaPracticaDAO ofertaDAO = new OfertaPracticaDAO();
        PostulacionDAO postulacionDAO = new PostulacionDAO();
        EntrevistaDAO entrevistaDAO = new EntrevistaDAO();

        boolean ok = false;
        String mensaje = null;
        boolean esProhibido = false;

        if ("crearAdministrador".equalsIgnoreCase(accion)) {
            if (!usuarioLogueado.esAdminPrincipal()) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"Acceso restringido al Administrador Principal.\"}");
                return;
            }

            String nombre = request.getParameter("nombre");
            String apellidos = request.getParameter("apellidos");
            String correo = request.getParameter("correo");
            String cargo = request.getParameter("cargo");
            String contrasena = request.getParameter("contrasena");
            String confirmarContrasena = request.getParameter("confirmarContrasena");

            if (correo != null) {
                correo = correo.trim().toLowerCase(java.util.Locale.ROOT);
            }

            if (nombre == null || nombre.trim().isEmpty() ||
                apellidos == null || apellidos.trim().isEmpty() ||
                correo == null || correo.trim().isEmpty() ||
                cargo == null || cargo.trim().isEmpty() ||
                contrasena == null || contrasena.trim().isEmpty()) {

                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Por favor completa todos los campos obligatorios.\"}");
                return;
            }

            if (!correo.matches("^[\\w-\\.]+@([\\w-]+\\.)+[\\w-]{2,4}$")) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"El formato del correo electrónico no es válido.\"}");
                return;
            }

            if (usuarioDAO.obtenerPorCorreo(correo) != null) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"El correo electrónico ya se encuentra registrado en el sistema.\"}");
                return;
            }

            if (!com.propath.conexion.SeguridadUtil.esContrasenaSegura(contrasena)) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"La contraseña inicial debe tener mínimo 8 caracteres, al menos una letra, un número y un carácter especial.\"}");
                return;
            }

            if (confirmarContrasena != null && !confirmarContrasena.trim().isEmpty() && !contrasena.equals(confirmarContrasena.trim())) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"La contraseña inicial y su confirmación no coinciden.\"}");
                return;
            }

            if (com.propath.servicio.ServicioCorreo.isConfigurado()) {
                String codigoVerif = request.getParameter("codigoVerificacion");
                if (codigoVerif == null || codigoVerif.trim().isEmpty()) {
                    var resSol = com.propath.servicio.DesafioSeguridadServicio.solicitarODesafiar(
                            correo,
                            com.propath.servicio.DesafioSeguridadServicio.PropositoDesafio.REGISTRO,
                            null,
                            nombre.trim(),
                            com.propath.conexion.SeguridadUtil.obtenerIpCliente(request));
                    if (!resSol.isExito()) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write("{\"exito\":false,\"mensaje\":\"" + com.propath.conexion.SeguridadUtil.escaparHtml(resSol.getMensaje()) + "\"}");
                        return;
                    }
                    try {
                        com.propath.servicio.ServicioCorreo.enviarCodigoRegistro(correo, nombre.trim(), resSol.getCodigoPlano(), null);
                    } catch (Exception e) {
                        e.printStackTrace();
                        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        response.getWriter().write("{\"exito\":false,\"mensaje\":\"No fue posible enviar el código de verificación al correo. Intenta nuevamente.\"}");
                        return;
                    }
                    response.getWriter().write("{\"exito\":true,\"requiereVerificacion\":true,\"mensaje\":\"Se envió un código de verificación al correo ingresado. Ingrésalo para crear la cuenta.\"}");
                    return;
                } else {
                    var resVal = com.propath.servicio.DesafioSeguridadServicio.verificarCodigo(
                            correo,
                            codigoVerif.trim(),
                            com.propath.servicio.DesafioSeguridadServicio.PropositoDesafio.REGISTRO);
                    if (!resVal.isExito()) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write("{\"exito\":false,\"mensaje\":\"" + com.propath.conexion.SeguridadUtil.escaparHtml(resVal.getMensaje()) + "\"}");
                        return;
                    }
                }
            }

            Administrador nuevoAdmin = new Administrador();
            nuevoAdmin.setCargo(cargo.trim());

            int idGen = adminDAO.registrarAdministradorConUsuario(nuevoAdmin, correo, contrasena, nombre.trim(), apellidos.trim());
            if (idGen > 0) {
                ok = true;
                mensaje = "Administrador registrado exitosamente.";
            } else {
                ok = false;
                mensaje = "Error al registrar el administrador en la base de datos.";
            }
        } else if ("actualizarAdministrador".equalsIgnoreCase(accion) && id > 0) {
            if (!usuarioLogueado.esAdminPrincipal()) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"Acceso restringido al Administrador Principal.\"}");
                return;
            }

            Administrador admEdit = adminDAO.obtenerAdministradorPorId(id);
            if (admEdit == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Administrador no encontrado.\"}");
                return;
            }
            if (admEdit.getIdUsuario() == 60 || (admEdit.getUsuario() != null && admEdit.getUsuario().esAdminPrincipal())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"El administrador principal del sistema está protegido y no puede modificarse mediante esta acción.\"}");
                return;
            }

            String nombre = request.getParameter("nombre");
            String apellidos = request.getParameter("apellidos");
            String cargo = request.getParameter("cargo");

            if (nombre == null || nombre.trim().isEmpty() ||
                apellidos == null || apellidos.trim().isEmpty() ||
                cargo == null || cargo.trim().isEmpty()) {

                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Nombre, apellidos y cargo son campos obligatorios.\"}");
                return;
            }

            ok = adminDAO.actualizarAdministrador(id, nombre.trim(), apellidos.trim(), cargo.trim());
            mensaje = ok ? "Datos del administrador actualizados exitosamente." : "No se pudo actualizar el administrador.";
        } else if ("darBajaAdministrador".equalsIgnoreCase(accion) && id > 0) {
            if (!usuarioLogueado.esAdminPrincipal()) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"Acceso restringido al Administrador Principal.\"}");
                return;
            }

            Administrador admEdit = adminDAO.obtenerAdministradorPorId(id);
            if (admEdit == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Administrador no encontrado.\"}");
                return;
            }
            if (admEdit.getIdUsuario() == 60 || (admEdit.getUsuario() != null && admEdit.getUsuario().esAdminPrincipal())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"El administrador principal del sistema está protegido y no puede modificarse mediante esta acción.\"}");
                return;
            }

            Administrador adm = adminDAO.obtenerAdministradorPorId(id);
            if (adm == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"exito\":false,\"mensaje\":\"Administrador no encontrado.\"}");
                return;
            }

            if (adm.getIdUsuario() == 60 || (adm.getUsuario() != null && adm.getUsuario().esAdminPrincipal())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No está permitido dar de baja al administrador principal del sistema.\"}");
                return;
            }

            if (adm.getIdUsuario() == usuarioLogueado.getId()) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write("{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No puedes dar de baja tu propia cuenta en sesión.\"}");
                return;
            }

            ok = adminDAO.darDeBajaAdministrador(id);
            mensaje = ok ? "Administrador dado de baja exitosamente. La cuenta ha pasado a estado INACTIVO conservando su perfil."
                         : "No se pudo dar de baja al administrador.";
        } else if ("crearUsuario".equalsIgnoreCase(accion)) {
            String nombre = request.getParameter("nombre");
            String apellidos = request.getParameter("apellidos");
            String correo = request.getParameter("correo");
            String contrasena = request.getParameter("contrasena");
            String rol = request.getParameter("rol");

            if (correo == null || correo.trim().isEmpty() || contrasena == null || contrasena.trim().length() < 6) {
                ok = false;
                mensaje = "Debe ingresar un correo válido y una contraseña de al menos 6 caracteres.";
            } else if ("ADMIN".equalsIgnoreCase(rol)) {
                ok = false;
                mensaje = "No está permitido crear cuentas de administrador adicionales.";
            } else if ("ESTUDIANTE".equalsIgnoreCase(rol)) {
                String dni = request.getParameter("dni");
                String universidad = request.getParameter("universidad");
                String carrera = request.getParameter("carrera");
                String cicloStr = request.getParameter("ciclo");
                String telefono = request.getParameter("telefono");
                int ciclo = 1;
                try {
                    if (cicloStr != null)
                        ciclo = Math.max(1, Math.min(14, Integer.parseInt(cicloStr.trim())));
                } catch (NumberFormatException ignored) {
                }

                String dniTrim = dni != null ? dni.trim() : "";
                if (nombre == null || nombre.trim().isEmpty() || apellidos == null || apellidos.trim().isEmpty()) {
                    ok = false;
                    mensaje = "Debe completar nombres y apellidos del estudiante.";
                } else if (!dniTrim.isEmpty() && !dniTrim.matches("^[0-9]{8}$")) {
                    ok = false;
                    mensaje = "El DNI debe contener exactamente 8 dígitos numéricos.";
                } else if (!dniTrim.isEmpty() && estudianteDAO.obtenerPorDni(dniTrim) != null) {
                    ok = false;
                    mensaje = "El DNI ya se encuentra registrado por otro estudiante.";
                } else if (universidad == null || universidad.trim().isEmpty() || carrera == null
                        || carrera.trim().isEmpty()) {
                    ok = false;
                    mensaje = "Debe completar la universidad y carrera para el perfil de estudiante.";
                } else if (usuarioDAO.obtenerPorCorreo(correo) != null) {
                    ok = false;
                    mensaje = "El correo electrónico ya se encuentra registrado.";
                } else if (telefono != null && !telefono.trim().isEmpty() && !com.propath.conexion.SeguridadUtil.esCelularValido(telefono)) {
                    ok = false;
                    mensaje = "El celular debe tener exactamente 9 dígitos y comenzar con 9.";
                } else if (telefono != null && !telefono.trim().isEmpty() && usuarioDAO.existeTelefonoEnOtroUsuario(telefono.trim(), 0)) {
                    ok = false;
                    mensaje = "Este número de celular ya está registrado.";
                } else {
                    Estudiante est = new Estudiante();
                    est.setDni(dniTrim);
                    est.setNombre(nombre.trim());
                    est.setApellido(apellidos.trim());
                    est.setUniversidad(universidad.trim());
                    est.setCarrera(carrera.trim());
                    est.setCiclo(ciclo);
                    est.setTelefono(telefono != null ? telefono.trim() : "");
                    int idGen = estudianteDAO.registrarConUsuario(est, correo.trim().toLowerCase(), contrasena);
                    ok = (idGen > 0);
                    mensaje = ok ? "Estudiante registrado exitosamente." : "Error al registrar el estudiante.";
                }
            } else if ("EMPRESA".equalsIgnoreCase(rol)) {
                String razonSocial = request.getParameter("razonSocial");
                String ruc = request.getParameter("ruc");
                String telefono = request.getParameter("telefono");
                String direccion = request.getParameter("direccion");
                String descripcion = request.getParameter("descripcion");

                if (razonSocial == null || razonSocial.trim().isEmpty() || !com.propath.conexion.SeguridadUtil.esRucValido(ruc)) {
                    ok = false;
                    mensaje = "Debe proporcionar una razón social válida y un RUC de 11 dígitos numéricos.";
                } else if (usuarioDAO.obtenerPorCorreo(correo) != null) {
                    ok = false;
                    mensaje = "El correo electrónico ya se encuentra registrado.";
                } else if (empresaDAO.obtenerPorRuc(ruc.trim()) != null) {
                    ok = false;
                    mensaje = "El RUC ya se encuentra registrado.";
                } else if (telefono != null && !telefono.trim().isEmpty() && !com.propath.conexion.SeguridadUtil.esCelularValido(telefono)) {
                    ok = false;
                    mensaje = "El celular debe tener exactamente 9 dígitos y comenzar con 9.";
                } else if (telefono != null && !telefono.trim().isEmpty() && usuarioDAO.existeTelefonoEnOtroUsuario(telefono.trim(), 0)) {
                    ok = false;
                    mensaje = "Este número de celular ya está registrado.";
                } else {
                    Empresa emp = new Empresa();
                    emp.setRazonSocial(razonSocial.trim());
                    emp.setRuc(ruc.trim());
                    emp.setTelefono(telefono != null ? telefono.trim() : "");
                    emp.setDireccion(direccion != null ? direccion.trim() : "");
                    emp.setDescripcion(descripcion != null ? descripcion.trim() : "");
                    emp.setEstado("APROBADA");
                    int idGen = empresaDAO.registrarConUsuario(emp, correo.trim(), contrasena,
                            nombre != null ? nombre.trim() : "", apellidos != null ? apellidos.trim() : "");
                    ok = (idGen > 0);
                    mensaje = ok ? "Empresa registrada exitosamente." : "Error al registrar la empresa.";
                }
            } else {
                ok = false;
                mensaje = "Debe seleccionar un rol válido (ESTUDIANTE o EMPRESA).";
            }
        } else if ("actualizarUsuario".equalsIgnoreCase(accion) && id > 0) {
            if (id != usuarioLogueado.getId()) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write(
                        "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No está permitido modificar datos personales de otros usuarios. Cada cuenta debe ser gestionada por su propietario.\"}");
                return;
            }

            String nombre = request.getParameter("nombre");
            String apellidos = request.getParameter("apellidos");
            String correo = request.getParameter("correo");
            String contrasena = request.getParameter("contrasena");
            String confirmarContrasena = request.getParameter("confirmarContrasena");
            String est = request.getParameter("estado");

            if (id == 60 || "admin@propath.com".equalsIgnoreCase(correo)) {
                if (est != null && !est.equalsIgnoreCase("ACTIVO")) {
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    response.getWriter().write(
                            "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No está permitido desactivar o bloquear la cuenta del administrador principal del sistema.\"}");
                    return;
                }
            }

            Usuario u = usuarioDAO.obtenerPorId(id);
            if (u != null) {
                if (nombre != null && !nombre.trim().isEmpty())
                    u.setNombre(nombre.trim());
                if (apellidos != null)
                    u.setApellidos(apellidos.trim());

                // Validación obligatoria en el servidor para cambio de correo
                if (correo != null && !correo.trim().isEmpty() && !correo.trim().equalsIgnoreCase(u.getCorreo())) {
                    HttpSession ses = request.getSession(false);
                    String verificado = (ses != null) ? (String) ses.getAttribute("CORREO_VERIFICADO_PERFIL") : null;
                    if (verificado != null && verificado.equalsIgnoreCase(correo.trim())) {
                        u.setCorreo(correo.trim().toLowerCase());
                        ses.removeAttribute("CORREO_VERIFICADO_PERFIL");
                    } else {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write(
                                "{\"exito\":false,\"mensaje\":\"Para modificar tu correo electrónico debes verificarlo con el código de seguridad enviado al nuevo correo.\"}");
                        return;
                    }
                }

                boolean contrasenaCambiada = false;
                if (contrasena != null && !contrasena.trim().isEmpty()) {
                    if (!com.propath.conexion.SeguridadUtil.esContrasenaSegura(contrasena.trim())) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write(
                                "{\"exito\":false,\"mensaje\":\"La nueva contraseña debe tener mínimo 8 caracteres, al menos una letra, un número y un carácter especial.\"}");
                        return;
                    }
                    if (!contrasena.trim().equals(confirmarContrasena != null ? confirmarContrasena.trim() : "")) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write(
                                "{\"exito\":false,\"mensaje\":\"La nueva contraseña y su confirmación no coinciden.\"}");
                        return;
                    }
                    usuarioDAO.actualizarContrasena(id, contrasena.trim());
                    u.setContrasena(com.propath.conexion.SeguridadUtil.encriptarPassword(contrasena.trim()));
                    contrasenaCambiada = true;
                }
                if (est != null && !est.trim().isEmpty())
                    u.setEstado(est.trim().toUpperCase());
                ok = usuarioDAO.actualizar(u);
                if (contrasenaCambiada) {
                    com.propath.servicio.DesafioSeguridadServicio.invalidarTodoPorCorreo(u.getCorreo());
                    if (com.propath.servicio.ServicioCorreo.isConfigurado()) {
                        try {
                            com.propath.servicio.ServicioCorreo.enviarConfirmacionCambioPassword(u.getCorreo(),
                                    u.getNombre());
                        } catch (Exception ignored) {
                        }
                    }
                }
                if (ok && id == usuarioLogueado.getId()) {
                    HttpSession ses = request.getSession(false);
                    if (ses != null) {
                        ses.setAttribute("usuarioLogueado", u);
                        ses.setAttribute("correoUsuario", u.getCorreo());
                        ses.setAttribute("nombreUsuario", u.getNombre());
                    }
                }
                mensaje = ok ? "Usuario actualizado exitosamente." : "Error al actualizar el usuario.";
            } else {
                ok = false;
                mensaje = "Usuario no encontrado.";
            }
        } else if ("crearEmpresa".equalsIgnoreCase(accion)) {
            String razonSocial = request.getParameter("razonSocial");
            String ruc = request.getParameter("ruc");
            String correo = request.getParameter("correo");
            String contrasena = request.getParameter("contrasena");
            String telefono = request.getParameter("telefono");
            String direccion = request.getParameter("direccion");
            String descripcion = request.getParameter("descripcion");
            String estadoEmpresa = request.getParameter("estadoEmpresa");

            String rucTrim = ruc != null ? ruc.trim() : "";
            String correoTrim = correo != null ? correo.trim().toLowerCase() : "";
            if (razonSocial == null || razonSocial.trim().isEmpty()) {
                ok = false;
                mensaje = "La razón social es obligatoria.";
            } else if (!com.propath.conexion.SeguridadUtil.esRucValido(rucTrim)) {
                ok = false;
                mensaje = "El RUC debe contener exactamente 11 dígitos numéricos.";
            } else if (correoTrim.isEmpty() || !correoTrim.contains("@")) {
                ok = false;
                mensaje = "Debe ingresar un correo corporativo válido.";
            } else if (!com.propath.conexion.SeguridadUtil.esContrasenaSegura(contrasena)) {
                ok = false;
                mensaje = "La contraseña debe tener mínimo 8 caracteres, al menos una letra, un número y un carácter especial.";
            } else if (telefono != null && !telefono.trim().isEmpty() && !com.propath.conexion.SeguridadUtil.esCelularValido(telefono)) {
                ok = false;
                mensaje = "El celular debe tener exactamente 9 dígitos y comenzar con 9.";
            } else if (telefono != null && !telefono.trim().isEmpty() && usuarioDAO.existeTelefonoEnOtroUsuario(telefono.trim(), 0)) {
                ok = false;
                mensaje = "Este número de celular ya está registrado.";
            } else if (usuarioDAO.obtenerPorCorreo(correoTrim) != null) {
                ok = false;
                mensaje = "El correo ya está registrado en el sistema.";
            } else if (empresaDAO.obtenerPorRuc(rucTrim) != null) {
                ok = false;
                mensaje = "El RUC ingresado ya pertenece a otra empresa.";
            } else {
                Empresa nueva = new Empresa();
                nueva.setRazonSocial(razonSocial.trim());
                nueva.setRuc(rucTrim);
                nueva.setTelefono(telefono != null ? telefono.trim() : "");
                nueva.setDireccion(direccion != null ? direccion.trim() : "");
                nueva.setDescripcion(descripcion != null ? descripcion.trim() : "");
                String estFinal = (estadoEmpresa != null && !estadoEmpresa.trim().isEmpty())
                        ? estadoEmpresa.trim().toUpperCase() : "APROBADA";
                nueva.setEstado(estFinal);

                int idEmpCreada = empresaDAO.registrarConUsuario(nueva, correoTrim, contrasena.trim(),
                        razonSocial.trim(), "");
                if (idEmpCreada > 0) {
                    if ("APROBADA".equalsIgnoreCase(estFinal)) {
                        nueva.setId(idEmpCreada);
                        empresaDAO.actualizarConEstadoCuenta(nueva, "APROBADA", "ACTIVO");
                    }
                    ok = true;
                    mensaje = "Empresa creada exitosamente.";
                } else {
                    ok = false;
                    mensaje = "No se pudo registrar la empresa en la base de datos.";
                }
            }
        } else if ("actualizarEstudiante".equalsIgnoreCase(accion) && id > 0) {
            String nombre = request.getParameter("nombre");
            String apellido = request.getParameter("apellido");
            if (apellido == null)
                apellido = request.getParameter("apellidos");
            String universidad = request.getParameter("universidad");
            String carrera = request.getParameter("carrera");
            String cicloStr = request.getParameter("ciclo");
            String telefono = request.getParameter("telefono");
            String est = request.getParameter("estado");

            Integer cicloValidado = validarCicloEstudiante(cicloStr);

            String dni = request.getParameter("dni");
            if (cicloValidado == null) {
                ok = false;
                mensaje = "Debe seleccionar un ciclo académico válido (número entero del 1 al 12).";
            } else {
                Estudiante estudiante = estudianteDAO.obtenerPorId(id);
                if (estudiante != null) {
                    String dniTrim = dni != null ? dni.trim() : "";
                    if (!dniTrim.isEmpty() && !dniTrim.matches("^[0-9]{8}$")) {
                        ok = false;
                        mensaje = "El DNI debe contener exactamente 8 dígitos numéricos.";
                    } else {
                        Estudiante porDni = !dniTrim.isEmpty() ? estudianteDAO.obtenerPorDni(dniTrim) : null;
                        if (porDni != null && porDni.getId() != estudiante.getId()) {
                            ok = false;
                            mensaje = "El DNI ya pertenece a otro estudiante.";
                        } else if (telefono != null && !telefono.trim().isEmpty() && !com.propath.conexion.SeguridadUtil.esCelularValido(telefono)) {
                            ok = false;
                            mensaje = "El celular debe tener exactamente 9 dígitos y comenzar con 9.";
                        } else if (telefono != null && !telefono.trim().isEmpty() && usuarioDAO.existeTelefonoEnOtroUsuario(telefono.trim(), estudiante.getIdUsuario())) {
                            ok = false;
                            mensaje = "Este número de celular ya está registrado.";
                        } else {
                            if (!dniTrim.isEmpty())
                                estudiante.setDni(dniTrim);
                            if (nombre != null && !nombre.trim().isEmpty())
                                estudiante.setNombre(nombre.trim());
                            if (apellido != null)
                                estudiante.setApellido(apellido.trim());
                            if (universidad != null && !universidad.trim().isEmpty())
                                estudiante.setUniversidad(universidad.trim());
                            if (carrera != null && !carrera.trim().isEmpty())
                                estudiante.setCarrera(carrera.trim());
                            estudiante.setCiclo(cicloValidado);
                            if (telefono != null)
                                estudiante.setTelefono(telefono.trim());

                            ok = estudianteDAO.actualizarConEstado(estudiante,
                                    est != null ? est.trim().toUpperCase() : "ACTIVO");
                            mensaje = ok ? "Estudiante actualizado exitosamente."
                                    : "Error al actualizar los datos del estudiante.";
                        }
                    }
                } else {
                    ok = false;
                    mensaje = "Estudiante no encontrado.";
                }
            }
        } else if ("actualizarEmpresa".equalsIgnoreCase(accion) && id > 0) {
            String razonSocial = request.getParameter("razonSocial");
            String ruc = request.getParameter("ruc");
            String telefono = request.getParameter("telefono");
            String direccion = request.getParameter("direccion");
            String descripcion = request.getParameter("descripcion");
            String estadoEmpresa = request.getParameter("estadoEmpresa");
            if (estadoEmpresa == null)
                estadoEmpresa = request.getParameter("estado");
            String estadoCuenta = request.getParameter("estadoCuenta");

            if (ruc != null && !ruc.trim().matches("\\d{11}")) {
                ok = false;
                mensaje = "El RUC debe contener exactamente 11 dígitos numéricos.";
            } else {
                Empresa emp = empresaDAO.obtenerPorId(id);
                if (emp != null) {
                    if (ruc != null && !ruc.trim().isEmpty() && !ruc.trim().equalsIgnoreCase(emp.getRuc())) {
                        Empresa empRucExistente = empresaDAO.obtenerPorRuc(ruc.trim());
                        if (empRucExistente != null && empRucExistente.getId() != id) {
                            ok = false;
                            mensaje = "El RUC ingresado ya pertenece a otra empresa registrada.";
                        }
                    }

                    if (mensaje == null && telefono != null && !telefono.trim().isEmpty()) {
                        if (!com.propath.conexion.SeguridadUtil.esCelularValido(telefono)) {
                            ok = false;
                            mensaje = "El celular debe tener exactamente 9 dígitos y comenzar con 9.";
                        } else if (usuarioDAO.existeTelefonoEnOtroUsuario(telefono.trim(), emp.getIdUsuario())) {
                            ok = false;
                            mensaje = "Este número de celular ya está registrado.";
                        }
                    }

                    if (mensaje == null) {
                        if (razonSocial != null && !razonSocial.trim().isEmpty())
                            emp.setRazonSocial(razonSocial.trim());
                        if (ruc != null && !ruc.trim().isEmpty())
                            emp.setRuc(ruc.trim());
                        if (telefono != null)
                            emp.setTelefono(telefono.trim());
                        if (direccion != null)
                            emp.setDireccion(direccion.trim());
                        if (descripcion != null)
                            emp.setDescripcion(descripcion.trim());

                        String estEmpFinal = (estadoEmpresa != null && !estadoEmpresa.trim().isEmpty())
                                ? estadoEmpresa.trim().toUpperCase()
                                : emp.getEstado();
                        String estCtaFinal = (estadoCuenta != null && !estadoCuenta.trim().isEmpty())
                                ? estadoCuenta.trim().toUpperCase()
                                : emp.getEstadoCuenta();

                        ok = empresaDAO.actualizarConEstadoCuenta(emp, estEmpFinal, estCtaFinal);
                        mensaje = ok ? "Empresa actualizada exitosamente." : "No se pudo actualizar la empresa.";
                    }
                } else {
                    ok = false;
                    mensaje = "Empresa no encontrada.";
                }
            }
        } else if ("crearOferta".equalsIgnoreCase(accion)) {
            int idEmpresa = 0;
            try {
                idEmpresa = Integer.parseInt(request.getParameter("idEmpresa"));
            } catch (Exception ignored) {
            }
            String titulo = request.getParameter("titulo");
            String carrera = request.getParameter("carrera");
            String modalidad = request.getParameter("modalidad");
            String fechaLimite = request.getParameter("fechaLimite");
            String ubicacion = request.getParameter("ubicacion");
            String remuneracion = request.getParameter("remuneracion");
            String descripcion = request.getParameter("descripcion");
            String requisitos = request.getParameter("requisitos");
            String estOferta = request.getParameter("estado");
            int vacantes = 1;
            try {
                vacantes = Integer.parseInt(request.getParameter("vacantes"));
            } catch (Exception ignored) {
            }

            if (idEmpresa <= 0 || titulo == null || titulo.trim().isEmpty()
                    || carrera == null || carrera.trim().isEmpty()
                    || fechaLimite == null || fechaLimite.trim().isEmpty()) {
                ok = false;
                mensaje = "Debe seleccionar una empresa e ingresar título, carrera y fecha límite.";
            } else if (vacantes < 1 || vacantes > 100) {
                ok = false;
                mensaje = "El número de vacantes debe estar entre 1 y 100.";
            } else {
                OfertaPractica of = new OfertaPractica();
                of.setIdEmpresa(idEmpresa);
                of.setTitulo(titulo.trim());
                of.setCarrera(carrera.trim());
                of.setModalidad(modalidad != null ? modalidad.trim() : "PRESENCIAL");
                of.setVacantes(vacantes);
                of.setFechaLimite(fechaLimite.trim());
                of.setUbicacion(ubicacion != null ? ubicacion.trim() : "");
                of.setRemuneracion(remuneracion != null ? remuneracion.trim() : "");
                of.setDescripcion(descripcion != null ? descripcion.trim() : "");
                of.setRequisitos(requisitos != null ? requisitos.trim() : "");
                of.setEstado(
                        estOferta != null && !estOferta.trim().isEmpty() ? estOferta.trim().toUpperCase() : "ACTIVA");
                int idGen = ofertaDAO.crear(of);
                ok = (idGen > 0);
                mensaje = ok ? "Oferta publicada exitosamente." : "No se pudo registrar la oferta.";
            }
        } else if ("actualizarOferta".equalsIgnoreCase(accion) && id > 0) {
            OfertaPractica of = ofertaDAO.obtenerPorId(id);
            String titulo = request.getParameter("titulo");
            String carrera = request.getParameter("carrera");
            String modalidad = request.getParameter("modalidad");
            String fechaLimite = request.getParameter("fechaLimite");
            String ubicacion = request.getParameter("ubicacion");
            String remuneracion = request.getParameter("remuneracion");
            String descripcion = request.getParameter("descripcion");
            String requisitos = request.getParameter("requisitos");
            String estOferta = request.getParameter("estado");
            int vacantes = 1;
            try {
                vacantes = Integer.parseInt(request.getParameter("vacantes"));
            } catch (Exception ignored) {
            }

            if (of == null) {
                ok = false;
                mensaje = "Oferta no encontrada.";
            } else if (titulo == null || titulo.trim().isEmpty()
                    || carrera == null || carrera.trim().isEmpty()
                    || fechaLimite == null || fechaLimite.trim().isEmpty()) {
                ok = false;
                mensaje = "Título, carrera y fecha límite son obligatorios.";
            } else if (vacantes < 1 || vacantes > 100) {
                ok = false;
                mensaje = "El número de vacantes debe estar entre 1 y 100.";
            } else {
                of.setTitulo(titulo.trim());
                of.setCarrera(carrera.trim());
                of.setModalidad(modalidad != null ? modalidad.trim() : of.getModalidad());
                of.setVacantes(vacantes);
                of.setFechaLimite(fechaLimite.trim());
                of.setUbicacion(ubicacion != null ? ubicacion.trim() : "");
                of.setRemuneracion(remuneracion != null ? remuneracion.trim() : "");
                of.setDescripcion(descripcion != null ? descripcion.trim() : "");
                of.setRequisitos(requisitos != null ? requisitos.trim() : "");
                of.setEstado(estOferta != null && !estOferta.trim().isEmpty() ? estOferta.trim().toUpperCase()
                        : of.getEstado());
                ok = ofertaDAO.actualizar(of);
                mensaje = ok ? "Oferta actualizada exitosamente." : "No se pudo actualizar la oferta.";
            }
        } else if ("aprobarEmpresa".equalsIgnoreCase(accion) && id > 0) {
            ok = empresaDAO.actualizarEstado(id, "APROBADA");
            if (ok) {
                Empresa empAprob = empresaDAO.obtenerPorId(id);
                if (empAprob != null && empAprob.getCorreo() != null && !empAprob.getCorreo().isBlank()) {
                    com.propath.servicio.ServicioCorreo.notificarAprobacionEmpresaAsync(
                            empAprob.getCorreo(), empAprob.getRazonSocial());
                }
            }
            mensaje = ok ? "Empresa aprobada exitosamente." : "No se pudo aprobar la empresa.";
        } else if ("cambiarEstadoEmpresa".equalsIgnoreCase(accion) && id > 0 && estado != null) {
            ok = empresaDAO.actualizarEstado(id, estado);
            mensaje = ok ? "Estado de empresa actualizado." : "No se pudo actualizar el estado de la empresa.";
        } else if ("cambiarEstadoEstudiante".equalsIgnoreCase(accion) && id > 0 && estado != null) {
            ok = estudianteDAO.actualizarEstado(id, estado);
            mensaje = ok ? "Estado de estudiante actualizado." : "No se pudo actualizar el estado del estudiante.";
        } else if ("cambiarEstadoUsuario".equalsIgnoreCase(accion) && id > 0 && estado != null) {
            if (id == 60 || id == usuarioLogueado.getId()) {
                esProhibido = true;
                ok = false;
                mensaje = "No está permitido cambiar el estado del administrador principal o de tu propia sesión.";
            } else {
                String estNorm = estado.trim().toUpperCase();
                if (!estNorm.equals("ACTIVO") && !estNorm.equals("BLOQUEADO") && !estNorm.equals("INACTIVO")) {
                    ok = false;
                    mensaje = "Estado de usuario no válido.";
                } else {
                    ok = usuarioDAO.actualizarEstado(id, estNorm);
                    mensaje = ok ? "Estado de usuario actualizado a " + estNorm + "."
                            : "No se pudo actualizar el estado del usuario.";
                }
            }
        } else if ("cambiarEstadoOferta".equalsIgnoreCase(accion) && id > 0 && estado != null) {
            ok = ofertaDAO.actualizarEstado(id, estado);
            mensaje = ok ? "Estado de oferta actualizado." : "No se pudo actualizar el estado de la oferta.";
        } else if ("cambiarEstadoPostulacion".equalsIgnoreCase(accion) && id > 0 && estado != null) {
            String estNorm = estado.trim().toUpperCase();
            String motivo = request.getParameter("motivo");
            if (!estNorm.equals("POSTULADO") && !estNorm.equals("EN_REVISION")
                    && !estNorm.equals("SELECCIONADO") && !estNorm.equals("NO_SELECCIONADO")) {
                ok = false;
                mensaje = "Estado de postulación no válido.";
            } else if ("NO_SELECCIONADO".equals(estNorm) && (motivo == null || motivo.trim().isEmpty())) {
                ok = false;
                mensaje = "Debe indicar el motivo cuando el estado es NO_SELECCIONADO.";
            } else {
                ok = postulacionDAO.evaluar(id, estNorm, "NO_SELECCIONADO".equals(estNorm) ? motivo.trim() : null);
                if (ok && ("SELECCIONADO".equals(estNorm) || "NO_SELECCIONADO".equals(estNorm))) {
                    Postulacion pNotif = postulacionDAO.obtenerPorId(id);
                    if (pNotif != null) {
                        Estudiante estNotif = estudianteDAO.obtenerPorId(pNotif.getIdEstudiante());
                        if (estNotif != null && estNotif.getCorreo() != null && !estNotif.getCorreo().isBlank()) {
                            com.propath.servicio.ServicioCorreo.notificarEstadoPostulacionAsync(
                                    estNotif.getCorreo(), estNotif.getNombreCompleto(),
                                    pNotif.getOferta(), pNotif.getEmpresa(), estNorm,
                                    "NO_SELECCIONADO".equals(estNorm) ? motivo.trim() : null);
                        }
                    }
                }
                mensaje = ok ? "Estado de postulación actualizado."
                        : "No se pudo actualizar el estado de la postulación.";
            }
        } else if ("activarCuentaEmpresa".equalsIgnoreCase(accion) && id > 0) {
            Empresa emp = empresaDAO.obtenerPorId(id);
            if (emp != null) {
                empresaDAO.actualizarEstado(id, "APROBADA");
                ok = usuarioDAO.actualizarEstado(emp.getIdUsuario(), "ACTIVO");
                if (ok && emp.getCorreo() != null && !emp.getCorreo().isBlank()) {
                    com.propath.servicio.ServicioCorreo.notificarAprobacionEmpresaAsync(
                            emp.getCorreo(), emp.getRazonSocial());
                }
                mensaje = ok ? "Cuenta de empresa reactivada exitosamente." : "No se pudo reactivar la cuenta.";
            } else {
                ok = false;
                mensaje = "Empresa no encontrada.";
            }
        } else if ("guardarUniversidad".equalsIgnoreCase(accion)) {
            String nombre = request.getParameter("nombre");
            String siglas = request.getParameter("siglas");
            String tipo = request.getParameter("tipo");
            CatalogoDAO catalogoDAO = new CatalogoDAO();
            if (nombre == null || nombre.trim().isEmpty()) {
                ok = false;
                mensaje = "El nombre de la universidad es obligatorio.";
            } else if (catalogoDAO.existeUniversidadPorNombre(nombre, 0)) {
                ok = false;
                mensaje = "Ya existe una universidad registrada con ese nombre.";
            } else {
                ok = catalogoDAO.guardarUniversidad(nombre, siglas, tipo);
                mensaje = ok ? "Universidad agregada al catálogo exitosamente." : "Error al registrar la universidad.";
            }
        } else if ("actualizarUniversidad".equalsIgnoreCase(accion) && id > 0) {
            String nombre = request.getParameter("nombre");
            String siglas = request.getParameter("siglas");
            String tipo = request.getParameter("tipo");
            CatalogoDAO catalogoDAO = new CatalogoDAO();
            if (nombre == null || nombre.trim().isEmpty()) {
                ok = false;
                mensaje = "El nombre de la universidad es obligatorio.";
            } else if (catalogoDAO.existeUniversidadPorNombre(nombre, id)) {
                ok = false;
                mensaje = "Ya existe otra universidad registrada con ese nombre.";
            } else {
                ok = catalogoDAO.actualizarUniversidad(id, nombre, siglas, tipo);
                mensaje = ok ? "Universidad actualizada exitosamente." : "No se pudo actualizar la universidad.";
            }
        } else if ("cambiarEstadoUniversidad".equalsIgnoreCase(accion) && id > 0) {
            ok = new CatalogoDAO().cambiarEstadoUniversidad(id, estado != null ? estado : "ACTIVO");
            mensaje = ok ? "Estado de universidad actualizado." : "Error al cambiar estado de la universidad.";
        } else if ("guardarCarrera".equalsIgnoreCase(accion)) {
            String nombre = request.getParameter("nombre");
            String area = request.getParameter("area");
            CatalogoDAO catalogoDAO = new CatalogoDAO();
            if (nombre == null || nombre.trim().isEmpty()) {
                ok = false;
                mensaje = "El nombre de la carrera es obligatorio.";
            } else if (catalogoDAO.existeCarreraPorNombre(nombre, 0)) {
                ok = false;
                mensaje = "Ya existe una carrera registrada con ese nombre.";
            } else {
                ok = catalogoDAO.guardarCarrera(nombre, area);
                mensaje = ok ? "Carrera agregada al catálogo exitosamente." : "Error al registrar la carrera.";
            }
        } else if ("actualizarCarrera".equalsIgnoreCase(accion) && id > 0) {
            String nombre = request.getParameter("nombre");
            String area = request.getParameter("area");
            CatalogoDAO catalogoDAO = new CatalogoDAO();
            if (nombre == null || nombre.trim().isEmpty()) {
                ok = false;
                mensaje = "El nombre de la carrera es obligatorio.";
            } else if (catalogoDAO.existeCarreraPorNombre(nombre, id)) {
                ok = false;
                mensaje = "Ya existe otra carrera registrada con ese nombre.";
            } else {
                ok = catalogoDAO.actualizarCarrera(id, nombre, area);
                mensaje = ok ? "Carrera actualizada exitosamente." : "No se pudo actualizar la carrera.";
            }
        } else if ("cambiarEstadoCarrera".equalsIgnoreCase(accion) && id > 0) {
            ok = new CatalogoDAO().cambiarEstadoCarrera(id, estado != null ? estado : "ACTIVO");
            mensaje = ok ? "Estado de carrera actualizado." : "Error al cambiar estado de la carrera.";
        } else if ("resolverReporteOferta".equalsIgnoreCase(accion) && id > 0) {
            String estReporte = request.getParameter("estado");
            String respAdmin = request.getParameter("respuesta");
            ok = new com.propath.dao.ReporteOfertaDAO().resolverReporte(id, estReporte, respAdmin);
            if (ok) {
                com.propath.dao.HistorialActividadDAO.registrar(
                        usuarioLogueado.getId(),
                        "ADMIN",
                        "REPORTES",
                        "RESOLVER_REPORTE",
                        "Resolvió reporte #" + id + " con estado " + estReporte,
                        request.getRemoteAddr());
            }
            mensaje = ok ? "Reporte de oferta actualizado exitosamente." : "No se pudo actualizar el reporte.";
        } else if ("eliminar".equalsIgnoreCase(accion) && id > 0 && recurso != null) {
            if (("usuario".equalsIgnoreCase(recurso) || "usuarios".equalsIgnoreCase(recurso))
                    && (id == 60 || id == usuarioLogueado.getId())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write(
                        "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No está permitido eliminar la cuenta del administrador en sesión o principal del sistema.\"}");
                return;
            }
            if ("usuario".equalsIgnoreCase(recurso) || "usuarios".equalsIgnoreCase(recurso)) {
                Usuario uElim = usuarioDAO.obtenerPorId(id);
                if (uElim == null) {
                    ok = false;
                    mensaje = "Usuario no encontrado.";
                } else if ("ADMIN".equalsIgnoreCase(uElim.getRol())) {
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    response.getWriter().write(
                            "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No está permitido eliminar cuentas de administrador del sistema.\"}");
                    return;
                } else if ("ESTUDIANTE".equalsIgnoreCase(uElim.getRol())) {
                    Estudiante est = estudianteDAO.obtenerPorUsuarioId(id);
                    if (est != null && estudianteDAO.contarPostulaciones(est.getId()) > 0) {
                        ok = estudianteDAO.actualizarEstado(est.getId(), "INACTIVO");
                        if (ok) {
                            mensaje = "El estudiante tiene postulaciones o registros asociados. Se desactivó su cuenta (estado INACTIVO) para preservar el historial.";
                        } else {
                            mensaje = "No se pudo desactivar la cuenta del estudiante.";
                        }
                    } else if (est != null) {
                        ok = estudianteDAO.eliminar(est.getId());
                        mensaje = ok ? "Usuario estudiante eliminado exitosamente."
                                : "No se pudo eliminar el estudiante.";
                    } else {
                        ok = usuarioDAO.eliminar(id);
                        mensaje = ok ? "Usuario eliminado exitosamente." : "No se pudo eliminar el usuario.";
                    }
                } else if ("EMPRESA".equalsIgnoreCase(uElim.getRol())) {
                    Empresa emp = empresaDAO.obtenerPorUsuarioId(id);
                    if (emp != null && empresaDAO.contarOfertas(emp.getId()) > 0) {
                        ok = empresaDAO.darDeBaja(emp.getId());
                        if (ok) {
                            mensaje = "La empresa tiene ofertas o registros asociados. Se procedió a desactivar su cuenta (estado INACTIVO) para preservar el historial.";
                        } else {
                            mensaje = "No se pudo desactivar la cuenta de la empresa.";
                        }
                    } else if (emp != null) {
                        ok = empresaDAO.eliminar(emp.getId());
                        mensaje = ok ? "Usuario empresa eliminado exitosamente." : "No se pudo eliminar la empresa.";
                    } else {
                        ok = usuarioDAO.eliminar(id);
                        mensaje = ok ? "Usuario eliminado exitosamente." : "No se pudo eliminar el usuario.";
                    }
                } else {
                    ok = usuarioDAO.eliminar(id);
                    mensaje = ok ? "Usuario eliminado exitosamente." : "No se pudo eliminar el usuario.";
                }
            } else if ("empresa".equalsIgnoreCase(recurso) || "empresas".equalsIgnoreCase(recurso)) {
                Empresa empExistente = empresaDAO.obtenerPorId(id);
                if (empExistente != null && "INACTIVO".equalsIgnoreCase(empExistente.getEstadoCuenta())) {
                    ok = true;
                    mensaje = "El registro ya se encuentra inactivo.";
                } else {
                    int cantOfertas = empresaDAO.contarOfertas(id);
                    if (cantOfertas > 0) {
                        ok = empresaDAO.darDeBaja(id);
                        if (ok) {
                            mensaje = "La empresa tiene ofertas o registros asociados. Se procedió a desactivar su cuenta (estado INACTIVO) para preservar el historial.";
                        } else {
                            mensaje = "No se pudo desactivar la cuenta de la empresa.";
                        }
                    } else {
                        ok = empresaDAO.eliminar(id);
                        mensaje = ok ? "Empresa eliminada exitosamente." : "No se pudo eliminar la empresa.";
                    }
                }
            } else if ("estudiante".equalsIgnoreCase(recurso) || "estudiantes".equalsIgnoreCase(recurso)) {
                Estudiante estExistente = estudianteDAO.obtenerPorId(id);
                if (estExistente != null && "INACTIVO".equalsIgnoreCase(estExistente.getEstado())) {
                    ok = true;
                    mensaje = "El registro ya se encuentra inactivo.";
                } else {
                    int cantPost = estudianteDAO.contarPostulaciones(id);
                    if (cantPost > 0) {
                        ok = estudianteDAO.actualizarEstado(id, "INACTIVO");
                        if (ok) {
                            mensaje = "El estudiante tiene postulaciones o registros asociados. Se desactivó su cuenta (estado INACTIVO) para preservar el historial.";
                        } else {
                            mensaje = "No se pudo desactivar la cuenta del estudiante.";
                        }
                    } else {
                        ok = estudianteDAO.eliminar(id);
                        mensaje = ok ? "Estudiante eliminado exitosamente." : "No se pudo eliminar el estudiante.";
                    }
                }
            } else if ("oferta".equalsIgnoreCase(recurso) || "ofertas".equalsIgnoreCase(recurso)) {
                OfertaPractica ofExistente = ofertaDAO.obtenerPorId(id);
                int cantPost = ofertaDAO.contarPostulaciones(id);
                if (ofExistente != null && "CERRADA".equalsIgnoreCase(ofExistente.getEstado()) && cantPost > 0) {
                    ok = true;
                    mensaje = "El registro ya se encuentra inactivo.";
                } else if (cantPost > 0) {
                    ok = ofertaDAO.actualizarEstado(id, "CERRADA");
                    mensaje = "La oferta tiene postulaciones registradas. Se cambió su estado a CERRADA para preservar el historial de postulantes.";
                } else {
                    ok = ofertaDAO.eliminar(id);
                    mensaje = ok ? "Oferta eliminada exitosamente." : "No se pudo eliminar la oferta.";
                }
            } else if ("postulacion".equalsIgnoreCase(recurso) || "postulaciones".equalsIgnoreCase(recurso)) {
                ok = postulacionDAO.eliminar(id);
                mensaje = ok ? "Postulación eliminada exitosamente." : "No se pudo eliminar la postulación.";
            } else if ("entrevista".equalsIgnoreCase(recurso) || "entrevistas".equalsIgnoreCase(recurso)) {
                ok = entrevistaDAO.eliminar(id);
                mensaje = ok ? "Entrevista eliminada exitosamente." : "No se pudo eliminar la entrevista.";
            } else if ("administrador".equalsIgnoreCase(recurso) || "administradores".equalsIgnoreCase(recurso)) {
                if (!usuarioLogueado.esAdminPrincipal()) {
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    response.getWriter().write(
                            "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"Acceso restringido al Administrador Principal.\"}");
                    return;
                }

                Administrador adm = adminDAO.obtenerAdministradorPorId(id);
                if (adm == null) {
                    ok = false;
                    mensaje = "Administrador no encontrado.";
                } else if (adm.getIdUsuario() == 60
                        || (adm.getUsuario() != null && adm.getUsuario().esAdminPrincipal())) {
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    response.getWriter().write(
                            "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No está permitido dar de baja al administrador principal del sistema.\"}");
                    return;
                } else if (adm.getIdUsuario() == usuarioLogueado.getId()) {
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    response.getWriter().write(
                            "{\"exito\":false,\"prohibido\":true,\"mensaje\":\"No puedes dar de baja tu propia cuenta en sesión.\"}");
                    return;
                } else {
                    ok = adminDAO.darDeBajaAdministrador(id);
                    mensaje = ok
                            ? "Administrador dado de baja exitosamente. La cuenta ha pasado a estado INACTIVO conservando su perfil."
                            : "No se pudo dar de baja al administrador.";
                }
            }
        }

        String jsonResp = String.format("{\"exito\":%b,\"prohibido\":%b,\"mensaje\":\"%s\"}",
                ok, esProhibido, mensaje != null ? mensaje.replace("\"", "\\\"") : "");
        response.getWriter().write(jsonResp);
    }

    /**
     * Valida que el parámetro ciclo sea un entero válido dentro del rango de
     * ciclos
     * académicos admitidos en los formularios de Estudiantes (ciclos 1 al 12).
     * Devuelve el entero validado, o null si falta, está vacío, no es numérico o
     * está fuera de rango.
     */
    private Integer validarCicloEstudiante(String cicloStr) {
        if (cicloStr == null || cicloStr.trim().isEmpty()) {
            return null;
        }
        try {
            int c = Integer.parseInt(cicloStr.trim());
            if (c >= 1 && c <= 12) {
                return c;
            }
        } catch (NumberFormatException ignored) {
        }
        return null;
    }
}
