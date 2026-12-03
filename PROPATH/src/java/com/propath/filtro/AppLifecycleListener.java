package com.propath.filtro;

import com.propath.conexion.ConexionBD;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Listener del ciclo de vida de la aplicación web PROPATH.
 * Garantiza el cierre limpio del pool de conexiones JDBC al detener o recargar Tomcat (RNF-08 / RNF-12).
 */
@WebListener
public class AppLifecycleListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // Inicialización perezosa del pool en ConexionBD al primer acceso.
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        ConexionBD.cerrarPool();
    }
}
