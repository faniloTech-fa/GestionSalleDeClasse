package com.gestionsalle.dao;

import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;

public class HibernateUtil {

    private static SessionFactory sessionFactory;

    public static synchronized SessionFactory getSessionFactory() {

        if (sessionFactory == null || sessionFactory.isClosed()) {

            try {
                // Charger explicitement le driver PostgreSQL
                Class.forName("org.postgresql.Driver");

                Configuration configuration = new Configuration()
                        .configure("hibernate.cfg.xml");

                /*
                 * Configuration de la base de données.
                 *
                 * Si les propriétés sont fournies par Tomcat :
                 *   - db.url
                 *   - db.username
                 *   - db.password
                 *
                 * elles seront utilisées.
                 *
                 * Sinon, les valeurs par défaut correspondent
                 * à la pré-production VM2.
                 */

                String dbUrl = System.getProperty(
                        "db.url",
                        "jdbc:postgresql://127.0.0.1:5432/gestionsalle"
                        + "?sslmode=disable"
                        + "&connectTimeout=10"
                        + "&socketTimeout=30"
                );

                String dbUsername = System.getProperty(
                        "db.username",
                        "gestion_app"
                );

                String dbPassword = System.getProperty(
                        "db.password",
                        "Fanilo12"
                );

                configuration.setProperty(
                        "hibernate.connection.url",
                        dbUrl
                );

                configuration.setProperty(
                        "hibernate.connection.username",
                        dbUsername
                );

                configuration.setProperty(
                        "hibernate.connection.password",
                        dbPassword
                );

                sessionFactory = configuration.buildSessionFactory();

            } catch (ClassNotFoundException e) {

                throw new RuntimeException(
                        "Driver PostgreSQL introuvable : "
                        + e.getMessage(),
                        e
                );

            } catch (Exception e) {

                throw new RuntimeException(
                        "Erreur Hibernate : "
                        + e.getMessage(),
                        e
                );
            }
        }

        return sessionFactory;
    }

    public static void shutdown() {

        if (sessionFactory != null && !sessionFactory.isClosed()) {

            try {
                sessionFactory.close();

            } catch (Exception e) {

                System.err.println(
                        "Warning: exception while closing SessionFactory: "
                        + e.getMessage()
                );

                e.printStackTrace(System.err);
            }
        }
    }
}