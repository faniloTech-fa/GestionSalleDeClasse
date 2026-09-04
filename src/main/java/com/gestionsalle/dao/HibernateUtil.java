package com.gestionsalle.dao;

import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;

public class HibernateUtil {

    private static SessionFactory sessionFactory;

    public static synchronized SessionFactory getSessionFactory() {
        if (sessionFactory == null || sessionFactory.isClosed()) {
            try {
                // Charger le driver explicitement
                Class.forName("org.postgresql.Driver");

                sessionFactory = new Configuration()
                        .configure("hibernate.cfg.xml")
                        .buildSessionFactory();

            } catch (ClassNotFoundException e) {
                throw new RuntimeException(
                    "Driver PostgreSQL introuvable : " + e.getMessage(), e);
            } catch (Exception e) {
                throw new RuntimeException(
                    "Erreur Hibernate : " + e.getMessage(), e);
            }
        }
        return sessionFactory;
    }

    public static void shutdown() {
        if (sessionFactory != null && !sessionFactory.isClosed()) {
            try {
                sessionFactory.close();
            } catch (Exception e) {
                // Log and swallow exceptions during shutdown to avoid blocking webapp undeploy
                System.err.println("Warning: exception while closing SessionFactory: " + e.getMessage());
                e.printStackTrace(System.err);
            }
        }
    }
}