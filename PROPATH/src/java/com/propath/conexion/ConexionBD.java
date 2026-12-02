package com.propath.conexion;

import java.io.InputStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Properties;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.atomic.AtomicBoolean;

public final class ConexionBD {

    private static final int MAX_POOL_IDLE = 15;
    private static final BlockingQueue<Connection> POOL = new ArrayBlockingQueue<>(MAX_POOL_IDLE);

    private static String driver = "com.mysql.cj.jdbc.Driver";
    private static String url = "jdbc:mysql://localhost:3306/propath_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static String user = "root";
    private static String password = "";

    static {
        cargarConfiguracion();
        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Driver JDBC MySQL no encontrado: " + driver, e);
        }
    }

    private ConexionBD() {
    }

    private static void cargarConfiguracion() {
        Properties props = new Properties();
        try (InputStream is = ConexionBD.class.getClassLoader().getResourceAsStream("com/propath/conexion/db.properties")) {
            if (is != null) {
                props.load(is);
                if (props.getProperty("db.driver") != null) {
                    driver = props.getProperty("db.driver").trim();
                }
                if (props.getProperty("db.url") != null) {
                    url = props.getProperty("db.url").trim();
                }
                if (props.getProperty("db.user") != null) {
                    user = props.getProperty("db.user").trim();
                }
                if (props.getProperty("db.password") != null) {
                    password = props.getProperty("db.password").trim();
                }
            }
        } catch (Exception ignored) {
        }

        String envUrl = System.getenv("DB_URL");
        if (envUrl != null && !envUrl.isBlank()) {
            url = envUrl;
        }
        String envUser = System.getenv("DB_USER");
        if (envUser != null && !envUser.isBlank()) {
            user = envUser;
        }
        String envPass = System.getenv("DB_PASSWORD");
        if (envPass != null) {
            password = envPass;
        }
    }

    /**
     * Obtiene una conexión reutilizable desde el pool JDBC interno.
     * Al invocar {@code close()} sobre la conexión devuelta (por ejemplo en try-with-resources),
     * esta regresa al pool de forma transparente para ser reutilizada en la siguiente consulta.
     */
    public static Connection getConexion() throws SQLException {
        Connection fisica = null;
        while ((fisica = POOL.poll()) != null) {
            try {
                if (!fisica.isClosed() && fisica.isValid(2)) {
                    break;
                }
            } catch (SQLException ignored) {
            }
            cerrarFisica(fisica);
            fisica = null;
        }
        if (fisica == null) {
            fisica = DriverManager.getConnection(url, user, password);
        }
        return envolverConPool(fisica);
    }

    private static Connection envolverConPool(Connection fisica) {
        AtomicBoolean devuelta = new AtomicBoolean(false);
        return (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(),
                new Class<?>[] { Connection.class },
                (proxy, method, args) -> {
                    String name = method.getName();
                    if ("close".equals(name)) {
                        if (devuelta.compareAndSet(false, true)) {
                            devolverAlPool(fisica);
                        }
                        return null;
                    }
                    if ("isClosed".equals(name)) {
                        return devuelta.get() || fisica.isClosed();
                    }
                    try {
                        return method.invoke(fisica, args);
                    } catch (InvocationTargetException e) {
                        throw e.getTargetException();
                    }
                });
    }

    private static void devolverAlPool(Connection fisica) {
        if (fisica == null) return;
        try {
            if (fisica.isClosed()) return;
            if (!fisica.getAutoCommit()) {
                try {
                    fisica.rollback();
                } catch (SQLException ignored) {
                }
                fisica.setAutoCommit(true);
            }
            if (!POOL.offer(fisica)) {
                cerrarFisica(fisica);
            }
        } catch (SQLException e) {
            cerrarFisica(fisica);
        }
    }

    private static void cerrarFisica(Connection fisica) {
        if (fisica != null) {
            try {
                fisica.close();
            } catch (SQLException ignored) {
            }
        }
    }

    public static int getConexionesEnPool() {
        return POOL.size();
    }

    public static void cerrarPool() {
        Connection c;
        while ((c = POOL.poll()) != null) {
            cerrarFisica(c);
        }
    }

    public static void cerrar(Connection conexion) {
        if (conexion != null) {
            try {
                conexion.close();
            } catch (SQLException ignored) {
            }
        }
    }

    public static void cerrar(AutoCloseable... recursos) {
        if (recursos != null) {
            for (AutoCloseable recurso : recursos) {
                if (recurso != null) {
                    try {
                        recurso.close();
                    } catch (Exception ignored) {
                    }
                }
            }
        }
    }

    public static boolean probarConexion() {
        try (Connection conn = getConexion();
             PreparedStatement ps = conn.prepareStatement("SELECT 1");
             ResultSet rs = ps.executeQuery()) {
            return rs.next();
        } catch (SQLException e) {
            return false;
        }
    }
}
