package com.gestionsalle.dao;

import com.gestionsalle.model.Prof;
import org.hibernate.Session;
import org.hibernate.Transaction;
import java.util.List;

public class ProfDAO {

    // Ajouter un prof
    public void ajouter(Prof prof) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            // generate code if missing
            if (prof.getCodeprof() == null || prof.getCodeprof().isEmpty()) {
                prof.setCodeprof(nextCode());
            }
            session.persist(prof);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    // Afficher tous les profs
    public List<Prof> listerTous() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("FROM Prof", Prof.class).list();
        }
    }

    // Trouver un prof par son code
    public Prof trouverParCode(String codeprof) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(Prof.class, codeprof);
        }
    }

    public boolean existsByCode(String codeprof) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Object res = session.createQuery("SELECT 1 FROM Prof WHERE codeprof = :c")
                    .setParameter("c", codeprof)
                    .uniqueResult();
            return res != null;
        }
    }

    public void changeCode(String oldCode, String newCode) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.createNativeQuery("UPDATE prof SET codeprof = :new WHERE codeprof = :old")
                    .setParameter("new", newCode)
                    .setParameter("old", oldCode)
                    .executeUpdate();
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    // Rechercher des profs par nom
    public List<Prof> rechercherParNom(String nom) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                "FROM Prof WHERE LOWER(nom) LIKE LOWER(:nom)", Prof.class)
                .setParameter("nom", "%" + nom + "%")
                .list();
        }
    }

    // Modifier un prof
    public void modifier(Prof prof) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.merge(prof);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    // Supprimer un prof
    public void supprimer(String codeprof) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Prof prof = session.get(Prof.class, codeprof);
            if (prof != null) {
                session.remove(prof);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            throw e;
        }
    }

    // Generate next code like PROF-001
    public String nextCode() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String sql = "SELECT codeprof FROM prof WHERE codeprof LIKE 'PROF-%' ORDER BY codeprof DESC LIMIT 1";
            Object res = session.createNativeQuery(sql).uniqueResult();
            if (res == null) {
                return "PROF-001";
            }
            String last = res.toString();
            String[] parts = last.split("-");
            int n = 0;
            try { n = Integer.parseInt(parts[1]); } catch (Exception ex) { n = 0; }
            return String.format("PROF-%03d", n + 1);
        }
    }
}