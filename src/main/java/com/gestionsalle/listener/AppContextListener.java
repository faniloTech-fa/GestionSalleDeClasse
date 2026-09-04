package com.gestionsalle.listener;

import com.gestionsalle.dao.HibernateUtil;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import java.sql.Driver;
import java.sql.DriverManager;
import java.util.Enumeration;
import java.util.logging.Level;
import java.util.logging.Logger;

public class AppContextListener implements ServletContextListener {
    private static final Logger LOGGER = Logger.getLogger(AppContextListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // nothing to do on startup
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        try {
            // Close Hibernate SessionFactory
            HibernateUtil.shutdown();
            LOGGER.info("Hibernate SessionFactory shut down");
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Error shutting down Hibernate: ", e);
        }

        // Deregister JDBC drivers loaded by this webapp's classloader to avoid memory leaks
        ClassLoader cl = AppContextListener.class.getClassLoader();
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            try {
                if (driver.getClass().getClassLoader() == cl) {
                    DriverManager.deregisterDriver(driver);
                    LOGGER.info("Deregistered JDBC driver: " + driver);
                } else {
                    LOGGER.fine("Not deregistering JDBC driver owned by other classloader: " + driver);
                }
            } catch (Exception ex) {
                LOGGER.log(Level.WARNING, "Error deregistering driver: " + driver, ex);
            }
        }

        // Attempt to stop any leftover Hibernate pool validation threads to avoid Tomcat warnings
        try {
            for (Thread t : Thread.getAllStackTraces().keySet()) {
                if (t != null && t.getName() != null && t.getName().toLowerCase().contains("hibernate connection pool")) {
                    LOGGER.info("Attempting to stop thread: " + t.getName());
                    try {
                        t.interrupt();
                        t.join(200);
                    } catch (InterruptedException ie) {
                        Thread.currentThread().interrupt();
                    } catch (Exception e) {
                        LOGGER.log(Level.WARNING, "Error stopping thread: " + t.getName(), e);
                    }
                }
            }
        } catch (Exception ex) {
            LOGGER.log(Level.FINE, "Error while scanning threads during contextDestroyed", ex);
        }
    }
}
